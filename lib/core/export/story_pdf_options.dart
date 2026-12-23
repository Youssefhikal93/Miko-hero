import 'package:miko_hero/core/models/app_language.dart';

/// Longest personal message the dedication page prints, in characters.
///
/// The options sheet enforces the same limit while the parent types, so a
/// message that is cut here is one nobody was allowed to write.
const int maxDedicationLength = 240;

/// What one PDF export prints beyond the story itself.
///
/// Chosen by the parent for a single export and never stored: the story, the
/// profile and everything else on the device stay exactly as they were. The
/// defaults reproduce the book the app has always printed (date on, no hero
/// photo, no extra pages), so a parent can go straight on to the preview.
///
/// Later editions (page layouts, bilingual books, family volumes) add their own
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
    this.secondLanguage,
  });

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
    secondLanguage,
  );
}
