import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/local_identity.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';

/// Supplies the UTC clock used for collision-free queue identities.
final generationClockProvider = Provider<DateTime Function()>((ref) {
  return DateTime.now;
});

/// Exposes the durable pending generation queue to commands and status UI.
final generationQueueControllerProvider =
    AsyncNotifierProvider<GenerationQueueController, List<GenerationJob>>(
      GenerationQueueController.new,
    );

/// Owns queue persistence independently from completed application state.
class GenerationQueueController extends AsyncNotifier<List<GenerationJob>> {
  @override
  /// Loads jobs, validates profile references, and safely requeues interruptions.
  Future<List<GenerationJob>> build() async {
    final repository = await ref.watch(localRepositoryProvider.future);
    // Read once: watching would reload the queue at every saved change, and a
    // book being written would fall back to waiting. Restoring a backup and
    // clearing the family reload it themselves.
    final appState = await ref.read(appControllerProvider.future);
    final jobs = await repository.readGenerationJobs();
    for (final job in jobs) {
      if (appState.profileById(job.request.profileId) == null) {
        throw LocalDataFormatException(
          const FormatException(
            'Generation job references an unknown profile.',
          ),
        );
      }
    }
    final normalized = jobs
        .map(
          (job) => job.status == GenerationJobStatus.running
              ? job.withStatus(GenerationJobStatus.queued)
              : job,
        )
        .toList(growable: false);
    if (!_sameStatuses(jobs, normalized)) {
      await repository.saveGenerationJobs(normalized);
    }
    return List<GenerationJob>.unmodifiable(normalized);
  }

  /// Saves a validated request before any generator work begins.
  Future<GenerationJob> enqueue(StoryRequest request) async {
    final jobs = state.requireValue;
    final createdAt = ref.read(generationClockProvider)().toUtc();
    final job = GenerationJob(
      id: _newJobId(jobs, createdAt),
      createdAt: createdAt,
      request: request,
      status: GenerationJobStatus.queued,
    );
    await _persist(<GenerationJob>[...jobs, job]);
    return job;
  }

  /// Marks one queued or failed request as actively generating.
  Future<GenerationJob> markRunning(String jobId) {
    return _replaceStatus(jobId, GenerationJobStatus.running);
  }

  /// Saves the written half of a cloud book on its job, before any picture.
  ///
  /// A request already removed elsewhere raises [UnknownEntityException].
  Future<void> saveDraft(String jobId, CloudBookDraft draft) async {
    final jobs = state.requireValue;
    var found = false;
    final savedJobs = jobs
        .map((job) {
          if (job.id != jobId) return job;
          found = true;
          return job.withDraft(draft);
        })
        .toList(growable: false);
    if (!found) throw const UnknownEntityException('generation job');
    await _persist(savedJobs);
  }

  /// Marks one unsuccessful attempt as safely retryable.
  Future<void> markFailed(String jobId) async {
    await _replaceStatus(jobId, GenerationJobStatus.failed);
  }

  /// Permanently removes a cancelled or successfully completed request.
  ///
  /// A request already removed elsewhere raises [UnknownEntityException].
  Future<void> remove(String jobId) async {
    final jobs = state.requireValue;
    final savedJobs = jobs.where((job) => job.id != jobId).toList();
    if (savedJobs.length == jobs.length) {
      throw const UnknownEntityException('generation job');
    }
    await _persist(savedJobs);
  }

  /// Volume numbers of the sequels still queued for series [seriesId].
  Iterable<int> queuedVolumesOf(String seriesId) => <int>[
    for (final job in state.requireValue)
      if (job.request.series?.id == seriesId) job.request.series!.volume,
  ];

  /// Resolves one current job for an explicit retry command.
  ///
  /// A request already removed elsewhere raises [UnknownEntityException].
  GenerationJob jobById(String jobId) {
    for (final job in state.requireValue) {
      if (job.id == jobId) return job;
    }
    throw const UnknownEntityException('generation job');
  }

  /// Replaces one job status while retaining request identity and order.
  Future<GenerationJob> _replaceStatus(
    String jobId,
    GenerationJobStatus status,
  ) async {
    final jobs = state.requireValue;
    GenerationJob? savedJob;
    final savedJobs = jobs
        .map((job) {
          if (job.id != jobId) return job;
          savedJob = job.withStatus(status);
          return savedJob!;
        })
        .toList(growable: false);
    if (savedJob == null) throw const UnknownEntityException('generation job');
    await _persist(savedJobs);
    return savedJob!;
  }

  /// Persists a complete immutable queue before publishing it to listeners.
  Future<void> _persist(List<GenerationJob> jobs) async {
    final savedJobs = List<GenerationJob>.unmodifiable(jobs);
    final repository = await ref.read(localRepositoryProvider.future);
    await repository.saveGenerationJobs(savedJobs);
    state = AsyncData(savedJobs);
  }

  /// Creates a collision-free identity from the enqueue timestamp.
  String _newJobId(List<GenerationJob> jobs, DateTime createdAt) {
    return newLocalId(
      prefix: 'generation',
      createdAt: createdAt,
      takenIds: jobs.map((job) => job.id),
    );
  }

  /// Detects whether interrupted running states required normalization.
  bool _sameStatuses(List<GenerationJob> left, List<GenerationJob> right) {
    for (var index = 0; index < left.length; index++) {
      if (left[index].status != right[index].status) return false;
    }
    return true;
  }
}

/// How many pictures of one unfinished book this device already holds.
///
/// Counted from the illustration store, the same place resuming looks, so the
/// number a parent reads is the number that will not be drawn again.
final cloudDraftPicturesProvider = FutureProvider.autoDispose
    .family<int, String>((ref, jobId) async {
      final jobs = await ref.watch(generationQueueControllerProvider.future);
      // Each page that starts means the one before it was kept.
      ref.watch(cloudPictureProvider);
      final draft = jobs.where((job) => job.id == jobId).firstOrNull?.draft;
      if (draft == null) return 0;
      final store = ref.watch(illustrationStoreProvider);
      var drawn = 0;
      for (final key in draft.pictureKeys) {
        try {
          if (await store.read(key) != null) drawn++;
        } on Exception {
          // An unreadable picture counts as not drawn yet.
        }
      }
      return drawn;
    });
