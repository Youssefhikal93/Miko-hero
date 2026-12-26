import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/birthday_book.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_plot.dart';
import 'package:miko_hero/core/models/story_revision.dart';
import 'package:miko_hero/core/models/story_series.dart';
import 'package:miko_hero/core/models/story_translation.dart';

/// Supported story sizes and their exact number of illustrated pages.
enum StoryLength {
  /// A six-page story.
  short(6),

  /// An eight-page story.
  medium(8),

  /// A ten-page story.
  long(10);

  /// Associates a selection with the number of pages it produces.
  const StoryLength(this.pageCount);

  /// Number of reader pages generated for this option.
  final int pageCount;
}

/// How much prose every page carries, chosen by the parent.
///
/// The sentence ranges are what the writers are asked for; the cloud worker
/// and the PC bridge hold the same three names with the same ranges.
enum StoryTextAmount {
  /// One or two sentences, for the youngest listeners.
  little(1, 2),

  /// Three to five sentences; also what a request saved without a choice means.
  some(3, 5),

  /// Six to nine sentences, for a longer read.
  lots(6, 9);

  /// Associates a selection with the sentences it asks for.
  const StoryTextAmount(this.minimumSentences, this.maximumSentences);

  /// Fewest sentences asked for on one page.
  final int minimumSentences;

  /// Most sentences asked for on one page.
  final int maximumSentences;
}

/// The feeling a parent can ask a story to carry; absent leaves it to the writer.
enum StoryMood {
  /// Slow, soft and reassuring.
  calm,

  /// Warm, bright and playful.
  cheerful,

  /// Curious and brave, with a gentle thrill.
  adventurous,
}

/// Illustration directions available on Cloudflare.
enum IllustrationStyle {
  /// Gentle, rounded children's picture-book art.
  pictureBook,

  /// Traditional watercolor texture and color blending.
  watercolor,

  /// Bright, dimensional animated-film-inspired art.
  colorful3d,

  /// Vintage storybook watercolor with pencil underdrawing and paper left bare.
  classicWatercolor,

  /// Layered colored-paper collage with crisp edges and soft shadows.
  paperCutout,

  /// Hand-drawn colored pencil with visible hatching on cream paper.
  coloredPencil,

  /// Soft needle-felted wool and plush toys under warm lamplight.
  cozy3d,

  /// Flat mid-century Nordic shapes in a muted palette with print grain.
  scandinavian,

  /// Jewel-toned storybook art with arabesque pattern and fine line detail.
  arabicStorybook;

  /// The original three choices supported by the PC bridge and its atlas.
  static const List<IllustrationStyle> bridgeStyles = <IllustrationStyle>[
    pictureBook,
    watercolor,
    colorful3d,
  ];

  /// The style [name] spells, or null when this build does not know it.
  ///
  /// Names come from stored books, drafts, backups and story files, which an
  /// older or a newer build may have written.
  static IllustrationStyle? tryName(Object? name) =>
      name is String ? values.asNameMap()[name] : null;

  /// The style [name] spells, or [pictureBook] when it is unknown or absent.
  static IllustrationStyle fromName(Object? name) =>
      tryName(name) ?? pictureBook;

  /// Each sample shows the same fictional child, cat and tree.
  String get previewAsset => 'assets/brand/previews/$name.webp';

  /// Older bridge versions recognise only the original three styles.
  IllustrationStyle get forBridge =>
      bridgeStyles.contains(this) ? this : pictureBook;
}

/// Parent review state controlling child-library visibility.
enum StoryReviewStatus {
  /// Generated content waiting for explicit parent approval.
  draft,

  /// Parent-approved content visible on normal shelves and recent stories.
  approved,
}

/// Maximum number of collection labels assigned to one story.
const maximumStoryCollections = 6;

/// Maximum characters accepted in one collection label.
const maximumStoryCollectionNameLength = 40;

/// Story presentation settings that travel together to a generator.
class StoryPresentation {
  /// Creates the language, length, text amount, and visual style selection.
  const StoryPresentation({
    required this.language,
    required this.length,
    required this.style,
    this.textAmount = StoryTextAmount.some,
    this.mood,
  });

  /// Language used for every page of story text.
  final AppLanguage language;

  /// Requested number of pages.
  final StoryLength length;

