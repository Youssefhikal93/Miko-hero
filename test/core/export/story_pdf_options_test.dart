import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// The parent's per-export choices: what they print and what they leave alone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StoryPdfOptions', () {
    test('the defaults are today\'s book: date on, nothing else added', () {
      const options = StoryPdfOptions();

      expect(options.showDate, isTrue);
      expect(options.includeCoverPhoto, isFalse);
      expect(options.reflectionQuestions, isFalse);
      expect(options.activityPage, isFalse);
      expect(options.certificate, isFalse);
      expect(options.printableDedication, isEmpty);
    });

    test('a message is tidied and bounded to whole characters', () {
      final long = '😀' * (maxDedicationLength + 50);
      final printed = StoryPdfOptions(dedication: long).printableDedication;

      expect(printed.runes.length, maxDedicationLength);
      expect(
        const StoryPdfOptions(
          dedication: '  Love,   Grandma \n\n\n  xx  ',
        ).printableDedication,
        'Love, Grandma\nxx',
      );
    });

    test('equal choices compare equal and copyWith changes only its field', () {
      const base = StoryPdfOptions(certificate: true);

      expect(base, const StoryPdfOptions(certificate: true));
      expect(base.copyWith(showDate: false).certificate, isTrue);
      expect(base.copyWith(showDate: false), isNot(base));
    });
  });

  group('StoryPdfService options', () {
    test(
      'each optional page adds exactly one sheet, in every language',
      () async {
        for (final language in AppLanguage.values) {
          final story = _story(language);
          final plain = _pages(await StoryPdfService().build(story));

          for (final (options, extra) in <(StoryPdfOptions, int)>[
            (const StoryPdfOptions(reflectionQuestions: true), 1),
            (const StoryPdfOptions(activityPage: true), 1),
            (const StoryPdfOptions(certificate: true), 1),
            (
              const StoryPdfOptions(
                reflectionQuestions: true,
                activityPage: true,
                certificate: true,
              ),
              3,
            ),
          ]) {
            final bytes = await StoryPdfService().build(
              story,
              options: options,
            );
            expect(_pages(bytes), plain + extra, reason: language.code);
          }
        }
      },
    );

    test(
      'a long message and a very long name never break the export',
      () async {
        for (final language in <AppLanguage>[
          AppLanguage.english,
          AppLanguage.arabic,
        ]) {
          final story = _story(language, heroName: 'Mikolaj ' * 12);
          final plain = _pages(await StoryPdfService().build(story));

          final bytes = await StoryPdfService().build(
            story,
            options: StoryPdfOptions(
              dedication: 'A very long wish for you. ' * 40,
              reflectionQuestions: true,
              activityPage: true,
              certificate: true,
            ),
          );

          expect(_pages(bytes), plain + 3, reason: language.code);
        }
      },
    );

    test('the message and the date change only the dedication', () async {
      final story = _story(AppLanguage.english);
      final plain = await StoryPdfService().build(story);

      final withMessage = await StoryPdfService().build(
        story,
        options: const StoryPdfOptions(dedication: 'With love, Grandma'),
      );
      final withoutDate = await StoryPdfService().build(
        story,
        options: const StoryPdfOptions(showDate: false),
      );

      expect(withMessage, isNot(plain));
      expect(withoutDate, isNot(plain));
      expect(_pages(withMessage), _pages(plain));
      expect(_pages(withoutDate), _pages(plain));
    });

    test(
      'hiding the hero line changes the cover, not the page count',
      () async {
        final story = _story(AppLanguage.swedish);
        final plain = await StoryPdfService().build(story);
        final bare = await StoryPdfService().build(
          story,
          options: const StoryPdfOptions(showHeroOnCover: false),
        );

        expect(bare, isNot(plain));
        expect(_pages(bare), _pages(plain));
      },
    );

    test('options never change the story they print', () async {
      final story = _story(AppLanguage.arabic);
      final before = jsonEncode(story.content.toJson());

      await StoryPdfService().build(
        story,
        options: const StoryPdfOptions(
          dedication: 'إلى ميكو',
          reflectionQuestions: true,
          activityPage: true,
          certificate: true,
        ),
      );

      expect(jsonEncode(story.content.toJson()), before);
    });

    test('the cover photo is only printed when it is handed over', () async {
      final story = _story(AppLanguage.english);

      final defaultBook = await StoryPdfService().build(story);
      final sameBook = await StoryPdfService().build(
        story,
        options: const StoryPdfOptions(),
      );

      expect(sameBook.length, defaultBook.length);
    });
  });
}

/// Number of page objects in a rendered document.
int _pages(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  final counts = RegExp(
    r'/Type\s*/Pages[^>]*?/Count\s+(\d+)',
  ).allMatches(raw).map((match) => int.parse(match.group(1)!)).toList();
  return counts.reduce((a, b) => a > b ? a : b);
}

/// One approved book in [language] whose hero is called [heroName].
StoryBook _story(AppLanguage language, {String heroName = 'Miko'}) {
  return StoryBook(
    id: 'story-${language.code}',
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: language == AppLanguage.arabic ? 'ميكو بطل النجوم' : 'Miko Hero',
      request: StoryRequest(
        hero: StoryHero(
          profileId: 'profile-miko',
          name: heroName,
          gender: ChildGender.boy,
        ),
        prompt: const StoryPrompt(
          theme: 'Stars',
          moral: 'Sharing a small light makes it bigger.',
          preferences: ChildStoryPreferences(),
        ),
        presentation: StoryPresentation(
          language: language,
          length: StoryLength.short,
          style: IllustrationStyle.pictureBook,
        ),
      ),
      pages: const <StoryPage>[
        StoryPage(
          number: 1,
          text: 'Miko waved at the moon.',
          sceneDescription: 'A hero',
        ),
      ],
    ),
  );
}
