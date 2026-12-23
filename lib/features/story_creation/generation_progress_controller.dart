import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/ai_connection/local_ai_progress.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Exposes what the paired PC is doing during the current generation.
///
/// Null whenever nothing is running, and always null for the offline demo
/// generator, which finishes before a stage would be worth showing.
final generationProgressProvider =
    NotifierProvider<GenerationProgressController, LocalAiProgress?>(
      GenerationProgressController.new,
    );

/// Holds the latest local-AI stage without persisting anything.
class GenerationProgressController extends Notifier<LocalAiProgress?> {
  @override
  /// Starts every session with no generation in flight.
  LocalAiProgress? build() => null;

  /// Publishes the stage the generator just reached.
  void report(LocalAiProgress progress) {
    state = progress;
  }

  /// Clears progress once a request finished, failed, or was cancelled.
  void clear() {
    state = null;
  }
}

/// Current page being drawn for the cloud book.
final cloudPictureProvider =
    NotifierProvider<CloudPictureProgress, (int, int)?>(
      CloudPictureProgress.new,
    );

/// Pictures timed on this device before a remaining time is shown.
const minPictureTimings = 5;

/// Longest gap between two pictures that still counts as one picture's time.
const maxPictureTiming = Duration(minutes: 5);

const _timingsKey = 'cloud_picture_seconds';

/// Remaining time from this device's own picture history, or null.
///
/// Fewer than [minPictureTimings] samples is not enough to say anything, so
/// nothing is promised. The median ignores one unusually slow picture.
Duration? estimateRemaining(List<int> seconds, int picturesLeft) {
  if (seconds.length < minPictureTimings || picturesLeft <= 0) return null;
  final sorted = [...seconds]..sort();
  final median = sorted[sorted.length ~/ 2];
  return Duration(seconds: median * picturesLeft);
}

/// Holds only page counters, never a portrait.
class CloudPictureProgress extends Notifier<(int, int)?> {
  DateTime? _startedAt;

  @override
  (int, int)? build() => null;

  /// Shows the page being drawn and times the one before it.
  void report(int index, int total) {
    final now = DateTime.now();
    final started = _startedAt;
    if (started != null && state != null && state!.$1 == index - 1) {
      final took = now.difference(started);
      if (took <= maxPictureTiming) _remember(took.inSeconds);
    }
    _startedAt = now;
    state = (index, total);
  }

  /// Clears the counters when a job settles.
  void clear() {
    _startedAt = null;
    state = null;
  }

  Future<void> _remember(int seconds) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = preferences.getStringList(_timingsKey) ?? <String>[];
      saved.add('$seconds');
      await preferences.setStringList(
        _timingsKey,
        saved.length > 20 ? saved.sublist(saved.length - 20) : saved,
      );
    } on Object {
      // Timing is a convenience; losing a sample is harmless.
    }
  }
}

/// How long recent pictures took on this device, in seconds.
final pictureTimingsProvider = FutureProvider.autoDispose<List<int>>((
  ref,
) async {
  ref.watch(cloudPictureProvider);
  final preferences = await SharedPreferences.getInstance();
  return [
    for (final item in preferences.getStringList(_timingsKey) ?? <String>[])
      ?int.tryParse(item),
  ];
});

/// Why each stopped job stopped, kept only while the app is open.
final cloudFailureProvider =
    NotifierProvider<CloudFailureLog, Map<String, CloudFailure>>(
      CloudFailureLog.new,
    );

/// Remembers the typed reason a job failed so its card can explain it.
class CloudFailureLog extends Notifier<Map<String, CloudFailure>> {
  @override
  Map<String, CloudFailure> build() => <String, CloudFailure>{};

  /// Records [failure] for [jobId], or forgets the job when it is null.
  void record(String jobId, CloudFailure? failure) {
    final next = {...state};
    if (failure == null) {
      next.remove(jobId);
    } else {
      next[jobId] = failure;
    }
    state = next;
  }
}