  /// How much prose each of those pages carries.
  final StoryTextAmount textAmount;

  /// Feeling the parent asked for, or null to let the writer decide.
  final StoryMood? mood;

  /// Illustration direction for the future image pipeline.
  final IllustrationStyle style;

  /// Converts the presentation selection to a JSON-compatible object.
  Map<String, Object> toJson() {
    return <String, Object>{
      'language': language.code,
      'length': length.name,
      'textAmount': textAmount.name,
      'style': style.name,
      if (mood != null) 'mood': mood!.name,
    };
  }

  /// Validates and restores presentation settings from local storage.
  factory StoryPresentation.fromJson(Map<String, Object?> json) {
    final language = json['language'];
    final length = json['length'];
    final style = json['style'];
    // Requests saved before the choice existed carry no amount.
    final textAmount = json['textAmount'] ?? StoryTextAmount.some.name;
    if (language is! String ||
        length is! String ||
        style is! String ||
        textAmount is! String) {
      throw const FormatException('Malformed story presentation.');
    }
    try {
      return StoryPresentation(
        language: AppLanguage.requireCode(language),
        length: StoryLength.values.byName(length),
        // A style from an older or newer build is shown as the default.
        style: IllustrationStyle.fromName(style),
        textAmount: StoryTextAmount.values.byName(textAmount),
        // Requests saved before the choice existed carry none.
        mood: StoryMood.values.asNameMap()[json['mood']],
      );
    } on ArgumentError {
      throw const FormatException('Unsupported story presentation value.');
    }
  }
}

/// Stable child identity and parent-selected character context for a story.
class StoryHero {
  /// Creates a hero after profile and gender selection have been validated.
  const StoryHero({
    required this.profileId,
    required this.name,
    required this.gender,
  });

  /// Stable child identity used to group stories even when names are edited.
  final String profileId;

  /// Child's name used as the story protagonist.
  final String name;

  /// Girl/Boy context used by prose and future illustration prompts.
  final ChildGender gender;

  /// Converts hero context to fields retained by the existing storage schema.
  Map<String, Object> toJson() {
    return <String, Object>{
      'profileId': profileId,
      'heroName': name,
      'gender': gender.name,
    };
  }

  /// Restores hero fields with explicit fallbacks for older stored stories.
  factory StoryHero.fromJson(
    Map<String, Object?> json, {
    String? fallbackProfileId,
    ChildGender? fallbackGender,
  }) {
    final storedProfileId = json['profileId'];
    if (storedProfileId != null && storedProfileId is! String) {
      throw const FormatException('Malformed story profile identity.');
    }
    final profileId = storedProfileId as String? ?? fallbackProfileId;
    final heroName = json['heroName'];
    if (profileId == null ||
        profileId.trim().isEmpty ||
        heroName is! String ||
        heroName.trim().isEmpty) {
      throw const FormatException('Malformed story hero.');
    }
    return StoryHero(
      profileId: profileId,
      name: heroName,
      gender: _storyGender(json['gender'], fallbackGender: fallbackGender),
    );
  }

  /// Returns the same hero attached to another local child profile.
  ///
  /// The hero's name and Girl/Boy context stay untouched, because they are
  /// already written into the story's prose.
  StoryHero withProfileId(String savedProfileId) {
    if (savedProfileId.trim().isEmpty) {
      throw ArgumentError.value(savedProfileId, 'savedProfileId');
    }
    return StoryHero(profileId: savedProfileId, name: name, gender: gender);
  }
}

/// Optional directions a parent can combine with any setting.
enum StoryFilter {
  /// Everyday Islamic values and traditions.
  islamic,

  /// Playful humor.
  funny,

  /// A fact to discover.
  learning,

  /// A calm ending.
  bedtime,
}

/// Parent idea plus the selected child's saved prompt and safety context.
class StoryPrompt {
  /// Creates immutable prompt context for one generated story.
  const StoryPrompt({
    required this.theme,
    required this.moral,
    required this.preferences,
    this.filters = const <StoryFilter>{},
    this.memory = StoryMemory.none,
    this.birthday,
  });

  /// Birthday choices for this request, or null for an ordinary book.
  final BirthdayBook? birthday;

  /// Family details the parent added to this one request; empty by default.
  final StoryMemory memory;

