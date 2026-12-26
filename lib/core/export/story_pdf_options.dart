import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/birthday_book.dart';

/// Longest personal message the dedication page prints, in characters.
///
/// The options sheet enforces the same limit while the parent types, so a
/// message that is cut here is one nobody was allowed to write.
const int maxDedicationLength = 240;

/// How the pages of one exported book are arranged and coloured.
enum PdfLayoutStyle {
  /// Today's book: a picture over a prose panel, with sideways pages mixed in.
  classic,

  /// The picture fills the page and the words sit in a panel over its foot.
  fullArt,

  /// Every page is landscape: picture on one side, words on the other.
  landscapeSpread,

  /// A dark, calm page with larger type, for reading in a dim room.
  bedtime,

  /// A white page with thin lines and no filled panels, for a cheap printout.
  lowInk,
}

/// The size of the printed page.
enum PdfPaper {
  /// 210 x 297 mm.
  a4,

  /// 148 x 210 mm.
  a5,

  /// 210 x 210 mm.
  square,
}

/// How large the story words are printed.
enum PdfTextSize {
  /// A little smaller than usual.
  small,

  /// The size the book has always used.
  medium,

  /// Bigger letters for new readers.
  large,
}

/// What the file is tuned for.
enum PdfFileQuality {
  /// Pictures are kept exactly as they are stored.
  bestForPrinting,

  /// Pictures are re-saved smaller on this device, so the file is quick to send.
  smallerFile,
}

/// What one PDF export prints beyond the story itself.
///
/// Chosen by the parent for a single export and never stored: the story, the
/// profile and everything else on the device stay exactly as they were. The
/// defaults reproduce the book the app has always printed (date on, no hero
/// photo, no extra pages), so a parent can go straight on to the preview.
///
/// Later editions (bilingual books, family volumes) add their own
/// fields here rather than new parameters on the service.
class StoryPdfOptions {
  /// Creates the choices; every field has the safe default.
  const StoryPdfOptions({
    this.dedication = '',
    this.showDate = true,
    this.includeCoverPhoto = false,
    this.showHeroOnCover = true,
    this.reflectionQuestions = false,
    this.activityPage = false,
    this.certificate = false,
    this.layout = PdfLayoutStyle.classic,
    this.paper = PdfPaper.a4,
    this.textSize = PdfTextSize.medium,
    this.booklet = false,
    this.fileQuality = PdfFileQuality.bestForPrinting,
    this.secondLanguage,
  });

  /// The choices a book starts on: the defaults, except that a birthday book
  /// brings its dedication and leaves the date off.
  factory StoryPdfOptions.forBook(BirthdayBook? birthday) {
    if (birthday == null) return const StoryPdfOptions();
    return StoryPdfOptions(dedication: birthday.dedication, showDate: false);
  }

  /// Personal message for the dedication page; blank prints none.
  final String dedication;

  /// Whether the date of the book is printed on the dedication page.
  final bool showDate;

  /// Whether the hero's saved photo joins the cover. Off unless asked for.
  final bool includeCoverPhoto;

  /// Whether the cover carries the "for {hero}" line.
  final bool showHeroOnCover;

  /// Whether a page of questions to talk about follows the story.
  final bool reflectionQuestions;

  /// Whether a draw-and-write activity page follows the story.
  final bool activityPage;

  /// Whether a reading certificate follows the story.
  final bool certificate;

  /// How the pages are arranged; [PdfLayoutStyle.classic] is today's book.
  final PdfLayoutStyle layout;

  /// The printed page size.
  final PdfPaper paper;

  /// How large the story words print.
  final PdfTextSize textSize;

  /// Whether the pages are laid out two to a sheet, to print on both sides and
  /// fold into a booklet. Not offered with [PdfLayoutStyle.landscapeSpread],
  /// whose pages are too wide to sit two to a sheet.
  final bool booklet;

  /// Whether the file is tuned for printing or for a small size.
  final PdfFileQuality fileQuality;

  /// Whether the booklet choice is honoured: it needs upright pages.
  bool get printsBooklet =>
      booklet &&
      secondLanguage == null &&
      layout != PdfLayoutStyle.landscapeSpread;

  /// Whether this is the book the app has always printed, page for page. A
  /// two-language book is always that one: both texts need the whole A4 sheet.
  bool get isClassicDefault =>
      secondLanguage != null ||
      layout == PdfLayoutStyle.classic &&
          paper == PdfPaper.a4 &&
          textSize == PdfTextSize.medium &&
          !booklet;

  /// A second language printed beside the story on every page, from the
  /// book's reviewed translation; null prints the one-language book.
  final AppLanguage? secondLanguage;

  /// The message exactly as it will print: trimmed, blank lines collapsed and
  /// bounded to [maxDedicationLength] characters (whole characters, never half
  /// an emoji). Empty when there is nothing to print.
  String get printableDedication {
    final tidy = dedication
        .replaceAll(RegExp(r'[\u0000-\u0008\u000B-\u001F\u007F]'), '')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\s*\n\s*(\n\s*)+'), '\n')
        .trim();
    final runes = tidy.runes;
    if (runes.length <= maxDedicationLength) return tidy;
    return String.fromCharCodes(runes.take(maxDedicationLength)).trimRight();
  }

  /// Returns these choices with the named fields replaced.
  StoryPdfOptions copyWith({
    String? dedication,
    bool? showDate,
    bool? includeCoverPhoto,
    bool? showHeroOnCover,
    bool? reflectionQuestions,
    bool? activityPage,
    bool? certificate,
    PdfLayoutStyle? layout,
    PdfPaper? paper,
    PdfTextSize? textSize,
    bool? booklet,
    PdfFileQuality? fileQuality,
    AppLanguage? secondLanguage,
    bool clearSecondLanguage = false,
  }) {
    return StoryPdfOptions(
      dedication: dedication ?? this.dedication,
      showDate: showDate ?? this.showDate,
      includeCoverPhoto: includeCoverPhoto ?? this.includeCoverPhoto,
      showHeroOnCover: showHeroOnCover ?? this.showHeroOnCover,
      reflectionQuestions: reflectionQuestions ?? this.reflectionQuestions,
      activityPage: activityPage ?? this.activityPage,
      certificate: certificate ?? this.certificate,
      layout: layout ?? this.layout,
      paper: paper ?? this.paper,
      textSize: textSize ?? this.textSize,
      booklet: booklet ?? this.booklet,
      fileQuality: fileQuality ?? this.fileQuality,
      secondLanguage: clearSecondLanguage
          ? null
          : secondLanguage ?? this.secondLanguage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StoryPdfOptions &&
        other.dedication == dedication &&
        other.showDate == showDate &&
        other.includeCoverPhoto == includeCoverPhoto &&
        other.showHeroOnCover == showHeroOnCover &&
        other.reflectionQuestions == reflectionQuestions &&
        other.activityPage == activityPage &&
        other.certificate == certificate &&
        other.layout == layout &&
        other.paper == paper &&
        other.textSize == textSize &&
        other.booklet == booklet &&
        other.fileQuality == fileQuality &&
        other.secondLanguage == secondLanguage;
  }

  @override
  int get hashCode => Object.hash(
    dedication,
    showDate,
    includeCoverPhoto,
    showHeroOnCover,
    reflectionQuestions,
    activityPage,
    certificate,
    layout,
    paper,
    textSize,
    booklet,
    fileQuality,
    secondLanguage,
  );
}
