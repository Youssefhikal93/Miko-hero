import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/pdf_book_text.dart';
import 'package:miko_hero/core/export/pdf_lesson_words.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/export/story_pdf_booklet.dart';
import 'package:miko_hero/core/export/story_pdf_layout.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_pages.dart';
import 'package:miko_hero/core/export/story_pdf_pictures.dart';
import 'package:miko_hero/core/export/story_pdf_symbols.dart';
import 'package:miko_hero/core/export/story_pdf_text_fit.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_translation.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

part 'bilingual_pdf_pages.dart';

const _brandName = 'Iam Hero';
const _bodyLatinAsset = 'assets/fonts/NotoSans-Regular.ttf';
const _bodyArabicAsset = 'assets/fonts/NotoNaskhArabic-Regular.ttf';
const _displayLatinAsset = 'assets/fonts/Baloo2-Variable.ttf';
const _displayArabicAsset = 'assets/fonts/Amiri-Bold.ttf';

/// Framed size of the optional cover portrait.
const _coverPhotoSize = 128.0;

/// Corner radius of every framed picture and panel in the book.
const _corner = 20.0;

/// Width of the content of every optional sheet, inside its margins.
const _optionalSheetWidth = 495.0;

/// Printed size of the child's kingdom symbol on the dedication page.
const _symbolSize = 30.0;

/// Share of a story page an illustration may occupy.
///
/// Roughly the top two thirds: enough that the picture leads the page the way
/// a picture book's does, while leaving the prose panel below it whole.
const _illustrationHeightShare = 0.70;

/// Tallest a cover picture prints, with and without the optional portrait.
const _coverPictureHeight = 400.0;
const _coverPictureHeightWithPhoto = 300.0;