  /// The choices that travel with a saved or retried request.
  final Set<StoryFilter> filters;

  /// Parent-entered setting or adventure idea.
  final String theme;

  /// Parent-entered lesson woven into the plot.
  final String moral;

  /// Per-child preferences copied at story creation time.
  final ChildStoryPreferences preferences;

  /// Converts prompt context into current story JSON.
  Map<String, Object> toJson() {
    return <String, Object>{
      'theme': theme,
      'moral': moral,
      'preferences': preferences.toJson(),
      if (filters.isNotEmpty) 'filters': filters.map((f) => f.name).toList(),
      if (!memory.isEmpty) 'memory': memory.toJson(),
      if (birthday != null) 'birthday': birthday!.toJson(),
    };
  }

  /// Validates current prompt JSON and embedded child preferences.
  factory StoryPrompt.fromJson(Map<String, Object?> json) {
    final theme = json['theme'];
    final moral = json['moral'];
    final preferences = json['preferences'];
    final names = json['filters'] ?? const [];
    if (names is! List ||
        names.any((name) => !StoryFilter.values.any((f) => f.name == name))) {
      throw const FormatException('Unknown story filter.');
    }
    if (theme is! String ||
        theme.trim().isEmpty ||
        moral is! String ||
        moral.trim().isEmpty ||
        preferences is! Map<String, Object?>) {
      throw const FormatException('Malformed story prompt.');
    }
    return StoryPrompt(
      theme: theme.trim(),
      moral: moral.trim(),
      preferences: ChildStoryPreferences.fromJson(preferences),
      filters: Set.unmodifiable(
        StoryFilter.values.where((f) => names.contains(f.name)),
      ),
      // Requests saved before memories existed carry none.
      memory: StoryMemory.fromJson(json['memory']),
      // Requests saved before birthday books carry none.
      birthday: BirthdayBook.fromJson(json['birthday']),
    );
  }

  /// Migrates the original flat theme and moral fields with safe defaults.
  factory StoryPrompt.fromLegacyJson(Map<String, Object?> json) {
    final theme = json['theme'];
    final moral = json['moral'];
    if (theme is! String ||
        theme.trim().isEmpty ||
        moral is! String ||
        moral.trim().isEmpty) {
      throw const FormatException('Malformed story request.');
    }
    return StoryPrompt(
      theme: theme.trim(),
      moral: moral.trim(),
      preferences: const ChildStoryPreferences(),
    );
  }
}

/// Parent-authored inputs supplied to a story generator.
class StoryRequest {
  /// Creates an immutable request after user input validation.
  const StoryRequest({
    required this.hero,
    required this.prompt,
    required this.presentation,
    this.series,
  });

  /// Most characters in the story idea and in the lesson, as the Worker takes.
  static const int maximumIdeaLength = 600;

  /// Where this book stands in a numbered series; null for a book that is not
  /// a sequel, and for every book written before series existed.
  final StorySeries? series;

  /// Selected child identity, name, and Girl/Boy story context.
  final StoryHero hero;

  /// Stable child identity used by library grouping.
  String get profileId => hero.profileId;

  /// Child's name used as the story protagonist.
  String get heroName => hero.name;

  /// Parent-confirmed gender context used by generation.
  ChildGender get gender => hero.gender;

  /// Parent idea and the child's saved prompt boundaries.
  final StoryPrompt prompt;

  /// Parent-entered setting or adventure idea.
  String get theme => prompt.theme;

  /// Parent-entered lesson woven into the plot.
  String get moral => prompt.moral;

  /// Language, length, and illustration choices.
  final StoryPresentation presentation;

  /// Converts the request into a JSON-compatible local storage object.
  Map<String, Object> toJson() {
    return <String, Object>{
      ...hero.toJson(),
      'prompt': prompt.toJson(),
      'presentation': presentation.toJson(),
      if (series != null) 'series': series!.toJson(),
    };
  }

