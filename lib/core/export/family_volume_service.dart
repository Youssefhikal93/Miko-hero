import 'dart:typed_data';

import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/pdf_book_text.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/export/story_pdf_layout.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/export/story_pdf_symbols.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Most books one family volume holds.
///
/// The whole file is built in memory on the parent's device, pictures
/// included, so it has to stay small enough for a phone browser tab. Twelve
/// books is a year of one story a month, and keeps the contents on one sheet.
const int maxVolumeBooks = 12;

/// Most story pages the chosen books may hold together before layout.
///
/// A book's long prose can flow onto extra sheets, so [maxVolumeSheets] is the
/// hard limit on the finished file; this one lets the chooser refuse early.
const int maxVolumeStoryPages = 120;

/// Most sheets the finished volume may have, measured after pagination.
const int maxVolumeSheets = 320;

/// Longest volume title, in characters.
const int maxVolumeTitleLength = 80;

/// Why a volume could not be made.
enum FamilyVolumeFailure {
  /// No book was chosen.
  empty,

  /// More than [maxVolumeBooks] books were chosen.
  tooManyBooks,

  /// The chosen books hold more than [maxVolumeStoryPages] story pages.
  tooManyStoryPages,

  /// The laid-out file passed [maxVolumeSheets] sheets.
  tooManySheets,

  /// A book that is not approved was chosen; drafts are never printed.
  notApproved,
}

/// A volume that was refused for a [reason] a parent can act on.
class FamilyVolumeException implements Exception {
  /// Creates the refusal.
  const FamilyVolumeException(this.reason);

  /// What to change.
  final FamilyVolumeFailure reason;

  @override
  String toString() => 'FamilyVolumeException(${reason.name})';
}

/// The parent stopped the volume while it was being made; nothing was kept.
class FamilyVolumeCancelled implements Exception {
  /// Creates the cancellation signal.
  const FamilyVolumeCancelled();

  @override
  String toString() => 'FamilyVolumeCancelled';
}

/// The parent's choices for one volume; per export, never stored.
class FamilyVolumeOptions {
  /// Creates the choices; the photo switch is off unless asked for.
  const FamilyVolumeOptions({
    this.title = '',
    this.dedication = '',
    this.includeCoverPhotos = false,
  });

  /// Title on the family cover, before tidying.
  final String title;

  /// Optional dedication page text, before tidying.
  final String dedication;

  /// Whether each hero's saved photo joins that story's title page.
  final bool includeCoverPhotos;

  /// The title as it prints: control characters gone, spaces collapsed and
  /// bounded to [maxVolumeTitleLength] whole characters. May be empty.
  String get printableTitle {
    final tidy = title
        .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final runes = tidy.runes;
    if (runes.length <= maxVolumeTitleLength) return tidy;
    return String.fromCharCodes(runes.take(maxVolumeTitleLength)).trimRight();
  }

  /// The dedication as it prints, bounded like a single book's message.
  String get printableDedication =>
      StoryPdfOptions(dedication: dedication).printableDedication;
}

/// What one book contributes beyond its text, read only when its turn comes.
class FamilyVolumeMaterial {
  /// Creates the per-book extras.
  const FamilyVolumeMaterial({
    this.illustrations = const <String, Uint8List>{},
    this.coverPhotoBase64,
    this.kingdomSymbol,
  });

  /// Stored page pictures by illustration identity.
  final Map<String, Uint8List> illustrations;

  /// The hero's photo, supplied only when the parent switched photos on.
  final String? coverPhotoBase64;

  /// The hero's favourite badge, if the profile still exists.
  final KingdomSymbol? kingdomSymbol;
}

/// Reads one book's pictures; called once per book so memory stays low.
typedef FamilyVolumeMaterialSource =
    Future<FamilyVolumeMaterial> Function(StoryBook story);

/// Called with the book being added (1-based) and the number of books.
typedef FamilyVolumeProgress = void Function(int book, int total);

/// One line of the printed contents, as computed after pagination.
class FamilyVolumeEntry {
  /// Creates a contents line.
  const FamilyVolumeEntry({
    required this.title,
    required this.language,
    required this.startPage,
    required this.pageCount,
  });

  /// The story's title.
  final String title;

  /// The language the story is printed in.
  final AppLanguage language;

