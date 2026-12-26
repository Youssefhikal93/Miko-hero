import 'package:miko_hero/core/models/story_models.dart';

/// How a story's size follows the listener, without a third control.
///
/// Reading time is not chosen: it is worked out from the page count and the
/// text amount the parent already picks, so it can never contradict them.
/// The age table mirrors `cloud/pacing.mjs`, which asks the writer for
/// sentences of the same length.
abstract final class StoryPacing {
  /// Most words in one sentence for a listener of [age].
  static int wordsPerSentence(int age) {
    if (age <= 3) return 8;
    if (age <= 6) return 9;
    if (age <= 9) return 14;
    return 20;
  }

  /// The text amount that suits [age] before the parent changes it.
  static StoryTextAmount recommendedTextAmount(int age) {
    if (age <= 3) return StoryTextAmount.little;
    if (age <= 9) return StoryTextAmount.some;
    return StoryTextAmount.lots;
  }

  /// Minutes to read the book aloud, looking at each picture, at least one.
  ///
  /// Writers rarely fill the longest sentence, so three quarters of the word
  /// budget is counted, read at 110 words a minute, plus 20 seconds a page for
  /// the picture.
  static int readingMinutes({
    required int age,
    required StoryLength length,
    required StoryTextAmount amount,
  }) {
    final sentences = (amount.minimumSentences + amount.maximumSentences) / 2;
    final words = length.pageCount * sentences * wordsPerSentence(age) * 0.75;
    final seconds = words / 110 * 60 + length.pageCount * 20;
    final minutes = (seconds / 60).round();
    return minutes < 1 ? 1 : minutes;
  }
}