  /// Restores local JSON with optional identity and gender migration context.
  factory StoryRequest.fromJson(
    Map<String, Object?> json, {
    String? fallbackProfileId,
    ChildGender? fallbackGender,
  }) {
    final encodedPrompt = json['prompt'];
    final presentation = json['presentation'];
    if (presentation is! Map<String, Object?>) {
      throw const FormatException('Malformed story presentation.');
    }
    return StoryRequest(
      hero: StoryHero.fromJson(
        json,
        fallbackProfileId: fallbackProfileId,
        fallbackGender: fallbackGender,
      ),
      prompt: encodedPrompt == null
          ? StoryPrompt.fromLegacyJson(json)
          : StoryPrompt.fromJson(_storyPromptJson(encodedPrompt)),
      presentation: StoryPresentation.fromJson(presentation),
      series: StorySeries.tryParse(json['series']),
    );
  }

  /// Returns the same request pointing at another local child profile.
  StoryRequest withProfileId(String savedProfileId) {
    return StoryRequest(
      hero: hero.withProfileId(savedProfileId),
      prompt: prompt,
      presentation: presentation,
      series: series,
    );
  }
}

/// Requires a current story prompt field to be a JSON object.
Map<String, Object?> _storyPromptJson(Object? encodedPrompt) {
  if (encodedPrompt is! Map<String, Object?>) {
    throw const FormatException('Malformed story prompt.');
  }
  return encodedPrompt;
}

/// One page of text and its future illustration direction.
class StoryPage {
  /// Creates a reader page with a stable one-based number.
  const StoryPage({
    required this.number,
    required this.text,
    required this.sceneDescription,
    this.pictureMayNotFit = false,
  });

  /// Whether a parent changed this page's words after its picture was made.
  ///
  /// The picture itself is untouched; this only tells the parent it may no
  /// longer match, so a new one can be asked for.
  final bool pictureMayNotFit;

  /// One-based page number displayed to the reader.
  final int number;

  /// Page prose in the selected story language.
  final String text;

  /// Non-user-facing input reserved for the future ComfyUI workflow.
  final String sceneDescription;

  /// Converts this page into a JSON-compatible local storage object.
  Map<String, Object> toJson() {
    return <String, Object>{
      'number': number,
      'text': text,
      'sceneDescription': sceneDescription,
      if (pictureMayNotFit) 'pictureMayNotFit': true,
    };
  }

  /// Returns this page with new prose, flagged when the words really changed.
  StoryPage withText(String newText) {
    return StoryPage(
      number: number,
      text: newText,
      sceneDescription: sceneDescription,
      pictureMayNotFit: pictureMayNotFit || newText != text,
    );
  }

  /// Returns this page with its "picture may not fit" flag cleared.
  ///
  /// Used once a parent has chosen a picture for the page's current words.
  StoryPage withPictureConfirmed() {
    return StoryPage(
      number: number,
      text: text,
      sceneDescription: sceneDescription,
    );
  }

  /// Validates and restores a page from local storage.
  factory StoryPage.fromJson(Map<String, Object?> json) {
    final number = json['number'];
    final text = json['text'];
    final sceneDescription = json['sceneDescription'];
    final pictureMayNotFit = json['pictureMayNotFit'];
    if (number is! int ||
        text is! String ||
        sceneDescription is! String ||
        (pictureMayNotFit != null && pictureMayNotFit is! bool)) {
      throw const FormatException('Malformed story page.');
    }
    return StoryPage(
      number: number,
      text: text,
      sceneDescription: sceneDescription,
      pictureMayNotFit: pictureMayNotFit as bool? ?? false,
    );
  }
}

/// Generated story content independent of its storage identity.
class StoryContent {
  /// Creates the title, request context, and ordered reader pages.
  const StoryContent({
    required this.title,
    required this.request,
    required this.pages,
    this.lookBook,
    this.plot,
    this.lesson,
    this.translations = const <StoryTranslation>[],
    this.coverId,
  });

  /// Second-language versions a parent added; at most one per language, never
  /// the story's own. Empty for every book saved before translations existed.
  final List<StoryTranslation> translations;

  /// Illustration-store key of this book's dedicated cover picture.
  ///
  /// Null for books written before covers were drawn, for demo books, and for
  /// a book whose cover was never drawn; those show the first page's picture or
  /// the bundled art. The key is a store identity, never a page's.
  final String? coverId;

  /// The places, light, props and companions' looks fixed for every picture.
  ///
  /// Absent for stories written before it existed; those are drawn as before.
  final StoryLookBook? lookBook;

