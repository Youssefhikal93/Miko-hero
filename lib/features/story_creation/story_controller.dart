import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/generation/story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/new_story_allowance.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_revision.dart';
import 'package:miko_hero/core/models/story_series_index.dart';
import 'package:miko_hero/core/models/story_translation.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_providers.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';

/// Supplies story generation and library commands to story feature widgets.
final storyControllerProvider = Provider<StoryController>(StoryController.new);

/// Owns validated story generation, persistence, and deletion transactions.
class StoryController {
  /// Retains access to generator, repository, and shared application state.
  StoryController(this._ref);

  final Ref _ref;

  /// Job currently being generated, so only that request cancels remote work.
  String? _runningJobId;

  /// The generator running right now, kept so cancellation reaches that
  /// exact instance even if the parent changes the connection settings while
  /// the PC is still writing.
  CancellableStoryGenerator? _runningGenerator;

  /// Generates and persists a new book for a saved, gender-matching profile.
  ///
  /// Throws [NewStoryLimitException] when that child is at the unread-books
  /// limit; retrying a queued request is resuming, not a new story.
  Future<StoryBook> createStory(
    StoryRequest request, {
    CloudConsent? consent,
  }) async {
    // Before consent is spent: a refused story must not use up a permission.
    _requireIdle();
    final allowance = newStoryAllowance(_currentState, request.profileId);
    if (!allowance.isAllowed) throw NewStoryLimitException(allowance);
    if (cloudBooks && consent?.consume(request.profileId) != true) {
      throw CloudFailure.cancelled;
    }
    _validateRequest(request);
    final queue = await _queueController();
    final job = await queue.enqueue(_numbered(request, queue));
    return _generateJob(job, queue, consent?.photoPeople ?? const {});
  }

  /// Gives a sequel the next free volume number at the moment it is queued.
  ///
  /// Counts the books on the device and the requests still being written, so
  /// two sequels of one volume get different numbers. Nothing is renumbered.
  StoryRequest _numbered(
    StoryRequest request,
    GenerationQueueController queue,
  ) {
    final series = request.series;
    if (series == null) return request;
    final volume = StorySeriesIndex(
      _currentState.stories,
    ).nextVolumeIn(series.id, queuedVolumes: queue.queuedVolumesOf(series.id));
    return StoryRequest(
      hero: request.hero,
      prompt: request.prompt,
      presentation: request.presentation,
      series: series.withVolume(
        volume > series.volume ? volume : series.volume,
      ),
    );
  }

  /// Retries one saved request without creating duplicate completed books.
  Future<StoryBook> retryGeneration(
    String jobId, {
    CloudConsent? consent,
  }) async {
    _requireIdle();
    final queue = await _queueController();
    final job = queue.jobById(jobId);
    if (cloudBooks && consent?.consume(job.request.profileId) != true) {
      throw CloudFailure.cancelled;
    }
    _validateRequest(job.request);
    return _generateJob(job, queue, consent?.photoPeople ?? const {});
  }

  /// Removes one queued or failed request after explicit parent cancellation.
  ///
  /// A request already running on the paired PC is stopped there first, so
  /// cancelling in the app never leaves the other machine writing a story
  /// nobody will ever see.
  Future<void> cancelGeneration(String jobId) async {
    final queue = await _queueController();
    queue.jobById(jobId);
    if (jobId == _runningJobId) await _cancelRemoteGeneration();
    final draft = queue.jobById(jobId).draft;
    // Pictures go first: if they cannot be removed the request stays listed,
    // so nothing is ever left in storage with no request pointing at it.
    if (draft != null) {
      await _ref
          .read(illustrationStoreProvider)
          .removeForStory(draft.pictureKeys);
    }
    await queue.remove(jobId);
  }

  /// Keeps an unfinished cloud book as a draft without its missing pictures.
  ///
  /// The written pages and every picture drawn so far are kept; a page with no
  /// picture shows the plain placeholder until one is added. The book is an
  /// unapproved draft, so it stays off the child's shelf until a parent
  /// approves it. A book that is still being drawn cannot be kept.
  Future<StoryBook> keepUnfinishedStory(String jobId) async {
    final queue = await _queueController();
    final job = queue.jobById(jobId);
    final draft = job.draft;
    if (draft == null || jobId == _runningJobId) {
      throw const UnknownEntityException('unfinished book');
    }
    final storyId = 'story-${job.id}';
    final existing = _currentState.storyById(storyId);
    if (existing != null) {
      await queue.remove(jobId);
      return existing;
    }
    _validateRequest(job.request);
    final profile = _currentState.profileById(job.request.profileId)!;
    final story = draft
        .toBook(job.request, profile.nameIn(job.request.presentation.language))
        .withId(storyId)
        .withReviewStatus(StoryReviewStatus.draft);
    await _library.mutateStories((stories) => <StoryBook>[story, ...stories]);
    await queue.remove(jobId);
    return story;
  }

