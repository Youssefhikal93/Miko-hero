import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/pdf_lesson_words.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

void main() {
  final arabic = lookupAppLocalizations(const Locale('ar'));

  test('a suggested value is printed in the language of the book', () {
    expect(pdfMoral(_book('Patience'), arabic), 'الصبر');
    expect(pdfMoral(_book(' tålamod '), arabic), 'الصبر');
    expect(pdfMoral(_book('Tell the truth'), arabic), 'Tell the truth');
  });

  test('the last sheet says what the hero found out, else the value', () {
    const lesson = StoryLesson(text: 'الانتظار أجمل.', question: 'وأنت؟');
    expect(
      pdfClosingWords(_book('Patience', lesson: lesson), arabic),
      'الانتظار أجمل.\n\nوأنت؟',
    );
    expect(
      pdfClosingWords(
        _book('Patience', lesson: const StoryLesson(question: 'وأنت؟')),
        arabic,
      ),
      'الصبر\n\nوأنت؟',
    );
    expect(pdfClosingWords(_book('Patience'), arabic), 'الصبر');
  });
}

StoryBook _book(String moral, {StoryLesson? lesson}) => StoryBook(
  id: 'story-1',
  createdAt: DateTime.utc(2026, 12, 26),
  content: StoryContent(
    title: 'فانوس',
    lesson: lesson,
    request: StoryRequest(
      hero: const StoryHero(
        profileId: 'profile-miko',
        name: 'Miko',
        gender: ChildGender.boy,
      ),
      prompt: StoryPrompt(
        theme: 'Stars',
        moral: moral,
        preferences: const ChildStoryPreferences(),
      ),
      presentation: const StoryPresentation(
        language: AppLanguage.arabic,
        length: StoryLength.short,
        style: IllustrationStyle.pictureBook,
      ),
    ),
    pages: const <StoryPage>[
      StoryPage(number: 1, text: 'نص', sceneDescription: 'A scene'),
    ],
  ),
);
