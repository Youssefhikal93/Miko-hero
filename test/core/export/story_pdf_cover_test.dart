import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_translation.dart';

const _latin =
    'The Extraordinarily Patient Lantern Maker of the Moonlit Harbour Village '
    'and the Very Long Night of Quiet Lanterns';
const _arabic =
    'مغامرة الأميرة الصغيرة الشجاعة في حديقة القمر السحرية والنجوم المتلألئة '
    'وليلة الفوانيس الهادئة الطويلة جدًا';

/// The printed cover: the drawn cover when there is one, else the first page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'a drawn cover is printed instead of the first page and is no gap',
    () async {
      final logo = (await rootBundle.load(
        'assets/brand/generated/brand_logo.png',
      )).buffer.asUint8List();
      final page = base64Decode(_pixel);
      final story = _story(
        AppLanguage.english,
        'Moon Garden',
        cover: 'cover-x',
      );
      final service = StoryPdfService();

      final withoutCover = await service.buildWithGaps(
        story,
        illustrationBytesById: <String, Uint8List>{'p0': page, 'p1': page},
      );
      final withCover = await service.buildWithGaps(
        story,
        illustrationBytesById: <String, Uint8List>{
          'p0': page,
          'p1': page,
          'cover-x': logo,
        },
      );

      expect(_pageCount(withCover.bytes), _pageCount(withoutCover.bytes));
      expect(withCover.bytes.length, greaterThan(withoutCover.bytes.length));
      expect(withCover.gaps, isEmpty);
      // A cover that never arrived is not a missing page picture either.
      expect(withoutCover.gaps, isEmpty);
    },
  );

  test('every layout prints the drawn cover', () async {
    final logo = (await rootBundle.load(
      'assets/brand/generated/brand_logo.png',
    )).buffer.asUint8List();
    final story = _story(AppLanguage.english, 'Moon Garden', cover: 'cover-x');
    for (final layout in PdfLayoutStyle.values) {
      final sizes = <int>[
        for (final cover in <Uint8List?>[null, logo])
          (await StoryPdfService().build(
            story,
            options: StoryPdfOptions(layout: layout),
            illustrationBytesById: <String, Uint8List>{'cover-x': ?cover},
          )).length,
      ];
      expect(sizes.last, greaterThan(sizes.first + 1000), reason: layout.name);
    }
  });

  test('every change to a book keeps its cover and its translations', () {
    final book = _story(AppLanguage.english, 'Moon Garden', cover: 'cover-x');
    final pages = book.content.pages.length;
    final full = book.withTranslation(
      StoryTranslation.blank(AppLanguage.arabic, pages),
    );
    for (final (name, changed) in <(String, StoryBook)>[
      ('translation', full),
      ('picture', full.withPictureConfirmed(0)),
      ('child', full.withProfileId('another')),
      ('cover', full.withCover('cover-y')),
      ('stored', StoryBook.fromJson(full.toJson())),
    ]) {
      expect(changed.content.translations, hasLength(1), reason: name);
      expect(
        changed.content.coverId,
        name == 'cover' ? 'cover-y' : 'cover-x',
        reason: name,
      );
    }
  });

  test('a cover that will not decode falls back to the first page', () async {
    final page = base64Decode(_pixel);
    final story = _story(AppLanguage.english, 'Moon Garden', cover: 'cover-x');
    final service = StoryPdfService();

    final broken = await service.build(
      story,
      illustrationBytesById: <String, Uint8List>{
        'p0': page,
        'p1': page,
        'cover-x': Uint8List.fromList(<int>[1, 2, 3, 4]),
      },
    );
    final absent = await service.build(
      story,
      illustrationBytesById: <String, Uint8List>{'p0': page, 'p1': page},
    );

    expect(ascii.decode(broken.take(4).toList()), '%PDF');
    expect(broken.length, absent.length);
  });

  for (final (language, title) in [
    (AppLanguage.english, _latin),
    (AppLanguage.arabic, _arabic),
    (AppLanguage.swedish, _latin),
    (AppLanguage.somali, _latin),
  ]) {
    test(
      'a very long ${language.code} title still fits the cover page',
      () async {
        final logo = (await rootBundle.load(
          'assets/brand/generated/brand_logo.png',
        )).buffer.asUint8List();
        final story = _story(language, title, cover: 'cover-x');

        final bytes = await StoryPdfService().build(
          story,
          coverPhotoBase64: _pixel,
          illustrationBytesById: <String, Uint8List>{'cover-x': logo},
        );

        // Cover, dedication, two pages, back cover: the cover never spills over.
        expect(_pageCount(bytes), 5);
      },
    );
  }
}

const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

int _pageCount(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  final counts = RegExp(
    r'/Type\s*/Pages[^>]*?/Count\s+(\d+)',
  ).allMatches(raw).map((match) => int.parse(match.group(1)!)).toList();
  if (counts.isNotEmpty) return counts.reduce((a, b) => a > b ? a : b);
  return RegExp(r'/Type\s*/Page[^s]').allMatches(raw).length;
}

StoryBook _story(AppLanguage language, String title, {required String cover}) {
  return StoryBook(
    id: 'story-moon',
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: title,
      coverId: cover,
      request: StoryRequest(
        hero: const StoryHero(
          profileId: 'miko',
          name: 'Miko',
          gender: ChildGender.girl,
        ),
        prompt: const StoryPrompt(
          theme: 'moon garden',
          moral: 'kindness',
          preferences: ChildStoryPreferences(),
        ),
        presentation: StoryPresentation(
          language: language,
          length: StoryLength.short,
          style: IllustrationStyle.watercolor,
        ),
      ),
      pages: <StoryPage>[
        for (var i = 0; i < 2; i++)
          StoryPage(
            number: i + 1,
            text: 'Miko waved at the moon.',
            sceneDescription: BridgeStoryProvenance(
              scene: 'A garden.',
              storyId: 'cloud-story-moon',
              illustrationId: 'p$i',
            ).toSceneDescription(),
          ),
      ],
    ),
  );
}