  /// Plot kinds the story was written with; null for older or non-cloud books.
  final StoryPlot? plot;

  /// What the reader shows the child after the last page; null for older books
  /// and for one whose parent cleared it.
  final StoryLesson? lesson;

  /// Localized title shown on the cover and in the library.
  final String title;

  /// Inputs that produced the story.
  final StoryRequest request;

  /// Ordered pages displayed by the reader.
  final List<StoryPage> pages;

  /// Converts content into a JSON-compatible local storage object.
  Map<String, Object> toJson() {
    return <String, Object>{
      'title': title,
      'request': request.toJson(),
      'pages': pages.map((page) => page.toJson()).toList(),
      if (lookBook != null) 'lookBook': lookBook!.toJson(),
      if (plot != null) 'plot': plot!.toJson(),
      if (lesson != null) 'lesson': lesson!.toJson(),
      if (translations.isNotEmpty)
        'translations': translations.map((entry) => entry.toJson()).toList(),
      'coverId': ?coverId,
    };
  }

  /// Restores content while forwarding legacy hero context to its request.
  factory StoryContent.fromJson(
    Map<String, Object?> json, {
    String? fallbackProfileId,
    ChildGender? fallbackGender,
  }) {
    final title = json['title'];
    final request = json['request'];
    final pages = json['pages'];
    if (title is! String ||
        request is! Map<String, Object?> ||
        pages is! List) {
      throw const FormatException('Malformed story content.');
    }
    final decodedPages = pages.map(_decodeStoryPage).toList(growable: false);
    if (decodedPages.isEmpty) {
      throw const FormatException('Story content requires at least one page.');
    }
    return StoryContent(
      title: title,
      request: StoryRequest.fromJson(
        request,
        fallbackProfileId: fallbackProfileId,
        fallbackGender: fallbackGender,
      ),
      pages: decodedPages,
      lookBook: StoryLookBook.tryParse(json['lookBook']),
      plot: StoryPlot.tryParse(json['plot']),
      lesson: StoryLesson.tryParse(json['lesson']),
      translations: StoryTranslation.tryParseAll(json['translations']),
      coverId: _usableCoverId(json['coverId']),
    );
  }

  /// A stored cover key, or null when it is absent or not a usable store key.
  static String? _usableCoverId(Object? value) =>
      value is String && RegExp(r'^[A-Za-z0-9-]{1,64}$').hasMatch(value)
      ? value
      : null;

  /// Returns the same content whose request points at another child profile.
  StoryContent withProfileId(String savedProfileId) =>
      copyWith(request: request.withProfileId(savedProfileId));

  /// The translation into [language], or null when there is none.
  StoryTranslation? translationFor(AppLanguage language) {
    for (final entry in translations) {
      if (entry.language == language) return entry;
    }
    return null;
  }

  /// Whether [entry] is reviewed against, and can print beside, these words.
  bool translationReady(StoryTranslation entry) =>
      entry.isReadyFor(title, [for (final page in pages) page.text]);

  /// Translations that can be printed beside the original right now.
  List<StoryTranslation> get printableTranslations => <StoryTranslation>[
    for (final entry in translations)
      if (translationReady(entry)) entry,
  ];

  /// The same content with [entry] added, or replacing the one in its language.
  ///
  /// Throws an [ArgumentError] for the story's own language or a wrong number
  /// of pages, so a translation never lands on a book it does not fit.
  StoryContent withTranslation(StoryTranslation entry) {
    if (entry.language == request.presentation.language ||
        entry.pages.length != pages.length) {
      throw ArgumentError.value(entry.language, 'entry');
    }
    return _withTranslations(<StoryTranslation>[
      for (final other in translations)
        if (other.language != entry.language) other,
      entry,
    ]);
  }

  /// The same content without its translation into [language].
  StoryContent withoutTranslation(AppLanguage language) => _withTranslations(
    translations.where((entry) => entry.language != language).toList(),
  );

  StoryContent _withTranslations(List<StoryTranslation> next) =>
      copyWith(translations: List<StoryTranslation>.unmodifiable(next));