  /// Permanently removes one story while preserving every other local book.
  ///
  /// Also drops the story from every child's reading-reward history, because a
  /// badge must never depend on a book that no longer exists on this device.
  Future<void> deleteStory(String storyId) async {
    final book = _currentState.storyById(storyId);
    await _library.mutateStories(
      (stories) =>
          stories.where((story) => story.id != storyId).toList(growable: false),
    );
    await _ref.read(profileControllerProvider).forgetFinishedStory(storyId);
    await _forgetNarration(storyId);
    if (book != null && BridgeStoryProvenance.isCloud(book)) {
      await _ref
          .read(illustrationStoreProvider)
          .removeForStory(BridgeStoryProvenance.illustrationIdsOf(book));
    }
  }

  /// Deletes the parent's recordings of a story that no longer exists.
  ///
  /// A recording store that cannot be reached must not keep a story alive, so
  /// a failure here is deliberately not reported.
  Future<void> _forgetNarration(String storyId) async {
    try {
      await _ref.read(narrationClipStoreProvider).removeForStory(storyId);
    } on Exception {
      // Recordings of a deleted story are never played; they are only bytes.
    }
  }

  /// Makes one reviewed draft visible on child-facing shelves.
  Future<void> approveStory(String storyId) {
    return _library.updateStory(
      storyId,
      (story) => story.withReviewStatus(StoryReviewStatus.approved),
    );
  }

  /// Saves a parent's corrected title, prose and lesson on one draft.
  ///
  /// A null [lesson] leaves the draft's own; an empty one removes it.
  /// The previous version is kept as the newest earlier one. A book that is no
  /// longer a draft is refused as an [UnknownEntityException], so an approved
  /// story a child reads is never rewritten from the review screen. Nothing is
  /// published when the write fails, so the screen keeps what is on the device.
  /// [now] defaults to the current moment and exists so tests control it.
  Future<void> saveDraftEdit(
    String storyId, {
    required String title,
    required List<String> pageTexts,
    StoryLesson? lesson,
    DateTime? now,
  }) {
    return _library.updateStory(
      storyId,
      (story) => _requireDraft(story).withEditedText(
        title: title,
        pageTexts: pageTexts,
        lesson: lesson,
        now: now ?? DateTime.now(),
      ),
    );
  }

  /// Makes earlier version [revisionIndex] (newest first) the draft's text.
  ///
  /// The version it replaces is kept, so a restore can itself be undone.
  Future<void> restoreDraftRevision(
    String storyId,
    int revisionIndex, {
    DateTime? now,
  }) {
    return _library.updateStory(
      storyId,
      (story) => _requireDraft(
        story,
      ).withRestoredRevision(revisionIndex, now: now ?? DateTime.now()),
    );
  }

  /// Refuses anything that is not a draft still waiting for its parent.
  StoryBook _requireDraft(StoryBook story) {
    if (story.reviewStatus != StoryReviewStatus.draft) {
      throw const UnknownEntityException('draft');
    }
    return story;
  }

  /// Saves a parent's words for [language], creating the translation if there
  /// is none yet; it is unreviewed afterwards unless nothing changed.
  ///
  /// [pages] holds exactly one text per page, empty for a page still missing.
  /// Throws a [FormatException] for a wrong page count or a text over the
  /// bounds, and refuses a book that is not approved or is written in
  /// [language] itself, before anything is saved.
  Future<void> saveTranslation(
    String storyId,
    AppLanguage language, {
    required String title,
    required List<String> pages,
  }) {
    return _library.updateStory(storyId, (story) {
      _requireApproved(story);
      final count = story.content.pages.length;
      if (language == story.content.request.presentation.language ||
          pages.length != count ||
          title.trim().length > maximumStoryTitleLength ||
          pages.any(
            (page) => page.trim().length > maximumStoryPageTextLength,
          )) {
        throw const FormatException('Malformed translation.');
      }
      final current =
          story.content.translationFor(language) ??
          StoryTranslation.blank(language, count);
      return story.withTranslation(
        current.withTexts(title: title, pages: pages),
      );
    });
  }

  /// Marks the translation into [language] as read and accepted, against the
  /// words the book has right now. Refused while a page or the title is empty.
  Future<void> reviewTranslation(String storyId, AppLanguage language) {
    return _library.updateStory(storyId, (story) {
      _requireApproved(story);
      final current = story.content.translationFor(language);
      final pages = [for (final page in story.content.pages) page.text];
      if (current == null ||
          current.titleMissing ||
          current.missingPages(pages.length).isNotEmpty) {
        throw const FormatException('Translation is not complete.');
      }
      return story.withTranslation(
        current.reviewedAgainst(story.content.title, pages),
      );
    });
  }

  /// Removes the translation into [language]; a no-op when there is none.
  Future<void> removeTranslation(String storyId, AppLanguage language) {
    return _library.updateStory(
      storyId,
      (story) => story.withoutTranslation(language),
    );
  }

