import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/ai_connection/local_ai_progress.dart';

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

/// Holds only page counters, never a portrait.
class CloudPictureProgress extends Notifier<(int, int)?> {
  @override
  (int, int)? build() => null;

  /// Shows the page being drawn.
  void report(int index, int total) {
    state = (index, total);
  }

  /// Clears the counters when a job settles.
  void clear() {
    state = null;
  }
}
