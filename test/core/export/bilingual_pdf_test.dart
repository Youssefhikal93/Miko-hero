import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_translation.dart';

/// Two-language export: fictional text only, real fonts, real renderer.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const arabic = <String>[
    'وجدت مليكة فانوسا صغيرا تحت شجرة التين، وكان يضيء بلطف.',
    'مشت مع الفانوس إلى السوق وساعدت جدتها في حمل السلة.',
    'ابتسم الجميع، وعادت مليكة إلى البيت وهي سعيدة.',
  ];
  const english = <String>[
    'Malika found a small lantern under the fig tree, and it glowed softly.',
    'She walked to the market with the lantern and helped her grandmother carry the basket.',
    'Everyone smiled, and Malika went home happy.',
  ];

  test('Arabic with English: one picture, both languages, every page', () async {
    final story = _bilingual(
      original: AppLanguage.arabic,
      originalPages: arabic,
      second: AppLanguage.english,
      secondTitle: 'Malika and the Lantern',
      secondPages: english,
      pictures: true,
    );
    final result = await _service().buildWithGaps(
      story,
      illustrationBytesById: _pictures(3),
      options: const StoryPdfOptions(secondLanguage: AppLanguage.english),
    );
    expect(_head(result.bytes), '%PDF');
    expect(result.gaps, isEmpty);
    // A cover, a dedication, one sheet for each of three short pages, a back cover.
    expect(_pageCount(result.bytes), 6);
    await _keep('arabic_english', result.bytes);
  });

  test('two languages always print the A4 book, whatever was picked', () async {
    final story = _bilingual(
      original: AppLanguage.english,
      originalPages: english,
      second: AppLanguage.arabic,
      secondTitle: 'مليكة والفانوس',
      secondPages: arabic,
      pictures: true,
    );
    const plain = StoryPdfOptions(secondLanguage: AppLanguage.arabic);
    final picked = plain.copyWith(
      layout: PdfLayoutStyle.fullArt,
      paper: PdfPaper.a5,
      booklet: true,
    );
    expect(picked.printsBooklet, isFalse);
    final bytes = <Uint8List>[
      for (final options in <StoryPdfOptions>[plain, picked])
        await _service().build(
          story,
          illustrationBytesById: _pictures(3),
          options: options,
        ),
    ];
    expect(_pageCount(bytes.last), _pageCount(bytes.first));
    expect(latin1.decode(bytes.last, allowInvalid: true), contains('595.27'));
  });

  test(
    'English with Arabic prints the Arabic face for the second title',
    () async {
      final story = _bilingual(
        original: AppLanguage.english,
        originalPages: english,
        second: AppLanguage.arabic,
        secondTitle: 'مليكة والفانوس',
        secondPages: arabic,
        pictures: true,
      );
      final both = await _service().build(
        story,
        illustrationBytesById: _pictures(3),
        options: const StoryPdfOptions(secondLanguage: AppLanguage.arabic),
      );
      final one = await _service().build(
        story,
        illustrationBytesById: _pictures(3),
      );
      expect(_pageCount(both), _pageCount(one));
      expect(latin1.decode(both, allowInvalid: true), contains('Amiri'));
      expect(latin1.decode(one, allowInvalid: true), isNot(contains('Amiri')));
      await _keep('english_arabic', both);
    },
  );

  test('paragraphs of unequal length never push words off the page', () async {
    final longArabic = List.filled(40, arabic[0]).join(' ');
    final longEnglish = List.filled(40, english[1]).join(' ');
    final story = _bilingual(
      original: AppLanguage.arabic,
      originalPages: <String>[
        'صفحة قصيرة.',
        longArabic.substring(0, 1900),
        arabic[2],
      ],
      second: AppLanguage.english,
      secondTitle: 'Malika and the Lantern',
      secondPages: <String>[
        longEnglish.substring(0, 1900),
        'Short.',
        english[2],
      ],
      pictures: true,
    );
    final result = await _service().buildWithGaps(
      story,
      illustrationBytesById: _pictures(3),
      options: const StoryPdfOptions(secondLanguage: AppLanguage.english),
    );
    expect(_head(result.bytes), '%PDF');
    // The long pages continue on further sheets instead of overflowing.
    expect(_pageCount(result.bytes), greaterThan(6));
    await _keep('unequal', result.bytes);
  });

  test(
    'the fullest pages the app keeps still export, with and without pictures',
    () async {
      final full = 'مليكة ' * 400;
      final fullEnglish = 'Malika ' * 300;
      for (final pictures in <bool>[true, false]) {
        final story = _bilingual(
          original: AppLanguage.arabic,
          originalPages: <String>[
            full.substring(0, 2000),
            full.substring(0, 2000),
            'قصيرة.',
          ],
          second: AppLanguage.english,
          secondTitle: 'T' * 120,
          secondPages: <String>[
            fullEnglish.substring(0, 2000),
            fullEnglish.substring(0, 2000),
            'Short.',
          ],
          pictures: pictures,
          title: 'ع' * 120,
        );
        final bytes = await _service().build(
          story,
          illustrationBytesById: pictures ? _pictures(3) : const {},
          options: const StoryPdfOptions(secondLanguage: AppLanguage.english),
        );
        expect(_head(bytes), '%PDF');
      }
    },
  );

  test(
    'a translation that is not reviewed, complete and current is refused',
    () async {
      const options = StoryPdfOptions(secondLanguage: AppLanguage.english);
      final ready = _bilingual(
        original: AppLanguage.arabic,
        originalPages: arabic,
        second: AppLanguage.english,
        secondTitle: 'Malika and the Lantern',
        secondPages: english,
      );
      expect(await _service().build(ready, options: options), isNotEmpty);
      final entry = ready.content.translations.single;
      final unreviewed = ready.withTranslation(
        entry.withTexts(pages: [english[0], english[1], 'Changed.']),
      );
      final gap = ready.withTranslation(
        StoryTranslation(
          language: AppLanguage.english,
          title: entry.title,
          pages: [english[0], '', english[2]],
          reviewed: true,
          reviewedSource: entry.reviewedSource,
        ),
      );
      final originalChanged = ready.withEditedText(
        title: ready.content.title,
        pageTexts: [arabic[0], arabic[1], 'تغيّر.'],
        now: DateTime.utc(2026),
      );
      final other = ready.withoutTranslation(AppLanguage.english);
      for (final story in [unreviewed, gap, originalChanged, other]) {
        expect(_service().build(story, options: options), throwsStateError);
      }
    },
  );

  test(
    'the one-language PDF is the same file whether or not a translation is stored',
    () async {
      final plain = _bilingual(
        original: AppLanguage.arabic,
        originalPages: arabic,
        second: AppLanguage.english,
        secondTitle: 'Malika and the Lantern',
        secondPages: english,
        pictures: true,
      );
      final without = plain.withoutTranslation(AppLanguage.english);
      for (final options in <StoryPdfOptions>[
        const StoryPdfOptions(),
        const StoryPdfOptions(dedication: 'For Malika', certificate: true),
      ]) {
        final a = await _service().build(
          plain,
          illustrationBytesById: _pictures(3),
          options: options,
        );
        final b = await _service().build(
          without,
          illustrationBytesById: _pictures(3),
          options: options,
        );
        expect(_normal(a), _normal(b));
      }
    },
  );

  test('the choice is part of the options and can be cleared', () {
    const base = StoryPdfOptions();
    final chosen = base.copyWith(secondLanguage: AppLanguage.arabic);
    expect(chosen.secondLanguage, AppLanguage.arabic);
    expect(chosen, isNot(base));
    expect(chosen.copyWith(showDate: false).secondLanguage, AppLanguage.arabic);
    expect(chosen.copyWith(clearSecondLanguage: true), base);
    expect(chosen.hashCode, isNot(base.hashCode));
  });
}

