import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/export/story_pdf_booklet.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Every layout, paper and text size, with the real renderer and real fonts.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const everything = StoryPdfOptions(
    reflectionQuestions: true,
    activityPage: true,
    certificate: true,
    dedication: 'For a brave reader, with love.',
  );

  group('every layout builds every part on every paper', () {
    for (final language in <AppLanguage>[
      AppLanguage.english,
      AppLanguage.arabic,
    ]) {
      for (final layout in PdfLayoutStyle.values) {
        for (final paper in PdfPaper.values) {
          test('${layout.name} on ${paper.name} in ${language.code}', () async {
            final story = _story(language, pictures: true);
            final bytes = await StoryPdfService().build(
              story,
              illustrationBytesById: _pictures(story),
              coverPhotoBase64: base64Encode(_picture(300, 300)),
              kingdomSymbol: KingdomSymbol.sparkles,
              options: everything.copyWith(
                layout: layout,
                paper: paper,
                includeCoverPhoto: true,
              ),
            );

            expect(ascii.decode(bytes.take(4).toList()), '%PDF');
            // Cover, dedication, three story pages, three optional sheets and
            // the back cover; a longer story page may add a continuation.
            expect(_pageCount(bytes), greaterThanOrEqualTo(9));
          });
        }
      }
    }
  });

  test(
    'upright papers make upright pages and square ones square pages',
    () async {
      final story = _story(AppLanguage.english, pictures: false);

      for (final (paper, width, height) in <(PdfPaper, double, double)>[
        (PdfPaper.a4, 595.3, 841.9),
        (PdfPaper.a5, 419.5, 595.3),
        (PdfPaper.square, 595.3, 595.3),
      ]) {
        final bytes = await StoryPdfService().build(
          story,
          options: StoryPdfOptions(
            layout: PdfLayoutStyle.bedtime,
            paper: paper,
          ),
        );
        for (final size in _pageSizes(bytes)) {
          expect(size.$1, closeTo(width, 0.6), reason: paper.name);
          expect(size.$2, closeTo(height, 0.6), reason: paper.name);
        }
      }
    },
  );

  test('landscape spread prints sideways story pages', () async {
    final story = _story(AppLanguage.english, pictures: true);

    final bytes = await StoryPdfService().build(
      story,
      illustrationBytesById: _pictures(story),
      options: const StoryPdfOptions(layout: PdfLayoutStyle.landscapeSpread),
    );

    expect(_pageSizes(bytes).where((s) => s.$1 > s.$2), isNotEmpty);
  });

  test('a square picture leaves the classic page room for its words', () async {
    final story = _story(AppLanguage.english, pictures: true);
    final square = <String, Uint8List>{
      for (final id in BridgeStoryProvenance.illustrationIdsOf(story))
        id: _picture(320, 320),
    };
    final pages = <int>[];
    for (final sentences in <int>[1, 20]) {
      final bytes = await StoryPdfService().build(
        _withText(story, List.filled(sentences, 'The hero sang.').join(' ')),
        illustrationBytesById: square,
      );
      pages.add(_pageCount(bytes));
    }

    // The words of a middling page used to slide on to a sheet of their own.
    expect(pages.last, pages.first);
  });

  test('long prose goes on to more pages instead of being cut off', () async {
    final story = _story(AppLanguage.english, pictures: false);
    final long = _withText(
      story,
      List.filled(200, 'The hero walked on.').join(' '),
    );
    for (final layout in PdfLayoutStyle.values) {
      if (layout == PdfLayoutStyle.classic) continue;
      final short = await StoryPdfService().build(
        story,
        options: StoryPdfOptions(layout: layout, textSize: PdfTextSize.large),
      );
      final more = await StoryPdfService().build(
        long,
        options: StoryPdfOptions(layout: layout, textSize: PdfTextSize.large),
      );

      expect(
        _pageCount(more),
        greaterThan(_pageCount(short)),
        reason: layout.name,
      );
    }
  });

  test(
    'larger type makes a long page flow further than smaller type',
    () async {
      final story = _withText(
        _story(AppLanguage.english, pictures: false),
        List.filled(40, 'The hero walked on.').join(' '),
      );
      Future<int> pages(PdfTextSize size) async => _pageCount(
        await StoryPdfService().build(
          story,
          options: StoryPdfOptions(
            layout: PdfLayoutStyle.lowInk,
            textSize: size,
          ),
        ),
      );

      expect(
        await pages(PdfTextSize.large),
        greaterThanOrEqualTo(await pages(PdfTextSize.small)),
      );
    },
  );

  group('booklet', () {
    for (final language in <AppLanguage>[
      AppLanguage.english,
      AppLanguage.arabic,
    ]) {
      test(
        'sets two pages to a sheet, padded to whole sheets, in ${language.code}',
        () async {
          final story = _story(language, pictures: true);
          final bytes = await StoryPdfService().build(
            story,
            illustrationBytesById: _pictures(story),
            options: const StoryPdfOptions(booklet: true, paper: PdfPaper.a5),
          );

          // Cover, dedication, three pages and back cover: six, padded to eight
          // pages, four faces.
          expect(_pageCount(bytes), BookletPlan(6, rtl: false).faces.length);
          for (final size in _pageSizes(bytes)) {
            expect(size.$1, closeTo(419.5 * 2, 1.2));
            expect(size.$2, closeTo(595.3, 0.6));
          }
        },
      );
    }

    test('is ignored for sideways pages', () async {
      final story = _story(AppLanguage.english, pictures: false);
      final bytes = await StoryPdfService().build(
        story,
        options: const StoryPdfOptions(
          booklet: true,
          layout: PdfLayoutStyle.landscapeSpread,
        ),
      );

      expect(_pageCount(bytes), greaterThanOrEqualTo(5));
    });
  });

  group('smaller file', () {
    test('really is smaller, and the pictures still print', () async {
      final story = _story(AppLanguage.english, pictures: true);
      final big = _pictures(story, size: 1500);

      final best = await StoryPdfService().build(
        story,
        illustrationBytesById: big,
        options: const StoryPdfOptions(layout: PdfLayoutStyle.fullArt),
      );
      final smaller = await StoryPdfService().build(
        story,
        illustrationBytesById: big,
        options: const StoryPdfOptions(
          layout: PdfLayoutStyle.fullArt,
          fileQuality: PdfFileQuality.smallerFile,
        ),
      );

      expect(smaller.length, lessThan(best.length ~/ 2));
      expect(_pageCount(smaller), _pageCount(best));
    });

    test('also shrinks the classic book', () async {
      final story = _story(AppLanguage.english, pictures: true);
      final big = _pictures(story, size: 1500);

      final best = await StoryPdfService().build(
        story,
        illustrationBytesById: big,
      );
      final smaller = await StoryPdfService().build(
        story,
        illustrationBytesById: big,
        options: const StoryPdfOptions(fileQuality: PdfFileQuality.smallerFile),
      );

      expect(smaller.length, lessThan(best.length ~/ 2));
    });

    test(
      'a damaged picture is reported as unreadable exactly as before',
      () async {
        final story = _story(AppLanguage.english, pictures: true);
        final pictures = _pictures(story)
          ..['illustration-2'] = Uint8List.fromList(
            List<int>.generate(300, (i) => i % 251),
          );

        for (final quality in PdfFileQuality.values) {
          final built = await StoryPdfService().buildWithGaps(
            story,
            illustrationBytesById: pictures,
            options: StoryPdfOptions(
              layout: PdfLayoutStyle.bedtime,
              fileQuality: quality,
            ),
          );

          expect(built.gaps, hasLength(1), reason: quality.name);
          expect(built.gaps.single.pageNumber, 2);
          expect(built.gaps.single.reason, PdfPictureGapReason.unreadable);
        }
      },
    );

    test(
      'an unreadable cover photo still falls back to the plain cover',
      () async {
        final story = _story(AppLanguage.english, pictures: false);

        final bytes = await StoryPdfService().build(
          story,
          coverPhotoBase64: 'not-base64-at-all',
          options: const StoryPdfOptions(
            layout: PdfLayoutStyle.lowInk,
            fileQuality: PdfFileQuality.smallerFile,
          ),
        );

        expect(ascii.decode(bytes.take(4).toList()), '%PDF');
      },
    );
  });
}