  /// Page of the finished file the story's title page sits on (1-based).
  final int startPage;

  /// Sheets the story occupies, title page and closing page included.
  final int pageCount;
}

/// A finished volume and what is known about it.
class FamilyVolume {
  /// Wraps the file with its contents and gaps.
  const FamilyVolume({
    required this.bytes,
    required this.entries,
    required this.totalPages,
    required this.gaps,
  });

  /// The complete PDF.
  final Uint8List bytes;

  /// Contents exactly as printed.
  final List<FamilyVolumeEntry> entries;

  /// Sheets in the whole file.
  final int totalPages;

  /// Pages that expected a picture and have none, each naming its book.
  final List<PdfPictureGap> gaps;
}

/// Combines approved stories into one family PDF, entirely on this device.
///
/// The file is the family cover, a contents page, an optional dedication, then
/// each story as its own title page, pages and closing page, in the story's own
/// language, direction, palette and artwork. The volume's own sheets follow the
/// app language. Contents page numbers are read from the laid-out document, so
/// prose that flows onto extra sheets is counted. Reuses [StoryPdfService] for
/// every story sheet.
class FamilyVolumeService {
  /// Creates the builder over [stories], the single-book renderer.
  FamilyVolumeService({StoryPdfService? stories})
    : _stories = stories ?? StoryPdfService();

  final StoryPdfService _stories;

  /// Most stories shown by a picture on the family cover.
  static const int _coverPictures = 4;

  /// Builds the volume of [stories], in the order given.
  ///
  /// [language] is the app language the volume's own pages print in.
  /// [materialFor] is asked for one book's pictures at a time, and the result
  /// is dropped before the next book is read. The work yields to the event loop
  /// between books and stops with [FamilyVolumeCancelled] once [token] is
  /// cancelled, returning nothing. Throws [FamilyVolumeException] for an empty
  /// selection, a draft, or more books or pages than the limits allow.
  Future<FamilyVolume> build(
    List<StoryBook> stories, {
    required AppLanguage language,
    required FamilyVolumeMaterialSource materialFor,
    FamilyVolumeOptions options = const FamilyVolumeOptions(),
    LineArtToken? token,
    FamilyVolumeProgress? onProgress,
  }) async {
    _check(stories);
    final fonts = StoryPdfFontCache();
    await fonts.ensure(_stories, language);
    final text = await AppLocalizations.delegate.load(language.locale);
    final palette = StoryPdfPalette.forStyle(IllustrationStyle.pictureBook);
    final layout = StoryPdfLayout(language);
    final title = options.printableTitle.isEmpty
        ? 'Iam Hero'
        : options.printableTitle;
    final document = pw.Document(
      title: title,
      author: 'Iam Hero',
      creator: 'Iam Hero',
      theme: fonts.themeFor(language),
    );
    final entries = <FamilyVolumeEntry>[];
    final gaps = <PdfPictureGap>[];
    final pictures = <pw.MemoryImage>[];

    pw.PageTheme theme(pw.EdgeInsets margin) => pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: margin,
      textDirection: layout.textDirection,
      buildBackground: (_) => pw.Container(color: palette.wash),
    );

    document.addPage(
      pw.Page(
        pageTheme: theme(const pw.EdgeInsets.fromLTRB(46, 60, 46, 50)),
        build: (_) => _cover(
          fonts,
          language,
          palette,
          text,
          title,
          stories.length,
          pictures,
        ),
      ),
    );
    // Added now, painted when the file is saved: by then [entries] holds the
    // page every story really landed on after pagination, and [pictures] the
    // first picture of the first few stories for the cover.
    document.addPage(
      pw.Page(
        pageTheme: theme(const pw.EdgeInsets.fromLTRB(50, 60, 50, 50)),
        build: (_) =>
            _contents(fonts, language, palette, text, layout, entries),
      ),
    );
    final dedication = options.printableDedication;
    if (dedication.isNotEmpty) {
      document.addPage(
        pw.Page(
          pageTheme: theme(const pw.EdgeInsets.fromLTRB(58, 90, 58, 70)),
          build: (_) => pw.Center(
            child: _dedicationCard(fonts, language, palette, dedication),
          ),
        ),
      );
    }

