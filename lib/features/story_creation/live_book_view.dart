import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// The next 00:00 UTC after [now], when the free AI allowance starts again.
DateTime dailyAllowanceReset(DateTime now) {
  final utc = now.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day + 1);
}

/// Explains one cloud failure in words a parent can act on.
///
/// A used-up daily allowance names the local time it starts again; a short
/// rate limit says to wait a few minutes; anything else is the general reason.
String? cloudFailureMessage(
  BuildContext context,
  AppLocalizations text,
  Object error, {
  DateTime? now,
}) {
  if (error == CloudFailure.dailyQuota) {
    final reset = dailyAllowanceReset(now ?? DateTime.now()).toLocal();
    final time = DateFormat.jm(
      Localizations.localeOf(context).toString(),
    ).format(reset);
    return text.cloudQuotaDaily(time);
  }
  if (error == CloudFailure.quota) return text.cloudQuotaShort;
  if (error == CloudFailure.storage) return text.cloudStorageFull;
  if (error == CloudFailure.signedOut) return text.cloudSignedOut;
  if (error == CloudFailure.noAddress) return text.cloudNoAddressBody;
  if (error is CloudFailure) return text.cloudFailed;
  return null;
}

/// Pictures of an unfinished book as they reach this device, in page order.
///
/// A page not drawn yet is null. They belong to a draft nobody approved, so
/// only the parent-only generation page reads them.
final cloudDraftThumbnailsProvider = FutureProvider.autoDispose
    .family<List<Uint8List?>, String>((ref, jobId) async {
      final jobs = await ref.watch(generationQueueControllerProvider.future);
      ref.watch(cloudPictureProvider);
      final draft = jobs.where((job) => job.id == jobId).firstOrNull?.draft;
      if (draft == null) return const <Uint8List?>[];
      final store = ref.watch(illustrationStoreProvider);
      final pictures = <Uint8List?>[];
      for (final key in draft.pictureKeys) {
        try {
          pictures.add((await store.read(key))?.bytes);
        } on Exception {
          pictures.add(null);
        }
      }
      return pictures;
    });

/// What a running or stopped cloud book is doing, shown on its job card.
///
/// Names the stage, previews finished pictures, reminds that closing the tab
/// stops the work, and explains why a book stopped. The previews are of an
/// unapproved draft, so this widget lives only on the parent-gated page.
class LiveBookDetails extends ConsumerWidget {
  /// Creates the live view for one persisted [job].
  const LiveBookDetails({required this.job, super.key});

  /// The job being followed.
  final GenerationJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final running = job.status == GenerationJobStatus.running;
    final failure = ref.watch(cloudFailureProvider)[job.id];
    final pictures =
        ref.watch(cloudDraftThumbnailsProvider(job.id)).value ??
        const <Uint8List?>[];
    final current = ref.watch(cloudPictureProvider);
    final drawn = pictures.where((p) => p != null).length;
    final total = job.draft?.pictureKeys.length ?? 0;
    final timings = ref.watch(pictureTimingsProvider).value ?? const <int>[];
    final left = running && current != null
        ? estimateRemaining(timings, total - drawn)
        : null;
    final failureText = failure == null || running
        ? null
        : cloudFailureMessage(context, text, failure);
    final stage = !running
        ? null
        : job.draft == null
        ? text.liveStageWriting
        : current != null
        ? text.illustrationsDrawing(current.$1, current.$2)
        : drawn >= total && total > 0
        ? text.liveStageFinishing
        : text.liveStageHero;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (stage != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              liveRegion: true,
              child: Text(
                stage,
                key: ValueKey<String>('live-stage-${job.id}'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        if (left != null)
          Text(
            text.liveEstimate(left.inMinutes < 1 ? 1 : left.inMinutes),
            key: ValueKey<String>('live-estimate-${job.id}'),
          ),
        if (running)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              text.liveKeepOpen,
              key: ValueKey<String>('live-keep-open-${job.id}'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        if (failureText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              failureText,
              key: ValueKey<String>('live-failure-${job.id}'),
              style: TextStyle(color: AppTheme.attention),
            ),
          ),
        if (drawn > 0) ...<Widget>[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final (index, bytes) in pictures.indexed)
                if (bytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      bytes,
                      key: ValueKey<String>('live-picture-${job.id}-$index'),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            text.liveDraftNotice,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