PdfService _service() => PdfService();

typedef PdfService = StoryPdfService;

/// A reviewed [second] translation on a book written in [original].
StoryBook _bilingual({
  required AppLanguage original,
  required List<String> originalPages,
  required AppLanguage second,
  required String secondTitle,
  required List<String> secondPages,
  bool pictures = false,
  String? title,
}) {
  final heading =
      title ??
      (original == AppLanguage.arabic
          ? 'مليكة والفانوس'
          : 'Malika and the Lantern');
  final plain = StoryBook(
    id: 'story-bilingual',
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: heading,
      request: StoryRequest(
        hero: const StoryHero(
          profileId: 'p',
          name: 'Malika',
          gender: ChildGender.girl,
        ),
        prompt: const StoryPrompt(
          theme: 'lanterns',
          moral: 'kindness',
          preferences: ChildStoryPreferences(),
        ),
        presentation: StoryPresentation(
          language: original,
          length: StoryLength.short,
          style: IllustrationStyle.watercolor,
        ),
      ),
      pages: <StoryPage>[
        for (final (i, text) in originalPages.indexed)
          StoryPage(
            number: i + 1,
            text: text,
            sceneDescription: pictures
                ? BridgeStoryProvenance(
                    scene: 'A lantern',
                    storyId: 'story-bilingual',
                    illustrationId: 'pic-$i',
                  ).toSceneDescription()
                : 'A lantern',
          ),
      ],
    ),
  );
  return plain.withTranslation(
    StoryTranslation(
      language: second,
      title: secondTitle,
      pages: secondPages,
    ).reviewedAgainst(heading, originalPages),
  );
}

