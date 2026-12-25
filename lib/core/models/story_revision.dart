import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Most earlier versions a draft keeps; the oldest fall away first.
const maximumStoryRevisions = 10;

/// Longest title a parent may save on a draft.
const maximumStoryTitleLength = 200;

/// Longest prose a parent may save on one draft page.
const maximumStoryPageTextLength = 3000;

/// One earlier version of a draft: its title, pages and lesson as they were.
///
/// A revision is a whole snapshot rather than a diff, so restoring it never
/// depends on a chain of earlier changes. Pictures are not copied: they are
/// keyed by each page's scene description, which an edit never touches.
class StoryRevision {
  /// Creates a snapshot taken at [savedAt].
  const StoryRevision({
    required this.savedAt,
    required this.title,
    required this.pages,
    this.lesson,
  });

  /// UTC moment this version stopped being the current one.
  final DateTime savedAt;

  /// Title of the story in this version.
  final String title;

  /// Every page of the story in this version, with its picture flag.
  final List<StoryPage> pages;

  /// The lesson shown after the last page in this version, if it had one.
  final StoryLesson? lesson;

  /// Converts the snapshot into a JSON-compatible local storage object.
  Map<String, Object> toJson() {
    return <String, Object>{
      'savedAt': savedAt.toIso8601String(),
      'title': title,
      'pages': pages.map((page) => page.toJson()).toList(),
      if (lesson != null) 'lesson': lesson!.toJson(),
    };
  }

  /// Validates and restores a snapshot from local storage.
  factory StoryRevision.fromJson(Map<String, Object?> json) {
    final savedAt = json['savedAt'];
    final title = json['title'];
    final pages = json['pages'];
    if (savedAt is! String || title is! String || pages is! List) {
      throw const FormatException('Malformed story revision.');
    }
    final decoded = <StoryPage>[];
    for (final page in pages) {
      if (page is! Map<String, Object?>) {
        throw const FormatException('Malformed story revision page.');
      }
      decoded.add(StoryPage.fromJson(page));
    }
    if (decoded.isEmpty) {
      throw const FormatException('A story revision needs a page.');
    }
    return StoryRevision(
      savedAt: DateTime.parse(savedAt).toUtc(),
      title: title,
      pages: List<StoryPage>.unmodifiable(decoded),
      lesson: StoryLesson.tryParse(json['lesson']),
    );
  }
}