/// Builds printable storybooks locally without uploading family content.
class StoryPdfService {
  /// Creates a PDF builder using Flutter's bundled asset loader.
  StoryPdfService({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;

  /// Renders one approved story as an A4 picture book.
  ///
  /// The finished document is a cover, a dedication page, one sheet per story
  /// page, and a back cover. Everything is rendered on device from bundled
  /// fonts and the pictures this device already holds; nothing is uploaded and
  /// no network font is fetched.
  ///
  /// The book's own words — the dedication, the page badges, the closing
  /// lines — are printed in the **story's** language rather than the parent's
  /// interface language, because the book belongs to the child who reads it.
  ///
  /// [coverPhotoBase64] places the child's reference photo on the cover only,
  /// and only when the parent asked for it at export time. Unreadable bytes
  /// fall back to the photo-free cover instead of failing the export. Inner
  /// pages never contain the photo.
  ///
  /// [illustrationBytesById] carries the page images this device already
  /// downloaded, keyed by the master-library illustration identity each bridge
  /// page names in its provenance. A page is illustrated exactly when its
  /// identity is present and its bytes decode; anything else — a demo story
  /// with no identities at all, a picture this device never fetched, or bytes
  /// that no decoder recognizes — prints as a text-focused page instead of
  /// leaving a hole. Illustrations are story content, so unlike the photo they
  /// need no per-export permission.
  ///
  /// [kingdomSymbol] is the child's chosen favourite badge, drawn on the
  /// dedication page. It is a decoration choice rather than private
  /// information; absent simply means no badge is drawn.
  ///
  /// [options] are the parent's choices for this one export: a personal
  /// message, the date, cover details and the optional question, activity and
  /// certificate pages. Whether the photo is wanted is decided by whoever
  /// resolves [coverPhotoBase64]; this service prints what it is handed.
  Future<Uint8List> build(
    StoryBook story, {
    String? coverPhotoBase64,
    Map<String, Uint8List> illustrationBytesById = const <String, Uint8List>{},
    KingdomSymbol? kingdomSymbol,
    StoryPdfOptions options = const StoryPdfOptions(),
  }) async {
    final result = await buildWithGaps(
      story,
      coverPhotoBase64: coverPhotoBase64,
      illustrationBytesById: illustrationBytesById,
      kingdomSymbol: kingdomSymbol,
      options: options,
    );
    return result.bytes;
  }

  /// Renders the book like [build] and also reports every page that expected
  /// a picture but printed without one.
  ///
  /// A page expects a picture when its provenance names an illustration. The
  /// gap is [PdfPictureGapReason.missing] when this device holds no bytes for
  /// it and [PdfPictureGapReason.unreadable] when the bytes will not decode.
  /// Stories with no illustration identities at all are text-only by design and
  /// report no gaps. The gaps describe the very document in `bytes`.
  Future<({Uint8List bytes, List<PdfPictureGap> gaps})> buildWithGaps(
    StoryBook story, {
    String? coverPhotoBase64,
    Map<String, Uint8List> illustrationBytesById = const <String, Uint8List>{},
    KingdomSymbol? kingdomSymbol,
    StoryPdfOptions options = const StoryPdfOptions(),
  }) async {
    final language = story.content.request.presentation.language;
    final smaller = options.fileQuality == PdfFileQuality.smallerFile;
    if (smaller) {
      // Re-save the pictures first, yielding between them, so the file is
      // small and the page stays responsive. The gaps below describe these
      // very bytes: a picture that cannot be read is still unreadable.
      illustrationBytesById = await shrinkPictures(illustrationBytesById);
      coverPhotoBase64 = await _shrinkPhoto(coverPhotoBase64);
    }
    final fonts = await _loadFonts(language);
    final text = await AppLocalizations.delegate.load(language.locale);
    final translation = _printableTranslation(story, options);
    final book = _Book(
      story: story,
      fonts: fonts,
      text: text,
      layout: StoryPdfLayout(language),
      palette: StoryPdfPalette.forStyle(
        story.content.request.presentation.style,
      ),
      kingdomSymbol: kingdomSymbol,
      options: options,
      bilingual: translation == null
          ? null
          : await _bilingualFor(fonts, translation),
    );
    final illustrations = <int, pw.MemoryImage>{
      for (final page in story.content.pages)
        page.number: ?_illustration(page, illustrationBytesById),
    };

    final document = _document(book);
    final ownCover = _ownCover(story, illustrationBytesById);
    if (!options.isClassicDefault) {
      _addFixedPages(
        document,
        book,
        _coverPhoto(coverPhotoBase64),
        illustrations,
        ownCover: ownCover,
      );
      return (
        bytes: await document.save(),
        gaps: _gaps(story, illustrations, illustrationBytesById),
      );
    }
    _addCover(
      document,
      book,
      _coverPhoto(coverPhotoBase64),
      illustrations,
      ownCover: ownCover,
    );
    _addDedication(document, book);
    for (final page in story.content.pages) {
      if (book.bilingual == null) {
        _addStoryPage(document, book, page, illustrations[page.number]);
      } else {
        _addBilingualPage(document, book, page, illustrations[page.number]);
      }
    }
    // Optional sheets, each a self-contained page builder, sit between the
    // story and the back cover in this fixed order.
    if (options.reflectionQuestions) _addReflectionQuestions(document, book);
    if (options.activityPage) _addActivityPage(document, book);
    if (options.certificate) _addCertificate(document, book);
    _addBackCover(document, book);
    return (
      bytes: await document.save(),
      gaps: _gaps(story, illustrations, illustrationBytesById),
    );
  }

  /// Appends one story to a larger [document] — the family volume — as a title
  /// page, its story pages and a closing page, and reports where it landed.
  ///
  /// The story keeps its own language, reading direction, palette and
  /// pictures: the sheets carry their own theme, so a Swedish and an Arabic
  /// book can share one file. Fonts come from [fonts], which loads each script
  /// once per volume so the file embeds every face a single time. Returned
  /// `firstPage` is 1-based and counts what [document] already held, so it is
  /// the page number the finished file prints for this story's title page.
  /// `picture` is the story's cover, else its first picture that prints.
  Future<
    ({
      int firstPage,
      int pageCount,
      List<PdfPictureGap> gaps,
      pw.MemoryImage? picture,
    })
  >
  addToVolume(
    pw.Document document,
    StoryBook story, {
    required StoryPdfFontCache fonts,
    String? coverPhotoBase64,
    Map<String, Uint8List> illustrationBytesById = const <String, Uint8List>{},
    KingdomSymbol? kingdomSymbol,
  }) async {
    final language = story.content.request.presentation.language;
    await fonts.ensure(this, language);
    final text = await AppLocalizations.delegate.load(language.locale);
    final book = _Book(
      story: story,
      fonts: fonts._of(language),
      text: text,
      layout: StoryPdfLayout(language),
      palette: StoryPdfPalette.forStyle(
        story.content.request.presentation.style,
      ),
      kingdomSymbol: kingdomSymbol,
      options: const StoryPdfOptions(),
      theme: fonts.themeFor(language),
    );
    final illustrations = <int, pw.MemoryImage>{
      for (final page in story.content.pages)
        page.number: ?_illustration(page, illustrationBytesById),
    };
    final before = document.document.pdfPageList.pages.length;
    final ownCover = _ownCover(story, illustrationBytesById);
    _addCover(
      document,
      book,
      _coverPhoto(coverPhotoBase64),
      illustrations,
      ownCover: ownCover,
    );
    for (final page in story.content.pages) {
      _addStoryPage(document, book, page, illustrations[page.number]);
    }
    _addBackCover(document, book);
    return (
      firstPage: before + 1,
      pageCount: document.document.pdfPageList.pages.length - before,
      gaps: _gaps(story, illustrations, illustrationBytesById),
      picture:
          ownCover ??
          story.content.pages
              .map((page) => illustrations[page.number])
              .nonNulls
              .firstOrNull,
    );
  }

  /// Lists the pages that named a picture which did not reach the printout.
  List<PdfPictureGap> _gaps(
    StoryBook story,
    Map<int, pw.MemoryImage> illustrations,
    Map<String, Uint8List> illustrationBytesById,
  ) {
    final gaps = <PdfPictureGap>[];
    for (final page in story.content.pages) {
      if (illustrations.containsKey(page.number)) continue;
      final provenance = BridgeStoryProvenance.fromSceneDescription(
        page.sceneDescription,
      );
      if (provenance == null) continue;
      final bytes = illustrationBytesById[provenance.illustrationId];
      gaps.add(
        PdfPictureGap(
          pageNumber: page.number,
          reason: bytes == null || bytes.isEmpty
              ? PdfPictureGapReason.missing
              : PdfPictureGapReason.unreadable,
        ),
      );
    }
    return gaps;
  }

  /// Re-saves the cover photo as a smaller picture; unreadable data is kept.
  Future<String?> _shrinkPhoto(String? encoded) async {
    if (encoded == null || encoded.isEmpty) return encoded;
    try {
      final shrunk = await shrinkPicture(base64Decode(encoded));
      return base64Encode(shrunk);
    } on Object {
      return encoded;
    }
  }

  /// Adds every page of a book that is not today's A4 Classic book.
  ///
  /// The cover, dedication, story pages, optional sheets and back cover are
  /// built as fixed-size pages by [PdfPageKit] in the chosen layout, paper and
  /// text size, then either set one to a sheet or, for a booklet, placed two to
  /// a sheet in folding order with blank pages padding it to whole sheets.
  void _addFixedPages(
    pw.Document document,
    _Book book,
    pw.MemoryImage? coverPhoto,
    Map<int, pw.MemoryImage> illustrations, {
    pw.MemoryImage? ownCover,
  }) {
    final options = book.options;
    final body = book.fonts.bodyFont;
    final lineHeight = math.max(1.2, body.ascent - body.descent) + 0.3;
    PdfPageKit kitFor(StoryPdfOptions options) => PdfPageKit(
      story: book.story,
      options: options,
      fonts: PdfBookFonts(
        wordmark: book.fonts.wordmark,
        body: book.fonts.body,
        bodyFallback: book.fonts.bodyFallback,
        display: book.fonts.display,
      ),
      text: book.text,
      layout: book.layout,
      palette: book.palette,
      createdOn: options.showDate ? book.createdOn : '',
      measure: (value, size) => book.fonts.widthOf(value) * size,
      lineHeight: lineHeight,
      kingdomSymbol: book.kingdomSymbol,
    );
    final kit = kitFor(options);
    // Nobody can write or draw on a dark page, so a bedtime book keeps the
    // pages meant for a pencil on light paper.
    final writing = options.layout == PdfLayoutStyle.bedtime
        ? kitFor(options.copyWith(layout: PdfLayoutStyle.classic))
        : kit;
    final story = book.story.content.pages;
    final cover = illustrations.isEmpty
        ? null
        : illustrations[story.first.number] ?? illustrations.values.first;
    final pages = <PdfLogicalPage>[
      kit.cover(ownCover ?? cover, coverPhoto),
      kit.dedication(),
      for (final page in story)
        ...kit.storyPages(page, illustrations[page.number]),
      if (options.reflectionQuestions) writing.questions(),
      if (options.activityPage) writing.activity(),
      if (options.certificate) writing.certificate(),
    ];
    final backCover = kit.backCover();

    if (!options.printsBooklet) {
      pages.add(backCover);
      for (final (index, page) in pages.indexed) {
        document.addPage(
          pw.Page(
            pageTheme: pw.PageTheme(
              pageFormat: page.geometry.format,
              margin: pw.EdgeInsets.zero,
              textDirection: book.layout.textDirection,
            ),
            build: (_) => page.build(BookletSpine.none, index + 1),
          ),
        );
      }
      return;
    }

    // Booklet: blank pages go before the back cover, so the cover stays the
    // front of the outside and the back cover its back.
    final plan = BookletPlan(pages.length + 1, rtl: book.layout.isRtl);
    final ordered = <PdfLogicalPage>[
      ...pages,
      for (var i = 0; i < plan.blankCount; i++) kit.blank(),
      backCover,
    ];
    final size = kit.portrait;
    for (final face in plan.faces) {
      pw.Widget half(int index, BookletSpine spine) => pw.SizedBox(
        width: size.width,
        height: size.height,
        child: ordered[index].build(spine, index + 1),
      );
      document.addPage(
        pw.Page(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat(size.width * 2, size.height),
            margin: pw.EdgeInsets.zero,
            textDirection: pw.TextDirection.ltr,
          ),
          build: (_) => pw.Directionality(
            textDirection: pw.TextDirection.ltr,
            child: pw.Row(
              children: <pw.Widget>[
                half(face.left, BookletSpine.right),
                half(face.right, BookletSpine.left),
              ],
            ),
          ),
        ),
      );
    }
  }

  /// Decodes the optional cover photo, treating invalid bytes as absent.
  pw.MemoryImage? _coverPhoto(String? coverPhotoBase64) {
    final encodedPhoto = coverPhotoBase64;
    if (encodedPhoto == null || encodedPhoto.isEmpty) return null;
    try {
      return pw.MemoryImage(base64Decode(encodedPhoto));
    } on Object {
      return null;
    }
  }

  /// Decodes one page's downloaded picture, treating bad bytes as absent.
  ///
  /// Mirrors the cover photo's failure semantics: a picture that cannot be
  /// decoded, or that reports no usable pixel size, costs the family one
  /// text-focused page rather than the whole export.
  pw.MemoryImage? _illustration(
    StoryPage page,
    Map<String, Uint8List> illustrationBytesById,
  ) {
    if (illustrationBytesById.isEmpty) return null;
    final provenance = BridgeStoryProvenance.fromSceneDescription(
      page.sceneDescription,
    );
    if (provenance == null) return null;
    final bytes = illustrationBytesById[provenance.illustrationId];
    if (bytes == null || bytes.isEmpty) return null;
    try {
      final illustration = pw.MemoryImage(bytes);
      final width = illustration.width ?? 0;
      final height = illustration.height ?? 0;
      return width > 0 && height > 0 ? illustration : null;
    } on Object {
      return null;
    }
  }

  /// The book's dedicated cover picture, or null when it has none or it will
  /// not decode; the cover then falls back to the first page's picture.
  pw.MemoryImage? _ownCover(
    StoryBook story,
    Map<String, Uint8List> illustrationBytesById,
  ) {
    final bytes = illustrationBytesById[story.content.coverId];
    if (bytes == null || bytes.isEmpty) return null;
    try {
      final picture = pw.MemoryImage(bytes);
      return (picture.width ?? 0) > 0 && (picture.height ?? 0) > 0
          ? picture
          : null;
    } on Object {
      return null;
    }
  }

  /// Loads the body pair plus the one display face this language needs.
  ///
  /// Loads sequentially: concurrent [AssetBundle.load] calls combined with
  /// `Future.wait` resolve to an empty list under the Flutter test binding.
  Future<_StoryPdfFonts> _loadFonts(AppLanguage language) async {
    final wordmark = await _assetBundle.load(
      'assets/fonts/Baloo2-Hero-ExtraBold.ttf',
    );
    final bodyLatin = await _assetBundle.load(_bodyLatinAsset);
    final bodyArabic = await _assetBundle.load(_bodyArabicAsset);
    final isArabic = language == AppLanguage.arabic;
    final display = await _assetBundle.load(
      isArabic ? _displayArabicAsset : _displayLatinAsset,
    );
    return _StoryPdfFonts(
      bodyFont: PdfTtfFont(PdfDocument(), isArabic ? bodyArabic : bodyLatin),
      otherFont: PdfTtfFont(PdfDocument(), isArabic ? bodyLatin : bodyArabic),
      wordmark: pw.Font.ttf(wordmark),
      bodyLatin: pw.Font.ttf(bodyLatin),
      bodyArabic: pw.Font.ttf(bodyArabic),
      display: pw.Font.ttf(display),
      isArabic: isArabic,
    );
  }

  /// Creates document metadata and a font theme appropriate for the story.
  pw.Document _document(_Book book) {
    return pw.Document(
      title: book.story.content.title,
      author: _brandName,
      creator: _brandName,
      theme: pw.ThemeData.withFont(
        base: book.fonts.body,
        bold: book.fonts.body,
        fontFallback: <pw.Font>[book.fonts.bodyFallback, book.fonts.display],
      ),
    );
  }

  /// The page theme every sheet of the book shares.
  pw.PageTheme _pageTheme(
    _Book book, {
    required pw.EdgeInsets margin,
    bool spread = false,
  }) {
    return pw.PageTheme(
      pageFormat: spread ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
      margin: margin,
      textDirection: book.layout.textDirection,
      theme: book.theme,
      buildBackground: (_) => pw.Container(color: book.palette.wash),
    );
  }

  /// Adds the cover: the book's drawn cover when it has one, else its first
  /// picture (the opening scene), then its title and the hero.
  void _addCover(
    pw.Document document,
    _Book book,
    pw.MemoryImage? coverPhoto,
    Map<int, pw.MemoryImage> illustrations, {
    pw.MemoryImage? ownCover,
  }) {
    final cover = illustrations.isEmpty
        ? null
        : illustrations[book.story.content.pages.first.number] ??
              illustrations.values.first;
    document.addPage(
      pw.Page(
        pageTheme: _pageTheme(
          book,
          margin: const pw.EdgeInsets.fromLTRB(46, 42, 46, 38),
        ),
        build: (_) => _cover(
          book,
          ownCover ?? cover,
          coverPhoto,
          portrait: ownCover != null,
        ),
      ),
    );
  }

  /// Composes the cover, including the portrait only when it was supplied.
  pw.Widget _cover(
    _Book book,
    pw.MemoryImage? cover,
    pw.MemoryImage? coverPhoto, {
    bool portrait = false,
  }) {
    final pictureHeight =
        (coverPhoto == null
            ? (portrait &&
                      book.story.content.title.length <= 52 &&
                      book.bilingual == null
                  ? 486.0
                  : _coverPictureHeight)
            : _coverPictureHeightWithPhoto) -
        (book.bilingual == null ? 0 : _bilingualCoverRoom);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: <pw.Widget>[
        pw.SizedBox(width: double.infinity, height: 0),
        _brandMark(book),
        pw.SizedBox(height: 10),
        if (cover != null)
          _framedPicture(
            book,
            cover,
            height: pictureHeight,
            // The drawn cover is 2:3, so it gets a portrait frame, not a crop.
            width: portrait ? pictureHeight * 2 / 3 : null,
          )
        else
          _coverOrnament(book, height: pictureHeight),
        pw.SizedBox(height: 30),
        PdfBookText(
          book.story.content.title,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            font: book.fonts.display,
            fontFallback: book.fonts.fallbacks,
            fontSize: 32,
            color: book.palette.ink,
            lineSpacing: 3,
          ),
        ),
        if (book.bilingual != null) _bilingualCoverTitle(book),
        if (book.options.showHeroOnCover) ...<pw.Widget>[
          pw.SizedBox(height: 14),
          PdfBookText(
            book.text.pdfForHero(book.story.content.request.heroName),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 15, color: book.palette.accent),
          ),
        ],
        if (coverPhoto != null) ...<pw.Widget>[
          pw.SizedBox(height: 22),
          pw.Container(
            width: _coverPhotoSize,
            height: _coverPhotoSize,
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(_corner),
              border: pw.Border.all(color: book.palette.accent, width: 3),
              image: pw.DecorationImage(image: coverPhoto),
            ),
          ),
        ],
      ],
    );
  }

  /// Adds the dedication page that names the book's owner.
  void _addDedication(pw.Document document, _Book book) {
    document.addPage(
      pw.Page(
        pageTheme: _pageTheme(
          book,
          margin: const pw.EdgeInsets.fromLTRB(58, 90, 58, 70),
        ),
        build: (_) => pw.Center(child: _dedication(book)),
      ),
    );
  }

  /// Type size of the personal message: shrinks as the message grows so the
  /// longest one the sheet allows still sits inside the card.
  double _dedicationFontSize(String message) {
    final length = message.runes.length;
    if (length <= 80) return 15;
    if (length <= 160) return 13;
    return 11.5;
  }

  /// Composes the dedication card: badge, owner, moral, the parent's message
  /// and, when asked for, the creation date.
  pw.Widget _dedication(_Book book) {
    final symbol = book.kingdomSymbol;
    final message = book.options.printableDedication;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 34, vertical: 40),
      decoration: pw.BoxDecoration(
        color: book.palette.panel,
        borderRadius: pw.BorderRadius.circular(_corner + 6),
        border: pw.Border.all(color: book.palette.soft, width: 1),
      ),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: <pw.Widget>[
          if (symbol != null) ...<pw.Widget>[
            pw.CustomPaint(
              size: const PdfPoint(_symbolSize, _symbolSize),
              painter: (canvas, size) => paintKingdomSymbol(
                canvas,
                size,
                symbol,
                color: book.palette.accent,
                background: book.palette.panel,
              ),
            ),
            pw.SizedBox(height: 22),
          ],
          PdfBookText(
            book.text.pdfBelongsTo(book.story.content.request.heroName),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              font: book.fonts.display,
              fontFallback: book.fonts.fallbacks,
              fontSize: 22,
              color: book.palette.ink,
              lineSpacing: 3,
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Container(
            width: 70,
            height: 3,
            decoration: pw.BoxDecoration(
              color: book.palette.accent,
              borderRadius: pw.BorderRadius.circular(2),
            ),
          ),
          pw.SizedBox(height: 18),
          PdfBookText(
            pdfMoral(book.story, book.text),
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 13,
              color: book.palette.accent,
              lineSpacing: 5,
            ),
          ),
          if (message.isNotEmpty) ...<pw.Widget>[
            pw.SizedBox(height: 22),
            PdfBookText(
              message,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: _dedicationFontSize(message),
                lineSpacing: 5,
                color: book.palette.ink,
              ),
            ),
          ],
          if (book.options.showDate) ...<pw.Widget>[
            pw.SizedBox(height: 26),
            PdfBookText(
              book.text.pdfMadeOn(book.createdOn),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 10, color: book.palette.ink),
            ),
          ],
        ],
      ),
    );
  }

  /// Alternates stacked and side-by-side illustrated sheets.
  ///
  /// Still a [pw.MultiPage], so prose longer than one sheet continues rather
  /// than being clipped — a demo story's pages can be much longer than the two
  /// to four sentences the local model is asked for.
  void _addStoryPage(
    pw.Document document,
    _Book book,
    StoryPage page,
    pw.MemoryImage? illustration,
  ) {
    final spread =
        illustration != null &&
        book.layout.useSpread(page) &&
        _textHeight(book, page, 300) < 420;
    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(
          book,
          spread: spread,
          margin: spread
              ? const pw.EdgeInsets.symmetric(horizontal: 32, vertical: 28)
              : const pw.EdgeInsets.fromLTRB(40, 44, 40, 44),
        ),
        footer: (_) => _footer(book, page),
        build: (_) => <pw.Widget>[
          if (spread)
            // Row follows the page text direction, including the picture position.
            pw.SizedBox(
              height: 484,
              child: pw.Row(
                children: [
                  if (page.number % 4 == 0)
                    pw.Expanded(child: _readingText(book, page, page.text)),
                  if (page.number % 4 == 0) pw.SizedBox(width: 30),
                  pw.SizedBox(
                    width: 440,
                    child: _framedPicture(book, illustration, height: 440),
                  ),
                  if (page.number % 4 != 0) pw.SizedBox(width: 30),
                  if (page.number % 4 != 0)
                    pw.Expanded(child: _readingText(book, page, page.text)),
                ],
              ),
            )
          else ...[
            if (illustration != null) ...<pw.Widget>[
              _storyArt(book, page, illustration),
              pw.SizedBox(height: 22),
            ],
            for (final (index, passage)
                in book.layout.passagesOf(page).indexed) ...<pw.Widget>[
              if (index > 0) pw.SizedBox(height: 14),
              if (illustration != null)
                _readingText(book, page, passage, centered: true)
              else
                _prosePanel(
                  book,
                  page,
                  passage,
                  // Only the first panel opens the page with the title.
                  illustrated: index > 0,
                ),
            ],
          ],
        ],
      ),
    );
  }

  /// Keep the entire picture in view even when a longer passage needs room.
  pw.Widget _storyArt(_Book book, StoryPage page, pw.MemoryImage image) {
    final width = PdfPageFormat.a4.width - 80;
    final ratio = (image.width ?? 1) / (image.height ?? 1);
    final body = PdfPageFormat.a4.height - 88;
    final cap = body * _illustrationHeightShare;
    final room = body - 92 - _textHeight(book, page, width - 24);
    final height = math.min(width / ratio, room.clamp(cap / 2, cap).toDouble());
    return pw.Align(
      alignment: pw.Alignment.center,
      child: _framedPicture(
        book,
        image,
        height: height,
        width: math.min(width, height * ratio),
      ),
    );
  }

  static double _readingSize(StoryPage page) => page.text.length <= 170
      ? 19
      : page.text.length <= 280
      ? 17
      : page.text.length <= 420
      ? 15.5
      : 13.5;

  double _textHeight(_Book book, StoryPage page, double width) {
    final font = book.fonts.bodyFont;
    final size = _readingSize(page);
    final lines = ProseFitter(
      measure: (value, size) => book.fonts.widthOf(value) * size,
    ).linesOf(book.layout.passagesOf(page).first, size, width);
    return lines * (size * math.max(1.2, font.ascent - font.descent) + 6);
  }

  pw.Widget _readingText(
    _Book book,
    StoryPage page,
    String passage, {
    bool centered = false,
  }) => pw.Container(
    width: double.infinity,
    padding: pw.EdgeInsets.symmetric(horizontal: centered ? 12 : 0),
    child: PdfBookText(
      passage,
      textAlign: centered && passage.length <= 175
          ? pw.TextAlign.center
          : pw.TextAlign.start,
      style: pw.TextStyle(
        fontSize: _readingSize(page),
        lineSpacing: 6,
        color: book.palette.ink,
      ),
    ),
  );

  static double _proseSize({required bool long}) => long ? 13.5 : 15.5;
  static double _proseSpacing({required bool long}) => long ? 5 : 8;

  /// The prose panel: generous line spacing on a soft rounded surface.
  ///
  /// The short accent bar above the prose and the roomier inner edge both sit
  /// on the side reading starts from, so an Arabic panel is the mirror image of
  /// an English one rather than the same panel with mirrored text in it.
  ///
  /// A page with no picture is not a page with a hole: it gets the story's
  /// title above the prose, so the sheet still reads as a designed page of a
  /// book rather than as a paragraph adrift on A4.
  pw.Widget _prosePanel(
    _Book book,
    StoryPage page,
    String passage, {
    required bool illustrated,
  }) {
    final long = book.layout.isLong(page);
    return pw.Container(
      width: double.infinity,
      padding: book.layout.prosePanelInsets,
      decoration: pw.BoxDecoration(
        color: book.palette.panel,
        borderRadius: pw.BorderRadius.circular(_corner),
        border: pw.Border.all(color: book.palette.soft, width: 1),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          if (!illustrated) ...<pw.Widget>[
            pw.Container(
              alignment: book.layout.accentBarAlignment,
              child: PdfBookText(
                book.story.content.title,
                style: pw.TextStyle(
                  font: book.fonts.display,
                  fontFallback: book.fonts.fallbacks,
                  fontSize: 19,
                  color: book.palette.ink,
                ),
              ),
            ),
            pw.SizedBox(height: 14),
          ],
          pw.Container(
            alignment: book.layout.accentBarAlignment,
            child: pw.Container(
              width: 48,
              height: 3,
              decoration: pw.BoxDecoration(
                color: book.palette.accent,
                borderRadius: pw.BorderRadius.circular(2),
              ),
            ),
          ),
          pw.SizedBox(height: 16),
          PdfBookText(
            passage,
            textAlign: pw.TextAlign.start,
            style: pw.TextStyle(
              fontSize: _proseSize(long: long),
              lineSpacing: _proseSpacing(long: long),
              color: book.palette.ink,
            ),
          ),
        ],
      ),
    );
  }

  /// Adds one optional sheet whose content shrinks, never overflows.
  ///
  /// Hero names and translations vary in length, and a [pw.Page] that cannot
  /// fit its child fails the whole export. Scaling the content down to the
  /// sheet keeps every line, so nothing is clipped without anyone noticing.
  void _addFittedPage(
    pw.Document document,
    _Book book,
    pw.Widget content, {
    pw.Alignment alignment = pw.Alignment.topCenter,
  }) {
    document.addPage(
      pw.Page(
        pageTheme: _pageTheme(
          book,
          margin: const pw.EdgeInsets.fromLTRB(50, 60, 50, 50),
        ),
        build: (_) => pw.FittedBox(
          fit: pw.BoxFit.scaleDown,
          alignment: alignment,
          child: pw.SizedBox(
            width: _optionalSheetWidth,
            child: pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 3),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  /// A display-face heading, with the short accent rule under it.
  pw.Widget _sheetHeading(_Book book, String heading, {double size = 26}) {
    return pw.Column(
      children: <pw.Widget>[
        PdfBookText(
          heading,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            font: book.fonts.display,
            fontFallback: book.fonts.fallbacks,
            fontSize: size,
            color: book.palette.ink,
            lineSpacing: 3,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Container(
          width: 70,
          height: 3,
          decoration: pw.BoxDecoration(
            color: book.palette.accent,
            borderRadius: pw.BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  /// A thin ruled line to write on.
  pw.Widget _writingLine(_Book book, {double gap = 26}) {
    return pw.Container(
      margin: pw.EdgeInsets.only(top: gap),
      height: 1,
      color: book.palette.soft,
    );
  }

  /// Adds a page of questions to talk about, each with lines to answer on.
  void _addReflectionQuestions(pw.Document document, _Book book) {
    final name = book.story.content.request.heroName;
    final questions = <String>[
      book.text.pdfQuestionFavourite,
      book.text.pdfQuestionKind,
      book.text.pdfQuestionFeeling(name),
      book.text.pdfQuestionYou,
    ];
    _addFittedPage(
      document,
      book,
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          _sheetHeading(book, book.text.pdfQuestionsHeading),
          pw.SizedBox(height: 26),
          for (final question in questions) ...<pw.Widget>[
            pw.Container(
              padding: const pw.EdgeInsets.fromLTRB(22, 16, 22, 18),
              decoration: pw.BoxDecoration(
                color: book.palette.panel,
                borderRadius: pw.BorderRadius.circular(_corner),
                border: pw.Border.all(color: book.palette.soft, width: 1),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: <pw.Widget>[
                  PdfBookText(
                    question,
                    style: pw.TextStyle(
                      fontSize: 14.5,
                      lineSpacing: 5,
                      color: book.palette.ink,
                    ),
                  ),
                  _writingLine(book, gap: 30),
                  _writingLine(book, gap: 28),
                ],
              ),
            ),
            pw.SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  /// Adds a draw-and-write page: a frame for the favourite scene, a word, and
  /// a sentence to remember.
  void _addActivityPage(pw.Document document, _Book book) {
    _addFittedPage(
      document,
      book,
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          _sheetHeading(book, book.text.pdfActivityHeading),
          pw.SizedBox(height: 24),
          PdfBookText(
            book.text.pdfActivityDraw,
            style: pw.TextStyle(fontSize: 14.5, color: book.palette.accent),
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            height: 330,
            alignment: book.layout.isRtl
                ? pw.Alignment.bottomLeft
                : pw.Alignment.bottomRight,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: book.palette.panel,
              borderRadius: pw.BorderRadius.circular(_corner),
              border: pw.Border.all(color: book.palette.soft, width: 1.5),
            ),
            child: pw.CustomPaint(
              size: const PdfPoint(_symbolSize, _symbolSize),
              painter: (canvas, size) => paintKingdomSymbol(
                canvas,
                size,
                book.kingdomSymbol ?? KingdomSymbol.sparkles,
                color: book.palette.soft,
                background: book.palette.panel,
              ),
            ),
          ),
          pw.SizedBox(height: 26),
          PdfBookText(
            book.text.pdfActivityWord,
            style: pw.TextStyle(fontSize: 14.5, color: book.palette.accent),
          ),
          _writingLine(book, gap: 30),
          pw.SizedBox(height: 26),
          PdfBookText(
            book.text.pdfActivityRemember,
            style: pw.TextStyle(fontSize: 14.5, color: book.palette.accent),
          ),
          _writingLine(book, gap: 30),
          _writingLine(book, gap: 28),
        ],
      ),
    );
  }

  /// Adds a reading certificate for the hero, with lines for a date and a
  /// signature to fill in by hand.
  void _addCertificate(pw.Document document, _Book book) {
    final request = book.story.content.request;
    final symbol = book.kingdomSymbol ?? KingdomSymbol.sparkles;
    pw.Widget signLine(String label) {
      return pw.Expanded(
        child: pw.Column(
          children: <pw.Widget>[
            pw.Container(height: 1, color: book.palette.accent),
            pw.SizedBox(height: 6),
            PdfBookText(
              label,
              style: pw.TextStyle(fontSize: 11, color: book.palette.ink),
            ),
          ],
        ),
      );
    }

    _addFittedPage(
      document,
      book,
      alignment: pw.Alignment.center,
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 34, vertical: 52),
        decoration: pw.BoxDecoration(
          color: book.palette.panel,
          borderRadius: pw.BorderRadius.circular(_corner + 6),
          border: pw.Border.all(color: book.palette.accent, width: 4),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: <pw.Widget>[
            pw.CustomPaint(
              size: const PdfPoint(64, 64),
              painter: (canvas, size) => paintKingdomSymbol(
                canvas,
                size,
                symbol,
                color: book.palette.accent,
                background: book.palette.panel,
              ),
            ),
            pw.SizedBox(height: 24),
            _sheetHeading(book, book.text.pdfCertificateHeading, size: 30),
            pw.SizedBox(height: 30),
            PdfBookText(
              request.heroName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                font: book.fonts.display,
                fontFallback: book.fonts.fallbacks,
                fontSize: 28,
                color: book.palette.accent,
                lineSpacing: 3,
              ),
            ),
            pw.SizedBox(height: 18),
            PdfBookText(
              book.text.pdfCertificateBody(book.story.content.title),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: 15,
                lineSpacing: 7,
                color: book.palette.ink,
              ),
            ),
            pw.SizedBox(height: 56),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: <pw.Widget>[
                if (book.options.showDate) ...<pw.Widget>[
                  signLine(book.text.pdfCertificateDate),
                  pw.SizedBox(width: 40),
                ],
                signLine(book.text.pdfCertificateSigned),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Adds the closing sheet: the lesson, the app mark, and nothing private.
  void _addBackCover(pw.Document document, _Book book) {
    final closing = pdfClosingWords(book.story, book.text);
    document.addPage(
      pw.Page(
        pageTheme: _pageTheme(
          book,
          margin: const pw.EdgeInsets.fromLTRB(58, 56, 58, 56),
        ),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: <pw.Widget>[
            if (closing.length < 275) ...[
              pw.CustomPaint(
                size: const PdfPoint(92, 92),
                painter: (canvas, size) => paintKingdomSymbol(
                  canvas,
                  size,
                  KingdomSymbol.sparkles,
                  color: book.palette.accent,
                  background: book.palette.wash,
                ),
              ),
              pw.SizedBox(height: 24),
            ],
            PdfBookText(
              book.text.pdfTheEnd,
              style: pw.TextStyle(
                font: book.fonts.display,
                fontFallback: book.fonts.fallbacks,
                fontSize: 30,
                color: book.palette.ink,
              ),
            ),
            pw.SizedBox(height: 40),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 32,
              ),
              decoration: pw.BoxDecoration(
                color: book.palette.panel,
                borderRadius: pw.BorderRadius.circular(_corner + 6),
                border: pw.Border.all(color: book.palette.soft, width: 1),
              ),
              child: pw.Column(
                children: <pw.Widget>[
                  PdfBookText(
                    book.text.pdfMoralHeading,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      font: book.fonts.display,
                      fontFallback: book.fonts.fallbacks,
                      fontSize: 15,
                      color: book.palette.accent,
                    ),
                  ),
                  pw.SizedBox(height: 14),
                  PdfBookText(
                    closing,
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(
                      fontSize: 14,
                      lineSpacing: 6,
                      color: book.palette.ink,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 46),
            _brandMark(book),
          ],
        ),
      ),
    );
  }

  /// One picture in a rounded frame with a quiet border.
  pw.Widget _framedPicture(
    _Book book,
    pw.MemoryImage picture, {
    required double height,
    double? width,
  }) {
    return pw.Container(
      width: width ?? double.infinity,
      height: height,
      decoration: pw.BoxDecoration(
        color: book.palette.panel,
        borderRadius: pw.BorderRadius.circular(_corner),
        border: pw.Border.all(color: book.palette.soft, width: 1.5),
        image: pw.DecorationImage(image: picture),
      ),
    );
  }

  /// A quiet drawn panel standing in for a cover picture the family has none of.
  pw.Widget _coverOrnament(_Book book, {required double height}) {
    return pw.Container(
      width: double.infinity,
      height: height,
      decoration: pw.BoxDecoration(
        color: book.palette.panel,
        borderRadius: pw.BorderRadius.circular(_corner),
        border: pw.Border.all(color: book.palette.soft, width: 1.5),
      ),
      child: pw.Center(
        child: pw.CustomPaint(
          size: const PdfPoint(120, 120),
          painter: (canvas, size) => paintKingdomSymbol(
            canvas,
            size,
            book.kingdomSymbol ?? KingdomSymbol.sparkles,
            color: book.palette.soft,
            background: book.palette.panel,
          ),
        ),
      ),
    );
  }

  /// The small app mark, printed without any child information.
  pw.Widget _brandMark(_Book book, {double size = 34}) {
    const colors = [
      PdfColor.fromInt(0xFF653CCB),
      PdfColor.fromInt(0xFFD4386D),
      PdfColor.fromInt(0xFF087F8A),
      PdfColor.fromInt(0xFFE46213),
      PdfColor.fromInt(0xFF7442C9),
      PdfColor.fromInt(0xFF027C99),
      PdfColor.fromInt(0xFFC52F65),
    ];
    // The Latin brand always reads left to right, even inside Arabic pages.
    return pw.Directionality(
      textDirection: pw.TextDirection.ltr,
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          for (final (index, letter)
              in _brandName.replaceAll(' ', '').split('').indexed) ...[
            if (index == 3) pw.SizedBox(width: size * .19),
            PdfBookText(
              letter,
              style: pw.TextStyle(
                font: book.fonts.wordmark,
                fontSize: size,
                color: colors[index],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// A star marks the current story page, independent of front matter.
  pw.Widget _footer(_Book book, StoryPage page) {
    final count = book.story.content.pages.length;
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(top: 10, bottom: 10),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          if (count <= 12)
            for (var number = 1; number <= count; number++)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 4),
                child: number == page.number
                    ? pw.CustomPaint(
                        size: const PdfPoint(16, 16),
                        painter: (canvas, size) => paintKingdomSymbol(
                          canvas,
                          size,
                          KingdomSymbol.star,
                          color: book.palette.accent,
                          background: book.palette.wash,
                        ),
                      )
                    : pw.Container(
                        width: 4,
                        height: 4,
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          color: book.palette.soft,
                        ),
                      ),
              ),
          pw.SizedBox(width: 10),
          PdfBookText(
            book.text.pdfPageBadge(page.number, count),
            style: pw.TextStyle(fontSize: 11, color: book.palette.accent),
          ),
        ],
      ),
    );
  }
}

/// Everything one render of one book needs, resolved once.
class _Book {
  _Book({
    required this.story,
    required this.fonts,
    required this.text,
    required this.layout,
    required this.palette,
    required this.kingdomSymbol,
    required this.options,
    this.theme,
    this.bilingual,
  });

  /// Theme carried by every sheet of this book when it shares a document with
  /// books in other scripts; null lets the document's own theme apply.
  final pw.ThemeData? theme;

  /// The second language printed beside the story; null for a one-language book.
  final _Bilingual? bilingual;

  final StoryBook story;
  final _StoryPdfFonts fonts;
  final AppLocalizations text;
  final StoryPdfLayout layout;
  final StoryPdfPalette palette;
  final KingdomSymbol? kingdomSymbol;
  final StoryPdfOptions options;

  /// The story's creation day, written the way the story's language writes it.
  ///
  /// The month-name tables are loaded here rather than relied on: a PDF can be
  /// exported without any Flutter localization delegate having run, and `intl`
  /// throws instead of guessing. A language `intl` has no calendar for — Somali
  /// on some versions — falls back to English month names rather than to no
  /// date at all.
  String get createdOn {
    _ensureDateFormatting();
    final code = layout.language.code;
    return DateFormat.yMMMMd(
      DateFormat.localeExists(code) ? code : 'en',
    ).format(story.createdAt.toLocal());
  }
}

/// Whether `intl`'s per-locale calendar data has already been loaded.
bool _dateFormattingLoaded = false;

/// Loads `intl`'s calendar data once per process.
void _ensureDateFormatting() {
  if (_dateFormattingLoaded) return;
  initializeDateFormatting();
  _dateFormattingLoaded = true;
}

/// Fonts loaded once for a single local PDF build operation.
class _StoryPdfFonts {
  const _StoryPdfFonts({
    required this.bodyFont,
    required this.otherFont,
    required this.wordmark,
    required this.bodyLatin,
    required this.bodyArabic,
    required this.display,
    required this.isArabic,
  });

  /// The body face as a bare PDF font, kept to measure prose before drawing.
  final PdfFont bodyFont;

  /// The other script's body face, for a name written in it.
  final PdfFont otherFont;

  /// Width of [value] at one point, each letter in the face that has it.
  double widthOf(String value) {
    var width = 0.0;
    for (final rune in value.runes) {
      final font = bodyFont.isRuneSupported(rune) ? bodyFont : otherFont;
      width += font.glyphMetrics(rune).advanceWidth;
    }
    return width;
  }

  final pw.Font wordmark;
  final pw.Font bodyLatin;
  final pw.Font bodyArabic;
  final pw.Font display;
  final bool isArabic;

  /// Body face of the story's own script.
  pw.Font get body => isArabic ? bodyArabic : bodyLatin;

  /// Body face of the other script, kept as a fallback.
  pw.Font get bodyFallback => isArabic ? bodyLatin : bodyArabic;

  /// Fallbacks for display text, so a title never prints a blank box.
  List<pw.Font> get fallbacks => <pw.Font>[body, bodyFallback];
}

/// Fonts shared by every book of one family volume.
///
/// One entry per script (Latin or Arabic), so a volume of three English books
/// and one Arabic book embeds two body faces instead of four, and the volume's
/// own pages use the very faces the stories use.
class StoryPdfFontCache {
  final Map<bool, _StoryPdfFonts> _byScript = <bool, _StoryPdfFonts>{};

  /// Loads the faces [language] needs through [service], once per script.
  Future<void> ensure(StoryPdfService service, AppLanguage language) async {
    final isArabic = language == AppLanguage.arabic;
    if (_byScript.containsKey(isArabic)) return;
    _byScript[isArabic] = await service._loadFonts(language);
  }

  _StoryPdfFonts _of(AppLanguage language) {
    final fonts = _byScript[language == AppLanguage.arabic];
    if (fonts == null) {
      throw StateError('Fonts for ${language.code} have not been loaded.');
    }
    return fonts;
  }

  /// Document theme (body face plus fallbacks) for [language]'s script.
  pw.ThemeData themeFor(AppLanguage language) {
    final fonts = _of(language);
    return pw.ThemeData.withFont(
      base: fonts.body,
      bold: fonts.body,
      fontFallback: <pw.Font>[fonts.bodyFallback, fonts.display],
    );
  }

  /// The rounded display face for titles in [language]'s script.
  pw.Font displayFor(AppLanguage language) => _of(language).display;

  /// Fonts a display string should fall back to, so no title prints a box.
  List<pw.Font> fallbacksFor(AppLanguage language) => _of(language).fallbacks;

  /// The app wordmark face; identical for every language.
  pw.Font wordmarkFor(AppLanguage language) => _of(language).wordmark;
}