  /// The same content with the given parts replaced.
  ///
  /// The one place a book's content is copied, so a part added later is never
  /// forgotten by an edit, an older version, a new picture or a new cover. An
  /// empty [lesson] removes the one the book has.
  StoryContent copyWith({
    String? title,
    StoryRequest? request,
    List<StoryPage>? pages,
    List<StoryTranslation>? translations,
    String? coverId,
    StoryLesson? lesson,
  }) => StoryContent(
    title: title ?? this.title,
    request: request ?? this.request,
    pages: pages ?? this.pages,
    lookBook: lookBook,
    plot: plot,
    translations: translations ?? this.translations,
    coverId: coverId ?? this.coverId,
    lesson: lesson == null ? this.lesson : (lesson.isEmpty ? null : lesson),
  );
}

/// A locally stored book with stable identity and creation time.
class StoryBook {
  /// Creates a complete book ready for the local library.
  const StoryBook({
    required this.id,
    required this.createdAt,
    required this.content,
    this.reviewStatus = StoryReviewStatus.approved,
    this.isFavorite = false,
    this.collections = const <String>[],
    this.revisions = const <StoryRevision>[],
  });

  /// Device-local identity used in routes and deletion commands.
  final String id;

  /// UTC timestamp used to sort the library newest first.
  final DateTime createdAt;

  /// Title, generation request, and reader pages.
  final StoryContent content;

  /// Where the book stands in a numbered series; null when it is not a sequel.
  StorySeries? get series => content.request.series;

  /// Whether this book still needs review or is visible to the child.
  final StoryReviewStatus reviewStatus;

  /// Child-facing favorite marker retained with the local book.
  final bool isFavorite;

  /// Parent-managed collection labels used to filter one child's shelf.
  final List<String> collections;

  /// Earlier versions of a draft, newest first; empty once it is approved.
  ///
  /// Only a parent ever sees these: a draft is not on any shelf, and approval
  /// drops them so no unapproved wording travels with a book the child reads.
  final List<StoryRevision> revisions;

  /// Converts a book into a JSON-compatible local storage object.
  Map<String, Object> toJson() {
    return <String, Object>{
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'content': content.toJson(),
      'reviewStatus': reviewStatus.name,
      'isFavorite': isFavorite,
      'collections': collections,
      if (revisions.isNotEmpty)
        'revisions': revisions.map((revision) => revision.toJson()).toList(),
    };
  }

  /// Restores a complete book with optional legacy-profile migration context.
  factory StoryBook.fromJson(
    Map<String, Object?> json, {
    String? fallbackProfileId,
    ChildGender? fallbackGender,
  }) {
    final id = json['id'];
    final createdAt = json['createdAt'];
    final content = json['content'];
    final reviewStatus = json['reviewStatus'];
    final isFavorite = json['isFavorite'];
    final collections = json['collections'];
    final revisions = json['revisions'];
    if (id is! String ||
        createdAt is! String ||
        content is! Map<String, Object?> ||
        (reviewStatus != null && reviewStatus is! String) ||
        (isFavorite != null && isFavorite is! bool) ||
        (collections != null && collections is! List) ||
        (revisions != null && revisions is! List)) {
      throw const FormatException('Malformed story book.');
    }
    return StoryBook(
      id: id,
      createdAt: DateTime.parse(createdAt).toUtc(),
      content: StoryContent.fromJson(
        content,
        fallbackProfileId: fallbackProfileId,
        fallbackGender: fallbackGender,
      ),
      reviewStatus: _reviewStatus(reviewStatus),
      isFavorite: isFavorite as bool? ?? false,
      collections: _storyCollections(collections),
      revisions: _storyRevisions(revisions),
    );
  }

  /// Returns the same book after a parent review-state decision.
  ///
  /// Approving drops the draft's earlier versions: what the child reads is the
  /// one version the parent chose, and nothing else rides along with it.
  StoryBook withReviewStatus(StoryReviewStatus status) {
    return _copy(
      reviewStatus: status,
      revisions: status == StoryReviewStatus.approved
          ? const <StoryRevision>[]
          : null,
    );
  }

