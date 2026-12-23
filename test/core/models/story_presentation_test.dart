import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Holds the saved form of a story's presentation to what older files contain.
void main() {
  test('the amount of text survives storage', () {
    for (final amount in StoryTextAmount.values) {
      final restored = StoryPresentation.fromJson(
        StoryPresentation(
          language: AppLanguage.english,
          length: StoryLength.long,
          style: IllustrationStyle.watercolor,
          textAmount: amount,
        ).toJson(),
      );
      expect(restored.textAmount, amount);
    }
  });

  test('a story saved before the choice existed still opens', () {
    final saved = <String, Object?>{
      'language': 'sv',
      'length': 'short',
      'style': 'pictureBook',
    };

    expect(StoryPresentation.fromJson(saved).textAmount, StoryTextAmount.some);
    expect(
      () => StoryPresentation.fromJson(saved..['textAmount'] = 'endless'),
      throwsFormatException,
    );
  });

  test('a mood survives storage, and a missing or unknown one means none', () {
    for (final mood in StoryMood.values) {
      final restored = StoryPresentation.fromJson(
        StoryPresentation(
          language: AppLanguage.english,
          length: StoryLength.short,
          style: IllustrationStyle.pictureBook,
          mood: mood,
        ).toJson(),
      );
      expect(restored.mood, mood);
    }
    final saved = <String, Object?>{
      'language': 'en',
      'length': 'short',
      'style': 'pictureBook',
    };
    expect(StoryPresentation.fromJson(saved).mood, isNull);
    expect(StoryPresentation.fromJson(saved..['mood'] = 'gloomy').mood, isNull);
    expect(StoryPresentation.fromJson(saved..['mood'] = 3).mood, isNull);
  });
}
