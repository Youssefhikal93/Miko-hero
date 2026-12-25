import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_plot.dart';

/// Placeholder the model writes where the hero's name belongs.
const _heroPlaceholder = 'HERO';

/// One written page of an unfinished cloud book.
class CloudDraftPage {
  /// Creates a page from the model's text and English scene direction.
  const CloudDraftPage({required this.text, required this.scene});

  /// Reads one stored page, refusing anything that is not two strings.
  factory CloudDraftPage.fromJson(Map<String, Object?> json) {
    final text = json['text'];
    final scene = json['scene'];
    if (text is! String || scene is! String) {
      throw const FormatException('Malformed unfinished book page.');
    }
    return CloudDraftPage(text: text, scene: scene);
  }

  /// Page text as written, with the hero's name still a placeholder.
  final String text;

  /// English direction the picture is drawn from.
  final String scene;

  /// Converts the page to local JSON.
  Map<String, Object> toJson() => <String, Object>{
    'text': text,
    'scene': scene,
  };
}

/// The written half of a cloud book, saved the moment the story arrives.
///
/// It holds only text and the story's look book. Each picture lives in the illustration store under
/// [pictureKey] (the cover under [coverKey]), so "which pages still need drawing" is answered by asking the
/// store, and a crash between a picture and any bookkeeping can never lose or
/// duplicate one. No photo, name or request is kept here.
class CloudBookDraft {
  /// Creates a draft whose picture keys all start with [id].
  const CloudBookDraft({
    required this.id,
    required this.createdAt,
    required this.title,
    required this.pages,
    this.lookBook,
    this.plot,
    this.lesson,
  });

  /// Reads one stored draft, refusing anything malformed.
  factory CloudBookDraft.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final createdAt = json['createdAt'];
    final title = json['title'];
    final pages = json['pages'];
    if (id is! String ||
        !id.startsWith('cloud-') ||
        createdAt is! String ||
        title is! String ||
        pages is! List<Object?> ||
        pages.isEmpty) {
      throw const FormatException('Malformed unfinished book.');
    }
    return CloudBookDraft(
      id: id,
      createdAt: DateTime.parse(createdAt).toUtc(),
      title: title,
      pages: List<CloudDraftPage>.unmodifiable(
        pages.map((page) {
          if (page is! Map<String, Object?>) {
            throw const FormatException('Malformed unfinished book page.');
          }
          return CloudDraftPage.fromJson(page);
        }),
      ),
      lookBook: StoryLookBook.tryParse(json['lookBook']),
      plot: StoryPlot.tryParse(json['plot']),
      lesson: StoryLesson.tryParse(json['lesson']),
    );
  }

  /// Identity every picture key of this book starts with; begins `cloud-`.
  final String id;

  /// UTC moment the story text arrived.
  final DateTime createdAt;

  /// Title as written, with the hero's name still a placeholder.
  final String title;

  /// Every written page, in reading order.
  final List<CloudDraftPage> pages;

  /// Places, light, props and companions' looks fixed for the whole story.
  ///
  /// Absent for drafts saved before it existed and when the writer gave none.
  final StoryLookBook? lookBook;

  /// Plot kinds the writer was given; null for a draft saved before plots.
  final StoryPlot? plot;

  /// What the hero found out, with the name still a placeholder; optional.
  final StoryLesson? lesson;

  /// Store key of the picture for the zero-based page [index].
  String pictureKey(int index) => '$id-$index';

  /// Store key of the book's dedicated cover; never a page's key.
  String get coverKey => '$id-cover';

  /// Store keys of every page's picture, then the cover's, finished or not.
  ///
  /// Counting, previews, removal of a dropped draft and backups all read this
  /// one list, so the cover is never forgotten and never left behind.
  List<String> get pictureKeys => List<String>.unmodifiable(<String>[
    for (var index = 0; index < pages.length; index++) pictureKey(index),
    coverKey,
  ]);

  /// Converts the draft to local JSON.
  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'title': title,
    'pages': pages.map((page) => page.toJson()).toList(growable: false),
    if (lookBook != null) 'lookBook': lookBook!.toJson(),
    if (plot != null) 'plot': plot!.toJson(),
    if (lesson != null) 'lesson': lesson!.toJson(),
  };

  /// Builds the book with the hero's [heroName] in place of the placeholder.
  ///
  /// Pages whose picture was never drawn still carry their picture key, so a
  /// picture added later lands on the right page without touching the text.
  StoryBook toBook(StoryRequest request, String heroName) {
    String personalized(String value) =>
        value.replaceAll(_heroPlaceholder, heroName);
    return StoryBook(
      id: id,
      createdAt: createdAt,
      reviewStatus: StoryReviewStatus.draft,
      content: StoryContent(
        title: personalized(title),
        request: request,
        lookBook: lookBook,
        plot: plot,
        // Read back, so a part the name made too long is left out, never kept
        // in a book whose next edit would then be refused.
        lesson: StoryLesson.tryParse(lesson?.map(personalized).toJson()),
        coverId: coverKey,
        pages: <StoryPage>[
          for (final (index, page) in pages.indexed)
            StoryPage(
              number: index + 1,
              text: personalized(page.text),
              sceneDescription: BridgeStoryProvenance(
                scene: page.scene.replaceAll(bridgeProvenanceSeparator, ' - '),
                storyId: id,
                illustrationId: pictureKey(index),
              ).toSceneDescription(),
            ),
        ],
      ),
    );
  }
}
