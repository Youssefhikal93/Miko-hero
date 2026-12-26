import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_pacing.dart';

/// Holds reading time to the page count and text amount it is worked from.
void main() {
  test('older children get longer sentences and fuller pages', () {
    expect(
      StoryPacing.wordsPerSentence(2),
      lessThan(StoryPacing.wordsPerSentence(12)),
    );
    expect(StoryPacing.recommendedTextAmount(2), StoryTextAmount.little);
    expect(StoryPacing.recommendedTextAmount(6), StoryTextAmount.some);
    expect(StoryPacing.recommendedTextAmount(12), StoryTextAmount.lots);
  });

  test('reading time only grows with pages and text, and is never zero', () {
    int minutes(int age, StoryLength length, StoryTextAmount amount) =>
        StoryPacing.readingMinutes(age: age, length: length, amount: amount);

    expect(
      minutes(2, StoryLength.short, StoryTextAmount.little),
      greaterThanOrEqualTo(1),
    );
    for (final age in [2, 6, 12]) {
      for (final amount in StoryTextAmount.values) {
        expect(
          minutes(age, StoryLength.short, amount),
          lessThanOrEqualTo(minutes(age, StoryLength.long, amount)),
        );
      }
    }
    expect(
      minutes(6, StoryLength.medium, StoryTextAmount.little),
      lessThan(minutes(6, StoryLength.medium, StoryTextAmount.lots)),
    );
    expect(
      minutes(6, StoryLength.short, StoryTextAmount.some),
      inInclusiveRange(3, 5),
    );
    expect(
      minutes(12, StoryLength.long, StoryTextAmount.lots),
      greaterThan(10),
    );
  });
}