/// A drawn-looking picture of [size] pixels square, noisy so it compresses badly.
Uint8List _picture(int width, int height) {
  final image = img.Image(width: width, height: height, numChannels: 3);
  var seed = 11;
  for (final pixel in image) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    pixel
      ..r = 120 + ((seed >> 3) & 63)
      ..g = 100 + ((seed >> 11) & 90)
      ..b = 150 + ((seed >> 19) & 60);
  }
  return Uint8List.fromList(img.encodePng(image));
}

Map<String, Uint8List> _pictures(StoryBook story, {int size = 320}) {
  return <String, Uint8List>{
    for (final id in BridgeStoryProvenance.illustrationIdsOf(story))
      id: _picture(size, size * 3 ~/ 4),
  };
}

StoryBook _withText(StoryBook story, String text) {
  return StoryBook(
    id: story.id,
    createdAt: story.createdAt,
    content: StoryContent(
      title: story.content.title,
      request: story.content.request,
      pages: <StoryPage>[
        for (final page in story.content.pages)
          StoryPage(
            number: page.number,
            text: text,
            sceneDescription: page.sceneDescription,
          ),
      ],
    ),
  );
}

StoryBook _story(AppLanguage language, {required bool pictures}) {
  final arabic = language == AppLanguage.arabic;
  return StoryBook(
    id: 'story-${language.code}',
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: arabic ? 'ميكو بطل النجوم' : 'Miko Hero',
      request: StoryRequest(
        hero: const StoryHero(
          profileId: 'profile-miko',
          name: 'Miko',
          gender: ChildGender.boy,
        ),
        prompt: StoryPrompt(
          theme: 'Stars',
          moral: arabic
              ? 'مشاركة ضوء صغير تجعله أكبر.'
              : 'Sharing a small light makes it bigger.',
          preferences: const ChildStoryPreferences(),
        ),
        presentation: StoryPresentation(
          language: language,
          length: StoryLength.short,
          style: IllustrationStyle.pictureBook,
        ),
      ),
      pages: <StoryPage>[
        for (var n = 1; n <= 3; n++)
          StoryPage(
            number: n,
            text: arabic
                ? 'وجد ميكو تنيناً لطيفاً وساعد أصدقاءه بشجاعة في الليل.'
                : 'Miko found a kind dragon and helped his friends.',
            sceneDescription: pictures
                ? BridgeStoryProvenance(
                    scene: 'Scene $n',
                    storyId: 'bridge-story-1',
                    illustrationId: 'illustration-$n',
                  ).toSceneDescription()
                : 'A kind hero',
          ),
      ],
    ),
  );
}

int _pageCount(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  final counts = RegExp(
    r'/Type\s*/Pages[^>]*?/Count\s+(\d+)',
  ).allMatches(raw).map((match) => int.parse(match.group(1)!)).toList();
  return counts.reduce((a, b) => a > b ? a : b);
}

/// The width and height of every page, from the page boxes the renderer writes.
List<(double, double)> _pageSizes(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  return <(double, double)>[
    for (final match in RegExp(
      r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
    ).allMatches(raw))
      (double.parse(match.group(1)!), double.parse(match.group(2)!)),
  ];
}
