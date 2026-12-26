import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';
import 'package:miko_hero/features/settings/cloud_access_prompt.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/features/story_creation/story_people_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/local_ai_messages.dart';
import 'package:miko_hero/shared/screen_layout.dart';

/// Parent-only readiness summary and durable generation queue controls.
class GenerationCenterPage extends ConsumerStatefulWidget {
  /// Creates the routed local generation center.
  const GenerationCenterPage({super.key});

  @override
  /// Creates retry progress state for one job at a time.
  ConsumerState<GenerationCenterPage> createState() {
    return _GenerationCenterPageState();
  }
}

/// Coordinates queue retry and cancellation without owning persistence.
class _GenerationCenterPageState extends ConsumerState<GenerationCenterPage> {
  String? _activeJobId;

  @override
  /// Shows honest backend readiness followed by persisted pending requests.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final queue = ref.watch(generationQueueControllerProvider);
    return ScreenLayout(
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeading(
            title: cloudBooks ? 'Cloudflare' : text.generationCenterTitle,
            subtitle: cloudBooks ? text.cloudNotice : text.generationCenterBody,
          ),
          const SizedBox(height: 20),
          const CloudAccessNotice(),
          if (!cloudBooks) const _ActiveGeneratorCard(),
          const SizedBox(height: 20),
          Text(
            text.generationQueueTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          queue.when(
            data: _queueContent,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => _QueueError(
              onRetry: () {
                ref.invalidate(generationQueueControllerProvider);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Renders an empty state or one command card per persisted request.
  Widget _queueContent(List<GenerationJob> jobs) {
    final text = AppLocalizations.of(context);
    if (jobs.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text.generationQueueEmpty),
        ),
      );
    }
    final progress = ref.watch(generationProgressProvider);
    // One book at a time: a second one would stop the first.
    final idle =
        _activeJobId == null &&
        !jobs.any((job) => job.status == GenerationJobStatus.running);
    return Column(
      children: jobs
          .map(
            (job) => _GenerationJobCard(
              job: job,
              isBusy: _activeJobId == job.id,
              canRetry: idle,
              progressMessage: _activeJobId == job.id && progress != null
                  ? localAiProgressMessage(text, progress)
                  : null,
              picturesDrawn: job.draft == null
                  ? null
                  : ref.watch(cloudDraftPicturesProvider(job.id)).value,
              onRetry: () => _retry(job),
              onKeep: () => _keep(job),
              onCancel: () => _cancel(job),
            ),
          )
          .toList(growable: false),
    );
  }

  /// Retries one job and routes its successfully saved draft to review.
  Future<void> _retry(GenerationJob job) async {
    if (_activeJobId != null) return;
    final consent = cloudBooks
        ? await CloudConsent.ask(
            context,
            ref,
            job.request.profileId,
            job.request.heroName,
            people: photoPeopleOf(
              ref.read(appControllerProvider).requireValue,
              job.request.profileId,
              job.request.prompt.memory,
            ),
          )
        : null;
    if (!mounted || (cloudBooks && consent == null)) return;
    setState(() => _activeJobId = job.id);
    try {
      final story = await ref
          .read(storyControllerProvider)
          .retryGeneration(job.id, consent: consent);
      if (mounted) context.go('/review/${story.id}');
    } on Exception catch (error) {
      if (!mounted) return;
      _showError(error);
      setState(() => _activeJobId = null);
    }
  }

  /// Keeps an unfinished book without its missing pictures and opens it.
  Future<void> _keep(GenerationJob job) async {
    if (_activeJobId != null) return;
    try {
      final story = await ref
          .read(storyControllerProvider)
          .keepUnfinishedStory(job.id);
      if (mounted) context.go('/review/${story.id}');
    } on Exception catch (error) {
      if (mounted) _showError(error);
    }
  }

  /// Confirms removal of one pending request without deleting saved stories.
  Future<void> _cancel(GenerationJob job) async {
    final text = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.cancelGenerationTitle),
        content: Text(text.cancelGenerationBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => context.pop(false),
            child: Text(text.cancel),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: Text(text.removeFromQueue),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(storyControllerProvider).cancelGeneration(job.id);
    } on Exception catch (error) {
      if (mounted) _showError(error);
    }
  }

  /// Shows one localized failure without exposing request or family content.
  ///
  /// A failure reported by the PC keeps its typed reason, so the parent reads
  /// what actually went wrong instead of one generic sentence.
  void _showError(Object error) {
    final text = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            cloudFailureMessage(context, text, error) ??
                localAiFailureMessage(text, error),
          ),
        ),
      );
  }
}

/// Honest report of the generator the parent selected and its readiness.
class _ActiveGeneratorCard extends ConsumerWidget {
  /// Creates the readiness card from the stored AI connection settings.
  const _ActiveGeneratorCard();