  /// Returns this draft with a parent's new title and prose, keeping the old
  /// version as the newest earlier one.
  ///
  /// [pageTexts] holds exactly one entry per page, in page order. A page whose
  /// words really changed is flagged so its picture can be reconsidered. A
  /// null [lesson] is left as it is and an empty one is removed. The same
  /// book comes back, with no new revision, when nothing changed. Throws
  /// a [FormatException] for an empty or over-long title or page, or a wrong
  /// number of pages, before anything is saved.
  StoryBook withEditedText({
    required String title,
    required List<String> pageTexts,
    required DateTime now,
    StoryLesson? lesson,
  }) {
    final pages = content.pages;
    final newTitle = title.trim();
    if (pageTexts.length != pages.length ||
        newTitle.isEmpty ||
        newTitle.length > maximumStoryTitleLength) {
      throw const FormatException('Malformed story edit.');
    }
    final newPages = <StoryPage>[];
    for (var index = 0; index < pages.length; index++) {
      final text = pageTexts[index].trim();
      if (text.isEmpty || text.length > maximumStoryPageTextLength) {
        throw const FormatException('Malformed story edit.');
      }
      // Only spaces around the words differ: that is not an edit.
      newPages.add(
        text == pages[index].text.trim()
            ? pages[index]
            : pages[index].withText(text),
      );
    }
    final changed =
        newTitle != content.title ||
        (lesson != null && lesson != (content.lesson ?? const StoryLesson())) ||
        pages.indexed.any((entry) => entry.$2.text != newPages[entry.$1].text);
    if (!changed) return this;
    return _withContentAndHistory(newTitle, newPages, lesson, now);
  }

  /// Returns this draft showing earlier version [index], keeping the version
  /// it replaces as the newest earlier one so a restore can be undone too.
  StoryBook withRestoredRevision(int index, {required DateTime now}) {
    if (index < 0 || index >= revisions.length) {
      throw RangeError.index(index, revisions, 'index');
    }
    final revision = revisions[index];
    return _withContentAndHistory(
      revision.title,
      revision.pages,
      revision.lesson ?? const StoryLesson(),
      now,
    );
  }

  /// Returns the book as one earlier version reads, for a preview only.
  ///
  /// Nothing about the stored book changes and its review status is kept, so a
  /// draft stays a draft whichever version is on screen.
  StoryBook viewingRevision(int index) {
    final revision = revisions[index];
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: content.copyWith(
        title: revision.title,
        pages: revision.pages,
        lesson: revision.lesson ?? const StoryLesson(),
      ),
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
    );
  }

  /// Swaps in new content, pushing the current version onto the history.
  StoryBook _withContentAndHistory(
    String newTitle,
    List<StoryPage> newPages,
    StoryLesson? newLesson,
    DateTime now,
  ) {
    final snapshot = StoryRevision(
      savedAt: now.toUtc(),
      title: content.title,
      pages: List<StoryPage>.unmodifiable(content.pages),
      lesson: content.lesson,
    );
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: content.copyWith(
        title: newTitle,
        pages: List<StoryPage>.unmodifiable(newPages),
        lesson: newLesson,
      ),
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
      revisions: List<StoryRevision>.unmodifiable(
        <StoryRevision>[snapshot, ...revisions].take(maximumStoryRevisions),
      ),
    );
  }

  /// Returns the same book after a parent chose a picture for page [index].
  ///
  /// Clears that page's "picture may not fit" flag. Text, scene, picture key
  /// and earlier versions are untouched, so restoring a version never points a
  /// page at a different picture.
  StoryBook withPictureConfirmed(int index) {
    final pages = content.pages;
    if (index < 0 || index >= pages.length) {
      throw RangeError.index(index, pages, 'index');
    }
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: content.copyWith(
        pages: <StoryPage>[
          for (final (i, page) in pages.indexed)
            i == index ? page.withPictureConfirmed() : page,
        ],
      ),
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
      revisions: revisions,
    );
  }

  /// Returns the same book whose dedicated cover lives in the store under
  /// [coverId]. Everything else, versions included, is untouched.
  StoryBook withCover(String coverId) {
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: content.copyWith(coverId: coverId),
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
      revisions: revisions,
    );
  }

  /// Returns the same book after a child-facing favorite change.
  StoryBook withFavorite(bool favorite) {
    return _copy(isFavorite: favorite);
  }

  /// Returns the same book with validated parent-managed collection labels.
  StoryBook withCollections(List<String> savedCollections) {
    return _copy(collections: _storyCollections(savedCollections));
  }

  /// Returns generated content with the queue-derived idempotent identity.
  StoryBook withId(String savedId) {
    if (savedId.trim().isEmpty) throw ArgumentError.value(savedId, 'savedId');
    return StoryBook(
      id: savedId,
      createdAt: createdAt,
      content: content,
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
      revisions: revisions,
    );
  }

  /// Returns the same book owned by another child profile on this device.
  ///
  /// Used when an imported story file is attached to the profile the parent
  /// picked; review status, favorite marker, and collections are preserved.
  StoryBook withProfileId(String savedProfileId) {
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: content.withProfileId(savedProfileId),
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
      revisions: revisions,
    );
  }

  /// Returns the same book with [entry] as its translation in that language.
  StoryBook withTranslation(StoryTranslation entry) =>
      _withContent(content.withTranslation(entry));

  /// Returns the same book without its translation into [language].
  StoryBook withoutTranslation(AppLanguage language) =>
      _withContent(content.withoutTranslation(language));

  StoryBook _withContent(StoryContent next) {
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: next,
      reviewStatus: reviewStatus,
      isFavorite: isFavorite,
      collections: collections,
      revisions: revisions,
    );
  }

  /// Copies metadata without rebuilding nested generated story content.
  StoryBook _copy({
    StoryReviewStatus? reviewStatus,
    bool? isFavorite,
    List<String>? collections,
    List<StoryRevision>? revisions,
  }) {
    return StoryBook(
      id: id,
      createdAt: createdAt,
      content: content,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      isFavorite: isFavorite ?? this.isFavorite,
      collections: collections ?? this.collections,
      revisions: revisions ?? this.revisions,
    );
  }
}

