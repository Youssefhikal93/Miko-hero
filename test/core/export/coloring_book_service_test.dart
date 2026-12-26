import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/coloring_book_service.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';

Uint8List _png(int Function(int x, int y) paint) {
  final image = img.Image(width: 300, height: 300);
  for (var y = 0; y < 300; y++) {
    for (var x = 0; x < 300; x++) {
      final v = paint(x, y);
      image.setPixelRgb(x, y, v, v, v);
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

final _drawn = _png(
  (x, y) => (x - 150) * (x - 150) + (y - 150) * (y - 150) < 80 * 80 ? 40 : 220,
);
final _blank = _png((x, y) => 255);

StoryPage _page(int number, String? id) => StoryPage(
  number: number,
  text: 'Miko waved at the moon, page $number.',
  sceneDescription: id == null
      ? 'A kind hero'
      : BridgeStoryProvenance(
          scene: 'A kind hero',
          storyId: 'story-1',
          illustrationId: id,
        ).toSceneDescription(),
);

StoryBook _story(List<StoryPage> pages, {AppLanguage? language}) => StoryBook(
  id: 'story-1',
  createdAt: DateTime.utc(2026, 8, 18),
  content: StoryContent(
    title: 'Miko Hero',
    request: StoryRequest(
      hero: const StoryHero(
        profileId: 'profile-miko',
        name: 'Miko',
        gender: ChildGender.boy,
      ),
      prompt: StoryPrompt(
        theme: 'Stars',
        moral: 'Sharing a small light makes it bigger.',
        preferences: const ChildStoryPreferences(),
      ),
      presentation: StoryPresentation(
        language: language ?? AppLanguage.english,
        length: StoryLength.short,
        style: IllustrationStyle.pictureBook,
      ),
    ),
    pages: pages,
  ),
);

int _pageCount(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  final counts = RegExp(
    r'/Type\s*/Pages[^>]*?/Count\s+(\d+)',
  ).allMatches(raw).map((m) => int.parse(m.group(1)!)).toList();
  return counts.reduce((a, b) => a > b ? a : b);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a cover and one sheet per page, with every gap named', () async {
    final story = _story(<StoryPage>[
      _page(1, 'a'),
      _page(2, 'missing'),
      _page(3, 'blank'),
      _page(4, 'broken'),
      _page(5, null),
    ]);

    final built = await ColoringBookService().build(
      story,
      illustrationBytesById: <String, Uint8List>{
        'a': _drawn,
        'blank': _blank,
        'broken': Uint8List.fromList(<int>[1, 2, 3, 4]),
      },
    );

    expect(latin1.decode(built.bytes.take(4).toList()), '%PDF');
    expect(_pageCount(built.bytes), 6);
    expect(
      <int, PdfPictureGapReason>{
        for (final gap in built.gaps) gap.pageNumber: gap.reason,
      },
      <int, PdfPictureGapReason>{
        2: PdfPictureGapReason.missing,
        3: PdfPictureGapReason.blank,
        4: PdfPictureGapReason.unreadable,
        5: PdfPictureGapReason.missing,
      },
    );
  });

  test('a complete book reports no gaps, with or without captions', () async {
    final story = _story(<StoryPage>[_page(1, 'a'), _page(2, 'a')]);
    final service = ColoringBookService();
    final withWords = await service.build(
      story,
      illustrationBytesById: <String, Uint8List>{'a': _drawn},
    );
    final without = await service.build(
      story,
      illustrationBytesById: <String, Uint8List>{'a': _drawn},
      captions: false,
    );

    expect(withWords.gaps, isEmpty);
    expect(without.gaps, isEmpty);
    expect(_pageCount(withWords.bytes), 3);
    expect(_pageCount(without.bytes), 3);
  });

  test('every script prints', () async {
    for (final language in AppLanguage.values) {
      final built = await ColoringBookService().build(
        _story(<StoryPage>[_page(1, 'a')], language: language),
        illustrationBytesById: <String, Uint8List>{'a': _drawn},
      );
      expect(_pageCount(built.bytes), 2, reason: language.code);
    }
  });

  test('progress runs through the whole book and ends complete', () async {
    final seen = <double>[];
    await ColoringBookService().build(
      _story(<StoryPage>[_page(1, 'a'), _page(2, 'a')]),
      illustrationBytesById: <String, Uint8List>{'a': _drawn},
      onProgress: (page, total, fraction) => seen.add(fraction),
    );
    expect(seen.last, closeTo(1, 1e-9));
    expect(seen, orderedEquals(<double>[...seen]..sort()));
  });

  test('cancelling stops the build', () async {
    final token = LineArtToken();
    final future = ColoringBookService().build(
      _story(<StoryPage>[_page(1, 'a'), _page(2, 'a')]),
      illustrationBytesById: <String, Uint8List>{'a': _drawn},
      token: token,
      yieldToEventLoop: () async => token.cancel(),
    );
    await expectLater(future, throwsA(isA<LineArtCancelled>()));
  });

  test('the stored pictures are left exactly as they were', () async {
    final copy = Uint8List.fromList(_drawn);
    final bytes = Uint8List.fromList(_drawn);
    await ColoringBookService().build(
      _story(<StoryPage>[_page(1, 'a')]),
      illustrationBytesById: <String, Uint8List>{'a': bytes},
    );
    expect(bytes, copy);
  });
}