  @override
  /// States which generator will run and whether the PC is usable for it.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final connection = ref.watch(aiConnectionControllerProvider).value;
    final usesLocalAi = connection?.usesLocalAi ?? false;
    final isPaired = connection?.isPaired ?? false;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _ReadinessRow(
              icon: usesLocalAi ? AppIcons.localAi : AppIcons.offlineGenerator,
              title: text.storyGeneratorMode,
              status: usesLocalAi
                  ? text.localAiGeneratorMode
                  : text.demoGeneratorMode,
              isReady: !usesLocalAi || isPaired,
            ),
            const Divider(),
            if (usesLocalAi) ...<Widget>[
              _ReadinessRow(
                icon: AppIcons.pair,
                title: text.aiConnectionTitle,
                status: isPaired
                    ? text.bridgeStatusReady
                    : text.notConnectedYet,
                isReady: isPaired,
              ),
              const Divider(),
            ],
            _ReadinessRow(
              icon: AppIcons.illustration,
              title: text.comfyUiStatus,
              status: text.notConnectedYet,
              isReady: false,
            ),
            const SizedBox(height: 12),
            Text(text.pcRequirementStatus),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.go('/settings'),
              icon: const Icon(AppIcons.bridge),
              label: Text(text.openAiConnectionSettings),
            ),
          ],
        ),
      ),
    );
  }
}

/// One backend status row with accessible icon and text state.
class _ReadinessRow extends StatelessWidget {
  /// Creates a row from one backend label and readiness result.
  const _ReadinessRow({
    required this.icon,
    required this.title,
    required this.status,
    required this.isReady,
  });

  final IconData icon;
  final String title;
  final String status;
  final bool isReady;

  @override
  /// Uses color as reinforcement while keeping status available as text.
  Widget build(BuildContext context) {
    final statusColor = isReady ? AppTheme.ready : AppTheme.attention;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(title),
      // Below the title, not beside it: beside it a long status leaves the
      // title no width at large text sizes.
      subtitle: Text(status, style: TextStyle(color: statusColor)),
    );
  }
}

/// One durable request with status and safe retry or cancel controls.
class _GenerationJobCard extends StatelessWidget {
  /// Creates a queue card from the current persisted job snapshot.
  const _GenerationJobCard({
    required this.job,
    required this.isBusy,
    required this.canRetry,
    required this.progressMessage,
    required this.picturesDrawn,
    required this.onRetry,
    required this.onKeep,
    required this.onCancel,
  });

  final GenerationJob job;
  final bool isBusy;

  /// Whether nothing is being made now, so this request may start again.
  final bool canRetry;
  final String? progressMessage;

  /// Pictures already kept on this device for an unfinished book, else null.
  final int? picturesDrawn;
  final VoidCallback onRetry;

  /// Keeps the book as a draft without the pictures still missing.
  final VoidCallback onKeep;
  final VoidCallback onCancel;

  @override
  /// Shows hero and theme context without displaying private profile photos.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: <Widget>[
            const Icon(AppIcons.job),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    job.request.heroName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(job.request.theme),
                  Text(_statusName(text, job.status)),
                  if (picturesDrawn != null)
                    Text(
                      text.generationPicturesDrawn(
                        picturesDrawn!,
                        job.draft!.pictureKeys.length,
                      ),
                      key: ValueKey<String>('job-pictures-${job.id}'),
                    ),
                  LiveBookDetails(job: job),
                  if (picturesDrawn != null &&
                      !isBusy &&
                      job.status != GenerationJobStatus.running)
                    TextButton(
                      key: ValueKey<String>('job-keep-${job.id}'),
                      onPressed: onKeep,
                      child: Text(text.keepWithoutPictures),
                    ),
                  if (progressMessage != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        progressMessage!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: canRetry ? onRetry : null,
              tooltip: text.retryGeneration,
              icon: isBusy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.refresh),
            ),
            IconButton(
              // Deliberately still enabled while this job is running: it is
              // the parent's only way to stop a story the PC already started.
              onPressed: onCancel,
              tooltip: text.removeFromQueue,
              icon: const Icon(AppIcons.close),
            ),
          ],
        ),
      ),
    );
  }

  /// Localizes one persisted lifecycle state.
  String _statusName(AppLocalizations text, GenerationJobStatus status) {
    return switch (status) {
      GenerationJobStatus.queued => text.generationQueued,
      GenerationJobStatus.running => text.generationRunning,
      GenerationJobStatus.failed => text.generationFailed,
    };
  }
}

/// Retry surface for corrupt or unreadable local queue state.
class _QueueError extends StatelessWidget {
  /// Creates a queue error surface with a non-destructive reload command.
  const _QueueError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  /// Keeps malformed queue bytes intact while offering a retry.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(AppIcons.error),
        title: Text(text.somethingWentWrong),
        trailing: TextButton(onPressed: onRetry, child: Text(text.retry)),
      ),
    );
  }
}
