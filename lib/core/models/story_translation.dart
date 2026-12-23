import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_revision.dart';

/// Most translations one book keeps: every language except its own.
const maximumStoryTranslations = 3;

/// Most pages a stored translation may hold.
const maximumTranslationPages = 24;

/// A parent's second-language version of one approved book.
///
/// It holds a title and one text per page, in page order, in [language]. An
/// empty text is a page that is still missing. [reviewed] says the parent read
/// every page and accepted it; [reviewedSource] is the fingerprint of the
/// original words that were on the book at that moment, so a book whose own
/// title or pages changed afterwards no longer counts as reviewed, whichever
/// path changed them. A translation can be printed only when [isReadyFor] the
/// book it sits on.
class StoryTranslation {
  /// Creates a translation; [pages] holds one entry per story page.
  const StoryTranslation({
    required this.language,
    required this.title,
    required this.pages,
    this.reviewed = false,
    this.reviewedSource = '',
  });

  /// An empty translation with [pageCount] missing pages.
  factory StoryTranslation.blank(AppLanguage language, int pageCount) {
    return StoryTranslation(
      language: language,
      title: '',
      pages: List<String>.filled(pageCount, '', growable: false),
    );
  }

  /// Language every text here is written in.
  final AppLanguage language;

  /// The book's title in [language]; empty while missing.
  final String title;

  /// One text per story page, in order; empty while missing.
  final List<String> pages;

  /// Whether the parent marked the whole translation as read and accepted.
  final bool reviewed;

  /// Fingerprint of the original words the parent reviewed against.
  final String reviewedSource;

  /// A short, platform-independent fingerprint of a book's own words.
  ///
  /// Not a security measure: only a way to notice that the original changed.
  /// Plain integer arithmetic kept below 2^53 so it is identical on the web
  /// and on every other platform.
  static String fingerprint(String title, Iterable<String> pageTexts) {
    var first = 7;
    var second = 11;
    var length = 0;
    void add(String text) {
      for (final unit in text.trim().codeUnits) {
        first = (first * 131 + unit) & 0x7FFFFFFF;
        second = (second * 137 + unit + 1) & 0x7FFFFFFF;
        length++;
      }
      // A separator no text holds, so moving words between pages shows.
      first = (first * 131 + 0x2028) & 0x7FFFFFFF;
      second = (second * 137 + 0x2029) & 0x7FFFFFFF;
    }

    add(title);
    pageTexts.forEach(add);
    return '${first.toRadixString(16)}-${second.toRadixString(16)}-$length';
  }

  /// Zero-based indexes of the pages that are empty, or beyond what is held.
  List<int> missingPages(int pageCount) => <int>[
    for (var index = 0; index < pageCount; index++)
      if (index >= pages.length || pages[index].trim().isEmpty) index,
  ];

  /// Whether the title is still missing.
  bool get titleMissing => title.trim().isEmpty;

  /// Whether the parent's review still holds for the words now on the book.
  bool isReviewedFor(String originalTitle, List<String> originalPages) =>
      reviewed && reviewedSource == fingerprint(originalTitle, originalPages);

  /// Whether this can be printed beside the book: reviewed against its
  /// present words, with a title and every page filled.
  bool isReadyFor(String originalTitle, List<String> originalPages) =>
      isReviewedFor(originalTitle, originalPages) &&
      !titleMissing &&
      pages.length == originalPages.length &&
      missingPages(originalPages.length).isEmpty;

  /// This translation with new words; it is not reviewed any more unless
  /// nothing changed.
  StoryTranslation withTexts({String? title, List<String>? pages}) {
    final newTitle = (title ?? this.title).trim();
    final newPages = <String>[
      for (final page in pages ?? this.pages) page.trim(),
    ];
    final same =
        newTitle == this.title.trim() &&
        newPages.length == this.pages.length &&
        [
          for (var i = 0; i < newPages.length; i++)
            newPages[i] == this.pages[i].trim(),
        ].every((equal) => equal);
    if (same) return this;
    return StoryTranslation(
      language: language,
      title: newTitle,
      pages: List<String>.unmodifiable(newPages),
      reviewedSource: reviewedSource,
    );
  }

  /// This translation marked as read and accepted against the original words.
  StoryTranslation reviewedAgainst(
    String originalTitle,
    List<String> originalPages,
  ) {
    return StoryTranslation(
      language: language,
      title: title,
      pages: pages,
      reviewed: true,
      reviewedSource: fingerprint(originalTitle, originalPages),
    );
  }

  /// Converts the translation to JSON for local storage and story files.
  Map<String, Object> toJson() => <String, Object>{
    'language': language.code,
    'title': title,
    'pages': pages,
    if (reviewed) 'reviewed': true,
    if (reviewed) 'source': reviewedSource,
  };

  /// Reads a stored translation; null for anything unusable, never throws.
  static StoryTranslation? tryParse(Object? json) {
    if (json is! Map) return null;
    final code = json['language'];
    final title = json['title'];
    final pages = json['pages'];
    final language = AppLanguage.values
        .where((candidate) => candidate.code == code)
        .firstOrNull;
    if (language == null ||
        title is! String ||
        title.length > maximumStoryTitleLength ||
        pages is! List ||
        pages.isEmpty ||
        pages.length > maximumTranslationPages ||
        pages.any(
          (page) => page is! String || page.length > maximumStoryPageTextLength,
        )) {
      return null;
    }
    final source = json['source'];
    final reviewed =
        json['reviewed'] == true && source is String && source.length <= 40;
    return StoryTranslation(
      language: language,
      title: title,
      pages: List<String>.unmodifiable(pages.cast<String>()),
      reviewed: reviewed,
      reviewedSource: reviewed ? source : '',
    );
  }

  /// Reads a stored list: at most one translation per language, at most
  /// [maximumStoryTranslations], skipping anything unusable.
  static List<StoryTranslation> tryParseAll(Object? json) {
    if (json is! List) return const <StoryTranslation>[];
    final seen = <AppLanguage>{};
    final all = <StoryTranslation>[];
    for (final item in json) {
      final parsed = tryParse(item);
      if (parsed == null || !seen.add(parsed.language)) continue;
      all.add(parsed);
      if (all.length == maximumStoryTranslations) break;
    }
    return List<StoryTranslation>.unmodifiable(all);
  }
}