/// Fictional pictures: a soft gradient with a lantern-coloured disc.
Map<String, Uint8List> _pictures(int count) => <String, Uint8List>{
  for (var i = 0; i < count; i++) 'pic-$i': _png(480, 480, i),
};

/// Writes a small valid RGB PNG without any image package.
Uint8List _png(int width, int height, int seed) {
  final raw = BytesBuilder();
  for (var y = 0; y < height; y++) {
    raw.addByte(0);
    for (var x = 0; x < width; x++) {
      final dx = x - width * (0.3 + 0.2 * seed);
      final dy = y - height * 0.45;
      final inside = dx * dx + dy * dy < 60 * 60;
      raw
        ..addByte(inside ? 250 : 120 + (y * 80 ~/ height))
        ..addByte(inside ? 200 : 160 + (x * 60 ~/ width))
        ..addByte(inside ? 90 : 220 - (y * 60 ~/ height));
    }
  }
  final out = BytesBuilder()..add(<int>[137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final body = <int>[...type.codeUnits, ...data];
    out
      ..add(_u32(data.length))
      ..add(body)
      ..add(_u32(_crc(body)));
  }

  chunk('IHDR', <int>[..._u32(width), ..._u32(height), 8, 2, 0, 0, 0]);
  chunk('IDAT', ZLibEncoder().convert(raw.toBytes()));
  chunk('IEND', const <int>[]);
  return out.toBytes();
}

List<int> _u32(int v) => <int>[
  v >> 24 & 255,
  v >> 16 & 255,
  v >> 8 & 255,
  v & 255,
];

int _crc(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var k = 0; k < 8; k++) {
      crc = (crc & 1) == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

/// Saves a sample when `PDF95_OUT` names a folder; otherwise does nothing.
Future<void> _keep(String name, Uint8List bytes) async {
  final folder = Platform.environment['PDF95_OUT'];
  if (folder == null) return;
  File('$folder/$name.pdf').writeAsBytesSync(bytes);
}

String _head(Uint8List bytes) => ascii.decode(bytes.take(4).toList());

/// The file with the only parts that change from one build to the next fixed.
String _normal(Uint8List bytes) => latin1
    .decode(bytes, allowInvalid: true)
    .replaceAll(RegExp(r'/CreationDate\(D:\d{14}Z\)'), '/CreationDate(X)')
    .replaceAll(RegExp(r'/ID\[<[0-9a-f]+><[0-9a-f]+>\]'), '/ID[X]');

int _pageCount(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  final counts = RegExp(
    r'/Type\s*/Pages[^>]*?/Count\s+(\d+)',
  ).allMatches(raw).map((match) => int.parse(match.group(1)!)).toList();
  return counts.reduce((a, b) => a > b ? a : b);
}
