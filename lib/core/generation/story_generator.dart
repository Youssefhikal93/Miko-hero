import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Boundary implemented by demo generation and by local AI generation.
abstract interface class StoryGenerator {
  /// Produces a complete book or propagates a generation failure to the UI.
  Future<StoryBook> generate(StoryRequest request);
}

/// Generator whose work runs elsewhere and can be stopped after it started.
///
/// The offline demo finishes immediately and needs none of this; a generator
/// waiting on the family PC must be able to tell that PC to stop, so that
/// cancelling in the app never leaves a job running on the other machine.
abstract interface class CancellableStoryGenerator implements StoryGenerator {
  /// Stops the generation currently in flight, if there is one.
  ///
  /// Safe to call when nothing is running, so a queue command never has to
  /// know whether generation already started.
  Future<void> cancelActiveGeneration();
}

/// Saves the written half of a book so an interruption cannot lose it.
typedef CloudDraftSaver = Future<void> Function(CloudBookDraft draft);

/// Generator that can continue a book it could not finish.
abstract interface class ResumableStoryGenerator
    implements CancellableStoryGenerator {
  /// Writes the book, or continues [draft] without rewriting it.
  ///
  /// [onDraft] is awaited as soon as the written story exists and before any
  /// picture is drawn. Pictures already stored for [draft] are never drawn
  /// again. On failure the draft and its finished pictures stay where they are;
  /// removing them is the caller's decision.
  Future<StoryBook> resume(
    StoryRequest request, {
    CloudBookDraft? draft,
    required CloudDraftSaver onDraft,
  });
}