  /// Refuses anything that is not an approved book.
  StoryBook _requireApproved(StoryBook story) {
    if (story.reviewStatus != StoryReviewStatus.approved) {
      throw const UnknownEntityException('story');
    }
    return story;
  }

  /// Toggles the child-facing favorite marker for one approved book.
  Future<void> toggleFavorite(String storyId) {
    return _library.updateStory(
      storyId,
      (story) => story.withFavorite(!story.isFavorite),
    );
  }

  /// Replaces one book's bounded collection labels after model validation.
  Future<void> setCollections(String storyId, List<String> collections) {
    return _library.updateStory(
      storyId,
      (story) => story.withCollections(collections),
    );
  }

  /// Reads the loaded snapshot or preserves the provider's loading error.
  AppState get _currentState {
    return _ref.read(appControllerProvider).requireValue;
  }

  /// The one seam that writes the library and then publishes it.
  LibraryTransaction get _library => _ref.read(libraryTransactionProvider);

  /// Ensures queued requests still match their saved child profile context.
  ///
  /// A deleted profile is reported as [UnknownEntityException] because a saved
  /// request can outlive the child it belongs to.
  void _validateRequest(StoryRequest request) {
    final profile = _currentState.profileById(request.profileId);
    if (profile == null) {
      throw const UnknownEntityException('child profile');
    }
    if (!request.gender.isSpecified || request.gender != profile.gender) {
      // Reachable by retrying a queued request after the parent edited the
      // child's Girl/Boy choice, so it must stay a recoverable exception.
      throw const UnknownEntityException('matching child profile');
    }
  }

  /// Loads the durable queue before invoking commands on its notifier.
  Future<GenerationQueueController> _queueController() async {
    await _ref.read(generationQueueControllerProvider.future);
    return _ref.read(generationQueueControllerProvider.notifier);
  }

  /// Refuses a second book while one is being made.
  ///
  /// The generator makes one book at a time: starting another would stop the
  /// first and take over its permissions.
  void _requireIdle() {
    if (_runningJobId != null) {
      throw const UnknownEntityException('idle story generator');
    }
  }

  /// Runs one job and saves a queue-derived draft identity exactly once.
  Future<StoryBook> _generateJob(
    GenerationJob job,
    GenerationQueueController queue,
    Set<String> photoPeople,
  ) async {
    final storyId = 'story-${job.id}';
    final completed = _currentState.storyById(storyId);
    if (completed != null) {
      await queue.remove(job.id);
      return completed;
    }
    _requireIdle();
    // Taken before anything is awaited, so two quick taps cannot both pass.
    _runningJobId = job.id;
    try {
      final generator = await _activeGenerator();
      _ref.read(cloudFailureProvider.notifier).record(job.id, null);
      await queue.markRunning(job.id);
      _runningGenerator = generator is CancellableStoryGenerator
          ? generator
          : null;
      Future<StoryBook> run() => generator is ResumableStoryGenerator
          ? generator.resume(
              job.request,
              draft: job.draft,
              onDraft: (draft) => queue.saveDraft(job.id, draft),
            )
          : generator.generate(job.request);
      // Saved people's photos go only where this attempt's consent names them.
      final generated = generator is CloudStoryGenerator
          ? await generator.withPhotoConsent(photoPeople, run)
          : await run();
      final story = generated
          .withId(storyId)
          .withReviewStatus(StoryReviewStatus.draft);
      await _library.mutateStories((stories) => <StoryBook>[story, ...stories]);
      await queue.remove(job.id);
      return story;
    } catch (error, stackTrace) {
      _ref
          .read(cloudFailureProvider.notifier)
          .record(job.id, error is CloudFailure ? error : null);
      try {
        await queue.markFailed(job.id);
      } on Exception {
        // Preserve the generator failure; the running job requeues on restart.
      }
      Error.throwWithStackTrace(error, stackTrace);
    } finally {
      _ref.read(cloudPictureProvider.notifier).clear();
      _runningJobId = null;
      _runningGenerator = null;
      _ref.read(generationProgressProvider.notifier).clear();
    }
  }

  /// Resolves the generator the parent selected, once its settings are loaded.
  ///
  /// Awaiting the stored selection matters: reading the provider while it is
  /// still loading would hand a Local AI family the offline demo instead.
  Future<StoryGenerator> _activeGenerator() async {
    await _ref.read(aiConnectionControllerProvider.future);
    return _ref.read(storyGeneratorProvider);
  }

  /// Asks a remote generator to stop without blocking the local removal.
  Future<void> _cancelRemoteGeneration() async {
    final generator = _runningGenerator;
    if (generator == null) return;
    try {
      await generator.cancelActiveGeneration();
    } on Exception {
      // The saved request is removed either way; an unreachable PC simply
      // stops being polled, and the bridge never persists a partial story.
    }
  }
}