    for (final (index, story) in stories.indexed) {
      _throwIfCancelled(token);
      onProgress?.call(index + 1, stories.length);
      // Let the screen draw the progress and handle a Cancel tap.
      await Future<void>.delayed(Duration.zero);
      _throwIfCancelled(token);
      final material = await materialFor(story);
      final section = await _stories.addToVolume(
        document,
        story,
        fonts: fonts,
        coverPhotoBase64: options.includeCoverPhotos
            ? material.coverPhotoBase64
            : null,
        illustrationBytesById: material.illustrations,
        kingdomSymbol: material.kingdomSymbol,
      );
      if (document.document.pdfPageList.pages.length > maxVolumeSheets) {
        throw const FamilyVolumeException(FamilyVolumeFailure.tooManySheets);
      }
      final picture = section.picture;
      if (picture != null && pictures.length < _coverPictures) {
        pictures.add(picture);
      }
      entries.add(
        FamilyVolumeEntry(
          title: story.content.title,
          language: story.content.request.presentation.language,
          startPage: section.firstPage,
          pageCount: section.pageCount,
        ),
      );
      gaps.addAll(<PdfPictureGap>[
        for (final gap in section.gaps)
          PdfPictureGap(
            pageNumber: gap.pageNumber,
            reason: gap.reason,
            bookTitle: story.content.title,
          ),
      ]);
    }
    onProgress?.call(stories.length, stories.length);
    await Future<void>.delayed(Duration.zero);
    _throwIfCancelled(token);
    final bytes = await document.save(enableEventLoopBalancing: true);
    _throwIfCancelled(token);
    return FamilyVolume(
      bytes: bytes,
      entries: List<FamilyVolumeEntry>.unmodifiable(entries),
      totalPages: document.document.pdfPageList.pages.length,
      gaps: List<PdfPictureGap>.unmodifiable(gaps),
    );
  }

  void _check(List<StoryBook> stories) {
    if (stories.isEmpty) {
      throw const FamilyVolumeException(FamilyVolumeFailure.empty);
    }
    if (stories.length > maxVolumeBooks) {
      throw const FamilyVolumeException(FamilyVolumeFailure.tooManyBooks);
    }
    if (stories.any((s) => s.reviewStatus != StoryReviewStatus.approved)) {
      throw const FamilyVolumeException(FamilyVolumeFailure.notApproved);
    }
    final pages = stories.fold<int>(0, (n, s) => n + s.content.pages.length);
    if (pages > maxVolumeStoryPages) {
      throw const FamilyVolumeException(FamilyVolumeFailure.tooManyStoryPages);
    }
  }

  void _throwIfCancelled(LineArtToken? token) {
    if (token != null && token.isCancelled) {
      throw const FamilyVolumeCancelled();
    }
  }

  pw.TextStyle _display(
    StoryPdfFontCache fonts,
    AppLanguage language,
    StoryPdfPalette palette,
    double size, {
    PdfColor? color,
  }) => pw.TextStyle(
    font: fonts.displayFor(language),
    fontFallback: fonts.fallbacksFor(language),
    fontSize: size,
    color: color ?? palette.ink,
    lineSpacing: 3,
  );

  pw.Widget _rule(StoryPdfPalette palette) => pw.Container(
    width: 70,
    height: 3,
    decoration: pw.BoxDecoration(
      color: palette.accent,
      borderRadius: pw.BorderRadius.circular(2),
    ),
  );

  pw.Widget _cover(
    StoryPdfFontCache fonts,
    AppLanguage language,
    StoryPdfPalette palette,
    AppLocalizations text,
    String title,
    int count,
    List<pw.MemoryImage> pictures,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: <pw.Widget>[
        pw.Directionality(
          textDirection: pw.TextDirection.ltr,
          child: PdfBookText(
            'Iam Hero',
            style: pw.TextStyle(
              font: fonts.wordmarkFor(language),
              fontSize: 30,
              color: palette.accent,
            ),
          ),
        ),
        pw.SizedBox(height: 40),
        _coverArt(palette, pictures),
        pw.SizedBox(height: 36),
        PdfBookText(
          title,
          textAlign: pw.TextAlign.center,
          style: _display(fonts, language, palette, 34),
        ),
        pw.SizedBox(height: 18),
        _rule(palette),
        pw.SizedBox(height: 18),
        PdfBookText(
          text.pdfVolumeCount(count),
          style: pw.TextStyle(fontSize: 15, color: palette.accent),
        ),
      ],
    );
  }

  /// The first pictures of up to four stories, or the app's sparkles while
  /// no story has one.
  pw.Widget _coverArt(StoryPdfPalette palette, List<pw.MemoryImage> pictures) {
    if (pictures.isEmpty) {
      return pw.Container(
        width: double.infinity,
        height: 300,
        decoration: pw.BoxDecoration(
          color: palette.panel,
          borderRadius: pw.BorderRadius.circular(20),
          border: pw.Border.all(color: palette.soft, width: 1.5),
        ),
        child: pw.Center(
          child: pw.CustomPaint(
            size: const PdfPoint(120, 120),
            painter: (canvas, size) => paintKingdomSymbol(
              canvas,
              size,
              KingdomSymbol.sparkles,
              color: palette.accent,
              background: palette.panel,
            ),
          ),
        ),
      );
    }
    pw.Widget picture(pw.MemoryImage image) => pw.Expanded(
      child: pw.ClipRRect(
        horizontalRadius: 16,
        verticalRadius: 16,
        child: pw.SizedBox.expand(
          child: pw.Image(
            image,
            fit: pw.BoxFit.cover,
            // A drawn cover has the face near its top, so the crop keeps that.
            alignment: (image.height ?? 0) > (image.width ?? 0)
                ? const pw.Alignment(0, 0.5)
                : pw.Alignment.center,
          ),
        ),
      ),
    );
    pw.Widget row(List<pw.MemoryImage> images) => pw.Expanded(
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: <pw.Widget>[
          for (final (index, image) in images.indexed) ...<pw.Widget>[
            if (index > 0) pw.SizedBox(width: 12),
            picture(image),
          ],
        ],
      ),
    );
    // One or two pictures share a row; three and four fill two rows.
    final split = pictures.length > 2 ? pictures.length - 2 : pictures.length;
    return pw.SizedBox(
      width: double.infinity,
      height: 400,
      child: pw.Column(
        children: <pw.Widget>[
          row(pictures.sublist(0, split)),
          if (pictures.length > split) ...<pw.Widget>[
            pw.SizedBox(height: 12),
            row(pictures.sublist(split)),
          ],
        ],
      ),
    );
  }

  pw.Widget _contents(
    StoryPdfFontCache fonts,
    AppLanguage language,
    StoryPdfPalette palette,
    AppLocalizations text,
    StoryPdfLayout layout,
    List<FamilyVolumeEntry> entries,
  ) {
    return pw.FittedBox(
      fit: pw.BoxFit.scaleDown,
      alignment: pw.Alignment.topCenter,
      child: pw.SizedBox(
        width: 495,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: <pw.Widget>[
            pw.Center(
              child: PdfBookText(
                text.pdfVolumeContents,
                style: _display(fonts, language, palette, 28),
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Center(child: _rule(palette)),
            pw.SizedBox(height: 28),
            for (final entry in entries)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 12),
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: palette.soft, width: 1),
                  ),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: <pw.Widget>[
                    pw.Expanded(
                      // Each title reads in its own story's direction.
                      child: pw.Directionality(
                        textDirection: StoryPdfLayout(
                          entry.language,
                        ).textDirection,
                        child: PdfBookText(
                          entry.title,
                          style: _display(fonts, entry.language, palette, 16),
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 16),
                    PdfBookText(
                      '${entry.startPage}',
                      style: pw.TextStyle(fontSize: 16, color: palette.accent),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  pw.Widget _dedicationCard(
    StoryPdfFontCache fonts,
    AppLanguage language,
    StoryPdfPalette palette,
    String dedication,
  ) {
    final size = dedication.runes.length <= 80
        ? 17.0
        : dedication.runes.length <= 160
        ? 14.5
        : 12.5;
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 34, vertical: 48),
      decoration: pw.BoxDecoration(
        color: palette.panel,
        borderRadius: pw.BorderRadius.circular(26),
        border: pw.Border.all(color: palette.soft, width: 1),
      ),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: <pw.Widget>[
          _rule(palette),
          pw.SizedBox(height: 24),
          PdfBookText(
            dedication,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: size,
              lineSpacing: 6,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