/// Migrates older books to approved and rejects unknown review states.
StoryReviewStatus _reviewStatus(Object? encodedStatus) {
  if (encodedStatus == null) return StoryReviewStatus.approved;
  try {
    return StoryReviewStatus.values.byName(encodedStatus as String);
  } on ArgumentError {
    throw const FormatException('Unsupported story review status.');
  }
}

/// Decodes a draft's earlier versions, keeping only the bounded newest ones.
List<StoryRevision> _storyRevisions(Object? encodedRevisions) {
  if (encodedRevisions == null) return const <StoryRevision>[];
  if (encodedRevisions is! List) {
    throw const FormatException('Malformed story revisions.');
  }
  final revisions = <StoryRevision>[];
  for (final value in encodedRevisions) {
    if (value is! Map<String, Object?>) {
      throw const FormatException('Malformed story revision.');
    }
    revisions.add(StoryRevision.fromJson(value));
  }
  return List<StoryRevision>.unmodifiable(
    revisions.take(maximumStoryRevisions),
  );
}

/// Normalizes collection labels while enforcing bounded unique metadata.
List<String> _storyCollections(Object? encodedCollections) {
  if (encodedCollections == null) return const <String>[];
  if (encodedCollections is! Iterable) {
    throw const FormatException('Malformed story collections.');
  }
  final collections = <String>[];
  for (final value in encodedCollections) {
    if (value is! String) {
      throw const FormatException('Malformed story collection name.');
    }
    final name = value.trim();
    if (name.isEmpty || name.length > maximumStoryCollectionNameLength) {
      throw const FormatException('Malformed story collection name.');
    }
    if (!collections.contains(name)) collections.add(name);
  }
  if (collections.length > maximumStoryCollections) {
    throw const FormatException('Too many story collections.');
  }
  return List<String>.unmodifiable(collections);
}

/// Decodes current gender names or preserves pre-gender stories as unspecified.
ChildGender _storyGender(Object? encodedGender, {ChildGender? fallbackGender}) {
  if (encodedGender == null) {
    return fallbackGender ?? ChildGender.unspecified;
  }
  if (encodedGender is! String) {
    throw const FormatException('Malformed story gender.');
  }
  try {
    return ChildGender.values.byName(encodedGender);
  } on ArgumentError {
    throw const FormatException('Unsupported story gender.');
  }
}

/// Decodes one page while preserving a precise format error at the boundary.
StoryPage _decodeStoryPage(Object? encodedPage) {
  if (encodedPage is! Map<String, Object?>) {
    throw const FormatException('Malformed story page.');
  }
  return StoryPage.fromJson(encodedPage);
}
