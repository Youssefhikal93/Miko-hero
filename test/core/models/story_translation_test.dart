import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/backup/backup_bundle_codec.dart';
import 'package:miko_hero/core/backup/story_picture_remap.dart';
import 'package:miko_hero/core/backup/story_share_codec.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/shared_story.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_translation.dart';

import '../../support/seeded_device.dart';

List<String> _words(StoryBook story) => [
  for (final page in story.content.pages) page.text,
];

/// An English two-page book carrying a reviewed Arabic translation.
StoryBook _bilingual({bool reviewed = true}) {
  final plain = book(profileId: 'miko', pageCount: 2);
  var translation = StoryTranslation(
    language: AppLanguage.arabic,
    title: 'حديقة القمر',
    pages: const ['الصفحة الأولى.', 'الصفحة الثانية.'],
  );
  if (reviewed) {
    translation = translation.reviewedAgainst(
      plain.content.title,
      _words(plain),
    );
  }
  return plain.withTranslation(translation);
}

void main() {
  group('StoryTranslation', () {
    test('round-trips and ignores anything malformed', () {
      final good = StoryTranslation(
        language: AppLanguage.swedish,
        title: 'Titel',
        pages: const ['a', 'b'],
      ).reviewedAgainst('t', ['x']);
      final back = StoryTranslation.tryParse(
        jsonDecode(jsonEncode(good.toJson())),
      )!;
      expect(back.language, AppLanguage.swedish);
      expect(back.pages, ['a', 'b']);
      expect(back.reviewed, isTrue);
      expect(back.reviewedSource, good.reviewedSource);
      for (final bad in <Object?>[
        null,
        'x',
        <String, Object?>{},
        {
          'language': 'xx',
          'title': 't',
          'pages': ['a'],
        },
        {'language': 'ar', 'title': 't', 'pages': <String>[]},
        {
          'language': 'ar',
          'title': 't',
          'pages': [1],
        },
        {
          'language': 'ar',
          'title': 'x' * 201,
          'pages': ['a'],
        },
        {
          'language': 'ar',
          'title': 't',
          'pages': ['x' * 3001],
        },
        {'language': 'ar', 'title': 't', 'pages': List.filled(25, 'a')},
      ]) {
        expect(StoryTranslation.tryParse(bad), isNull, reason: '$bad');
      }
      // A reviewed flag with no matching source is not a review.
      expect(
        StoryTranslation.tryParse({
          'language': 'ar',
          'title': 't',
          'pages': ['a'],
          'reviewed': true,
        })!.reviewed,
        isFalse,
      );
    });

    test('keeps one per language and at most three', () {
      Map<String, Object?> entry(String code) => {
        'language': code,
        'title': 't',
        'pages': ['a'],
      };
      final all = StoryTranslation.tryParseAll([
        entry('ar'),
        entry('ar'),
        entry('sv'),
        entry('so'),
        entry('en'),
        'junk',
      ]);
      expect(all.map((e) => e.language.code), ['ar', 'sv', 'so']);
      expect(StoryTranslation.tryParseAll('x'), isEmpty);
    });

    test('the fingerprint is stable, so a file reads the same anywhere', () {
      // Fixed here so the web build and every other build agree on it.
      expect(
        StoryTranslation.fingerprint('The moon garden', ['One.', 'Two.']),
        StoryTranslation.fingerprint(' The moon garden ', [' One.', 'Two. ']),
      );
      expect(
        StoryTranslation.fingerprint('The moon garden', ['One.', 'Two.']),
        '242c0f5c-2f77eb80-23',
        reason: 'changing the fingerprint un-reviews every stored translation',
      );
      expect(
        StoryTranslation.fingerprint('t', ['ab', 'c']),
        isNot(StoryTranslation.fingerprint('t', ['a', 'bc'])),
      );
    });

    test('editing the words needs a new review; saving the same does not', () {
      final story = _bilingual();
      final entry = story.content.translations.single;
      expect(story.content.translationReady(entry), isTrue);
      expect(
        entry.withTexts(pages: [' الصفحة الأولى. ', 'الصفحة الثانية.']),
        same(entry),
      );
      final edited = entry.withTexts(pages: ['غيرتها', 'الصفحة الثانية.']);
      expect(edited.reviewed, isFalse);
      expect(story.content.translationReady(edited), isFalse);
    });

    test('a missing page or title stops printing and is listed', () {
      final story = _bilingual();
      final entry = story.content.translations.single;
      final gap = StoryTranslation(
        language: entry.language,
        title: entry.title,
        pages: const ['الصفحة الأولى.', '  '],
        reviewed: true,
        reviewedSource: entry.reviewedSource,
      );
      expect(gap.missingPages(2), [1]);
      expect(story.content.translationReady(gap), isFalse);
      final untitled = StoryTranslation(
        language: entry.language,
        title: '',
        pages: entry.pages,
        reviewed: true,
        reviewedSource: entry.reviewedSource,
      );
      expect(story.content.translationReady(untitled), isFalse);
      expect(StoryTranslation.blank(AppLanguage.arabic, 3).missingPages(3), [
        0,
        1,
        2,
      ]);
    });
  });

  group('a book with a translation', () {
    test('a book saved before translations loads and stores none', () {
      final plain = book(profileId: 'miko', pageCount: 2);
      expect(plain.toJson()['content'] as Map, isNot(contains('translations')));
      expect(StoryBook.fromJson(plain.toJson()).content.translations, isEmpty);
      expect(plain.content.printableTranslations, isEmpty);
    });

    test('is one per language, never the book\'s own, and fits its pages', () {
      final story = _bilingual();
      final other = StoryTranslation.blank(AppLanguage.swedish, 2);
      expect(
        story
            .withTranslation(other)
            .content
            .translations
            .map((e) => e.language),
        [AppLanguage.arabic, AppLanguage.swedish],
      );
      final replaced = story.withTranslation(
        story.content.translations.single.withTexts(title: 'جديد'),
      );
      expect(replaced.content.translations.single.title, 'جديد');
      expect(
        () => story.withTranslation(
          StoryTranslation.blank(AppLanguage.english, 2),
        ),
        throwsArgumentError,
      );
      expect(
        () => story.withTranslation(
          StoryTranslation.blank(AppLanguage.somali, 3),
        ),
        throwsArgumentError,
      );
      expect(
        story.withoutTranslation(AppLanguage.arabic).content.translations,
        isEmpty,
      );
    });

    test('keeps it through storage, edits, versions and re-homing', () {
      final story = _bilingual();
      final restored = StoryBook.fromJson(
        jsonDecode(jsonEncode(story.toJson())) as Map<String, Object?>,
      );
      expect(restored.content.translations.single.title, 'حديقة القمر');
      expect(restored.content.printableTranslations, hasLength(1));
      expect(
        restored.content.withProfileId('abbas').translations,
        hasLength(1),
      );
      expect(
        restored.content.withProfileId('abbas').printableTranslations,
        hasLength(1),
      );
      expect(
        restored.withPictureConfirmed(0).content.translations,
        hasLength(1),
      );
      expect(
        restored.withPictureConfirmed(0).content.printableTranslations,
        hasLength(1),
      );
      expect(
        restored
            .withReviewStatus(StoryReviewStatus.approved)
            .content
            .translations,
        hasLength(1),
      );
      expect(restored.withFavorite(true).content.translations, hasLength(1));
      final edited = restored.withEditedText(
        title: restored.content.title,
        pageTexts: [..._words(restored).take(1), 'A changed ending.'],
        now: DateTime.utc(2026),
      );
      expect(edited.content.translations, hasLength(1));
      final earlier = edited.viewingRevision(0);
      expect(earlier.content.translations, hasLength(1));
    });

    test('changing the original title or words counts as not reviewed', () {
      final story = _bilingual();
      final now = DateTime.utc(2026);
      final newWords = story.withEditedText(
        title: story.content.title,
        pageTexts: [..._words(story).take(1), 'A different ending.'],
        now: now,
      );
      expect(newWords.content.printableTranslations, isEmpty);
      expect(newWords.content.translations, hasLength(1));
      final newTitle = story.withEditedText(
        title: 'Another title',
        pageTexts: _words(story),
        now: now,
      );
      expect(newTitle.content.printableTranslations, isEmpty);
      // Restoring the first version puts the reviewed words back.
      expect(
        newWords
            .withRestoredRevision(0, now: now)
            .content
            .printableTranslations,
        hasLength(1),
      );
      // An edit that only changes spaces is not a change.
      final spaces = story.withEditedText(
        title: story.content.title,
        pageTexts: [for (final text in _words(story)) ' $text '],
        now: now,
      );
      expect(spaces.content.printableTranslations, hasLength(1));
    });

    test(
      'survives a backup, a story file and an import under a new picture identity',
      () async {
        final story = _bilingual();
        final state = AppState.validated(
          locale: const Locale('en'),
          profiles: [child()],
          stories: [story],
          activeProfileId: 'miko',
        );
        final backup = BackupBundleCodec();
        final opened = await backup.decode(
          await backup.encode(
            BackupBundle(state: state),
            'family-safe-password',
          ),
          'family-safe-password',
        );
        expect(
          opened.state.stories.single.content.printableTranslations,
          hasLength(1),
        );

        final file = StoryShareCodec();
        final shared = await file.decode(
          await file.encode(
            SharedStory(story: story, heroName: 'Miko'),
            'family-safe-password',
          ),
          'family-safe-password',
        );
        final imported = shared.storyForProfile('abbas');
        expect(imported.content.request.profileId, 'abbas');
        expect(imported.content.printableTranslations, hasLength(1));
        expect(imported.content.translations.single.pages, [
          'الصفحة الأولى.',
          'الصفحة الثانية.',
        ]);

        final remapped = remapStoryPictures(imported).story;
        expect(remapped.content.printableTranslations, hasLength(1));
      },
    );

    test('a stored, unreviewed translation never prints', () {
      final story = _bilingual(reviewed: false);
      expect(story.content.translations, hasLength(1));
      expect(story.content.printableTranslations, isEmpty);
    });
  });
}
