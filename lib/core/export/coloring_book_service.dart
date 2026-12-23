import 'package:flutter/services.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/pdf_book_text.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/export/story_pdf_layout.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Tells which page is being drawn and how far along it is.
///
/// [page] counts from 1, [total] is the number of story pages, and
/// [fraction] (0 to 1) is progress through the whole book.
typedef ColoringProgress = void Function(int page, int total, double fraction);

/// Frame height of a picture that has a caption below it, and one that does not.
const _pictureHeightWithCaption = 470.0;
const _pictureHeightAlone = 650.0;

/// Corner radius of the black frame around every drawing.
const _frameCorner = 16.0;

/// Builds a printable coloring book from an approved story's pictures.
///
/// Each picture is turned into black lines on white by [LineArt] on this
/// device; the stored pictures are never touched, nothing is uploaded and the
/// hero's reference photo is never used. The result is printed in black and
/// white only, so it suits any printer and costs almost no ink beyond the
/// lines themselves.
class ColoringBookService {
  /// Creates a builder using Flutter's bundled asset loader.
  ColoringBookService({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  final AssetBundle _assetBundle;

  /// Renders the coloring book for [story].
  ///
  /// A page whose picture is missing, unreadable, blank or too pale to give
  /// clear lines prints an empty frame ("draw your own picture here") and is
  /// named in the returned gaps, so the parent can decide whether to go on.
  /// [captions] prints the page's words under its picture.
  ///
  /// Work is done in short slices (see [LineArt.trace]); [onProgress] reports
  /// after each step and [token] stops the build with [LineArtCancelled].
  /// The book's own words are printed in the story's language.
  Future<({Uint8List bytes, List<PdfPictureGap> gaps})> build(
    StoryBook story, {
    Map<String, Uint8List> illustrationBytesById = const <String, Uint8List>{},
    bool captions = true,
    LineArtToken? token,
    ColoringProgress? onProgress,
    Future<void> Function()? yieldToEventLoop,
  }) async {
    final request = story.content.request;
    final language = request.presentation.language;
    final fonts = await _loadFonts(language);
    final text = await AppLocalizations.delegate.load(language.locale);
    final layout = StoryPdfLayout(language);
    final pages = story.content.pages;

    final drawings = <int, pw.MemoryImage>{};
    final gaps = <PdfPictureGap>[];
    for (final (index, page) in pages.indexed) {
      final result = await _trace(
        page,
        illustrationBytesById,
        token: token,
        yieldToEventLoop: yieldToEventLoop,
        onProgress: (fraction) => onProgress?.call(
          index + 1,
          pages.length,
          (index + fraction) / pages.length,
        ),
      );
      final drawing = result.png;
      if (drawing != null) {
        drawings[page.number] = pw.MemoryImage(drawing);
      } else {
        gaps.add(
          PdfPictureGap(pageNumber: page.number, reason: result.reason!),
        );
      }
    }

    final book = _Book(
      story: story,
      fonts: fonts,
      text: text,
      layout: layout,
      captions: captions,
    );
    final document = pw.Document(
      title: '${story.content.title} - ${text.pdfColoringBook}',
      author: 'Iam Hero',
      creator: 'Iam Hero',
      theme: pw.ThemeData.withFont(
        base: fonts.body,
        bold: fonts.body,
        fontFallback: <pw.Font>[fonts.bodyFallback, fonts.display],
      ),
    );
    _addCover(document, book);
    for (final page in pages) {
      _addPage(document, book, page, drawings[page.number]);
    }
    return (bytes: await document.save(), gaps: gaps);
  }

  /// Draws one page's picture, or says why it could not be.
  Future<({Uint8List? png, PdfPictureGapReason? reason})> _trace(
    StoryPage page,
    Map<String, Uint8List> bytesById, {
    required void Function(double fraction) onProgress,
    LineArtToken? token,
    Future<void> Function()? yieldToEventLoop,
  }) async {
    final provenance = BridgeStoryProvenance.fromSceneDescription(
      page.sceneDescription,
    );
    final bytes = provenance == null
        ? null
        : bytesById[provenance.illustrationId];
    if (bytes == null || bytes.isEmpty) {
      return (png: null, reason: PdfPictureGapReason.missing);
    }
    final result = await LineArt.trace(
      bytes,
      token: token,
      onProgress: onProgress,
      yieldToEventLoop: yieldToEventLoop,
    );
    return (
      png: result.png,
      reason: switch (result.failure) {
        null => null,
        LineArtFailure.unreadable => PdfPictureGapReason.unreadable,
        LineArtFailure.blank => PdfPictureGapReason.blank,
        LineArtFailure.lowContrast => PdfPictureGapReason.lowContrast,
      },
    );
  }

  /// Loads the body pair plus the one display face this language needs.
  ///
  /// Sequential on purpose: concurrent `AssetBundle.load` calls resolve empty
  /// under the Flutter test binding.
  Future<_Fonts> _loadFonts(AppLanguage language) async {
    final isArabic = language == AppLanguage.arabic;
    final latin = await _assetBundle.load('assets/fonts/NotoSans-Regular.ttf');
    final arabic = await _assetBundle.load(
      'assets/fonts/NotoNaskhArabic-Regular.ttf',
    );
    final display = await _assetBundle.load(
      isArabic
          ? 'assets/fonts/Amiri-Bold.ttf'
          : 'assets/fonts/Baloo2-Variable.ttf',
    );
    return _Fonts(
      bodyLatin: pw.Font.ttf(latin),
      bodyArabic: pw.Font.ttf(arabic),
      display: pw.Font.ttf(display),
      isArabic: isArabic,
    );
  }

  pw.PageTheme _pageTheme(_Book book, pw.EdgeInsets margin) {
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: margin,
      textDirection: book.layout.textDirection,
    );
  }

  /// Title, "coloring book" and the hero's name, in plain black on white.
  void _addCover(pw.Document document, _Book book) {
    final request = book.story.content.request;
    document.addPage(
      pw.Page(
        pageTheme: _pageTheme(book, const pw.EdgeInsets.all(56)),
        build: (_) => pw.Center(
          child: pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 60,
            ),
            decoration: pw.BoxDecoration(
              borderRadius: pw.BorderRadius.circular(_frameCorner * 2),
              border: pw.Border.all(color: PdfColors.black, width: 3),
            ),
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: <pw.Widget>[
                PdfBookText(
                  book.story.content.title,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    font: book.fonts.display,
                    fontFallback: book.fonts.fallbacks,
                    fontSize: 34,
                    lineSpacing: 4,
                  ),
                ),
                pw.SizedBox(height: 26),
                PdfBookText(
                  book.text.pdfColoringBook,
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    font: book.fonts.display,
                    fontFallback: book.fonts.fallbacks,
                    fontSize: 24,
                  ),
                ),
                pw.SizedBox(height: 22),
                PdfBookText(
                  book.text.pdfForHero(request.heroName),
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One sheet: the drawing in a black frame, then optionally the page's words.
  void _addPage(
    pw.Document document,
    _Book book,
    StoryPage page,
    pw.MemoryImage? drawing,
  ) {
    final height = book.captions
        ? _pictureHeightWithCaption
        : _pictureHeightAlone;
    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(
          book,
          const pw.EdgeInsets.fromLTRB(40, 40, 40, 36),
        ),
        footer: (_) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(top: 10),
          child: PdfBookText(
            book.text.pdfPageBadge(
              page.number,
              book.story.content.pages.length,
            ),
            style: const pw.TextStyle(fontSize: 10),
          ),
        ),
        build: (_) => <pw.Widget>[
          _frame(book, drawing, height),
          if (book.captions) ...<pw.Widget>[
            pw.SizedBox(height: 18),
            for (final (index, passage)
                in book.layout.passagesOf(page).indexed) ...<pw.Widget>[
              if (index > 0) pw.SizedBox(height: 10),
              PdfBookText(
                passage,
                style: const pw.TextStyle(fontSize: 15, lineSpacing: 5),
              ),
            ],
          ],
        ],
      ),
    );
  }

  /// The black frame holding a drawing, or an invitation to draw one.
  pw.Widget _frame(_Book book, pw.MemoryImage? drawing, double height) {
    return pw.Container(
      width: double.infinity,
      height: height,
      decoration: pw.BoxDecoration(
        borderRadius: pw.BorderRadius.circular(_frameCorner),
        border: pw.Border.all(color: PdfColors.black, width: 2),
      ),
      child: drawing != null
          ? pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Image(drawing, fit: pw.BoxFit.contain),
            )
          : pw.Center(
              child: PdfBookText(
                book.text.pdfColoringDrawHere,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  font: book.fonts.display,
                  fontFallback: book.fonts.fallbacks,
                  fontSize: 22,
                ),
              ),
            ),
    );
  }
}

class _Book {
  const _Book({
    required this.story,
    required this.fonts,
    required this.text,
    required this.layout,
    required this.captions,
  });

  final StoryBook story;
  final _Fonts fonts;
  final AppLocalizations text;
  final StoryPdfLayout layout;
  final bool captions;
}

class _Fonts {
  const _Fonts({
    required this.bodyLatin,
    required this.bodyArabic,
    required this.display,
    required this.isArabic,
  });

  final pw.Font bodyLatin;
  final pw.Font bodyArabic;
  final pw.Font display;
  final bool isArabic;

  pw.Font get body => isArabic ? bodyArabic : bodyLatin;
  pw.Font get bodyFallback => isArabic ? bodyLatin : bodyArabic;
  List<pw.Font> get fallbacks => <pw.Font>[body, bodyFallback];
}
