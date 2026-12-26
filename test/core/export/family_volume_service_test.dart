import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/family_volume_service.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';

Uint8List _png() {
  final image = img.Image(width: 120, height: 90);
  for (var y = 0; y < 90; y++) {
    for (var x = 0; x < 120; x++) {
      image.setPixelRgb(x, y, 40 + x, 90 + y, 150);
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

StoryPage _page(int number, {String? id, String? text}) => StoryPage(
  number: number,
  text: text ?? 'Nora waved at the moon, page $number.',
  sceneDescription: id == null
      ? 'A kind hero'
      : BridgeStoryProvenance(
          scene: 'A kind hero',
          storyId: 'story',
          illustrationId: id,
        ).toSceneDescription(),
);

StoryBook _story(
  String id,
  List<StoryPage> pages, {
  AppLanguage language = AppLanguage.english,
  StoryReviewStatus status = StoryReviewStatus.approved,
}) => StoryBook(
  id: id,
  createdAt: DateTime.utc(2026, 8, 18),
  reviewStatus: status,
  content: StoryContent(
    title: 'Book $id',
    request: StoryRequest(
      hero: const StoryHero(
        profileId: 'profile-nora',
        name: 'Nora',
        gender: ChildGender.girl,
      ),
      prompt: StoryPrompt(
        theme: 'Stars',
        moral: 'Sharing a small light makes it bigger.',
        preferences: const ChildStoryPreferences(),
      ),
      presentation: StoryPresentation(
        language: language,
        length: StoryLength.short,
        style: IllustrationStyle.pictureBook,
      ),
    ),
    pages: pages,
  ),
);

int _sheets(Uint8List bytes) {
  final raw = latin1.decode(bytes, allowInvalid: true);
  return RegExp(r'/Type\s*/Pages[^>]*?/Count\s+(\d+)')
      .allMatches(raw)
      .map((m) => int.parse(m.group(1)!))
      .reduce((a, b) => a > b ? a : b);
}

Future<FamilyVolumeMaterial> _none(StoryBook story) async =>
    const FamilyVolumeMaterial();

final _longProse = List.filled(
  60,
  'The little star hummed a soft tune.',
).join(' ');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = FamilyVolumeService();

  test('mixed languages keep their own book and print contents that match '
      'the real pages', () async {
    final stories = <StoryBook>[
      _story('en', <StoryPage>[_page(1), _page(2)]),
      _story('ar', <StoryPage>[
        _page(1, text: 'ابتسمت نورة للقمر.'),
        _page(2, text: 'ثم عادت إلى البيت.'),
        _page(3, text: 'ونامت بسلام.'),
      ], language: AppLanguage.arabic),
      _story('sv', <StoryPage>[_page(1)], language: AppLanguage.swedish),
      _story('so', <StoryPage>[
        _page(1),
        _page(2),
      ], language: AppLanguage.somali),
    ];

    final volume = await service.build(
      stories,
      language: AppLanguage.english,
      materialFor: _none,
      options: const FamilyVolumeOptions(title: 'Our year', dedication: 'Love'),
    );

    expect(latin1.decode(volume.bytes.take(4).toList()), '%PDF');
    expect(volume.entries.map((e) => e.language), <AppLanguage>[
      AppLanguage.english,
      AppLanguage.arabic,
      AppLanguage.swedish,
      AppLanguage.somali,
    ]);
    // Cover, contents and dedication come first.
    expect(volume.entries.first.startPage, 4);
    for (var i = 1; i < volume.entries.length; i++) {
      expect(
        volume.entries[i].startPage,
        volume.entries[i - 1].startPage + volume.entries[i - 1].pageCount,
      );
    }
    final last = volume.entries.last;
    expect(last.startPage + last.pageCount - 1, volume.totalPages);
    expect(_sheets(volume.bytes), volume.totalPages);
    // Each section is exactly the single book without its dedication sheet.
    final single = StoryPdfService();
    for (final (i, story) in stories.indexed) {
      final alone = _sheets(await single.build(story));
      expect(volume.entries[i].pageCount, alone - 1, reason: story.id);
    }
  });

  test('a long book that flows over extra sheets is counted', () async {
    final long = _story('long', <StoryPage>[
      _page(1, text: _longProse),
      _page(2, text: _longProse),
    ]);
    final short = _story('short', <StoryPage>[_page(1)]);

    final volume = await service.build(
      <StoryBook>[long, short],
      language: AppLanguage.english,
      materialFor: _none,
    );

    final alone = _sheets(await StoryPdfService().build(long));
    expect(volume.entries[0].pageCount, alone - 1);
    expect(volume.entries[0].pageCount, greaterThan(2 + 2));
    expect(volume.entries[0].startPage, 3);
    expect(volume.entries[1].startPage, 3 + volume.entries[0].pageCount);
    expect(_sheets(volume.bytes), volume.totalPages);
  });

  test('missing and unreadable pictures are listed per book', () async {
    final a = _story('a', <StoryPage>[
      _page(1, id: 'ok'),
      _page(2, id: 'gone'),
    ]);
    final b = _story('b', <StoryPage>[_page(1, id: 'bad'), _page(2)]);

    final volume = await service.build(
      <StoryBook>[a, b],
      language: AppLanguage.english,
      materialFor: (story) async => FamilyVolumeMaterial(
        illustrations: <String, Uint8List>{
          'ok': _png(),
          if (story.id == 'b') 'bad': Uint8List.fromList(<int>[1, 2, 3]),
        },
      ),
    );

    expect(
      <(String?, int, PdfPictureGapReason)>[
        for (final g in volume.gaps) (g.bookTitle, g.pageNumber, g.reason),
      ],
      <(String?, int, PdfPictureGapReason)>[
        ('Book a', 2, PdfPictureGapReason.missing),
        ('Book b', 1, PdfPictureGapReason.unreadable),
      ],
    );
  });

  test('pictures are read one book at a time, in order', () async {
    final events = <String>[];
    final volume = await service.build(
      <StoryBook>[
        _story('1', <StoryPage>[_page(1)]),
        _story('2', <StoryPage>[_page(1)]),
      ],
      language: AppLanguage.english,
      materialFor: (story) async {
        events.add('read ${story.id}');
        return const FamilyVolumeMaterial();
      },
      onProgress: (book, total) => events.add('progress $book/$total'),
    );

    expect(events, <String>[
      'progress 1/2',
      'read 1',
      'progress 2/2',
      'read 2',
      'progress 2/2',
    ]);
    expect(volume.entries, hasLength(2));
  });

  test('cancelling part-way returns nothing and stops reading books', () async {
    final token = LineArtToken();
    final read = <String>[];
    await expectLater(
      service.build(
        <StoryBook>[
          _story('1', <StoryPage>[_page(1)]),
          _story('2', <StoryPage>[_page(1)]),
          _story('3', <StoryPage>[_page(1)]),
        ],
        language: AppLanguage.english,
        token: token,
        materialFor: (story) async {
          read.add(story.id);
          if (story.id == '1') token.cancel();
          return const FamilyVolumeMaterial();
        },
      ),
      throwsA(isA<FamilyVolumeCancelled>()),
    );
    expect(read, <String>['1']);
  });

  test('a stop asked for before the start does no work', () async {
    final token = LineArtToken()..cancel();
    var reads = 0;
    await expectLater(
      service.build(
        <StoryBook>[
          _story('1', <StoryPage>[_page(1)]),
        ],
        language: AppLanguage.english,
        token: token,
        materialFor: (story) async {
          reads++;
          return const FamilyVolumeMaterial();
        },
      ),
      throwsA(isA<FamilyVolumeCancelled>()),
    );
    expect(reads, 0);
  });

  test('an empty selection, a draft and oversize selections are refused', () {
    Future<void> refuse(List<StoryBook> stories, FamilyVolumeFailure reason) {
      return expectLater(
        service.build(
          stories,
          language: AppLanguage.english,
          materialFor: _none,
        ),
        throwsA(
          isA<FamilyVolumeException>().having(
            (e) => e.reason,
            'reason',
            reason,
          ),
        ),
      );
    }

    return Future.wait(<Future<void>>[
      refuse(<StoryBook>[], FamilyVolumeFailure.empty),
      refuse(<StoryBook>[
        _story('d', <StoryPage>[_page(1)], status: StoryReviewStatus.draft),
      ], FamilyVolumeFailure.notApproved),
      refuse(<StoryBook>[
        for (var i = 0; i <= maxVolumeBooks; i++)
          _story('$i', <StoryPage>[_page(1)]),
      ], FamilyVolumeFailure.tooManyBooks),
      refuse(<StoryBook>[
        _story('big', <StoryPage>[
          for (var i = 1; i <= maxVolumeStoryPages + 1; i++) _page(i),
        ]),
      ], FamilyVolumeFailure.tooManyStoryPages),
    ]);
  });

  test('one book makes a volume of a cover, contents, the book', () async {
    final volume = await service.build(
      <StoryBook>[
        _story('only', <StoryPage>[_page(1), _page(2)]),
      ],
      language: AppLanguage.arabic,
      materialFor: _none,
    );

    expect(volume.entries.single.startPage, 3);
    expect(volume.totalPages, 2 + volume.entries.single.pageCount);
    expect(_sheets(volume.bytes), volume.totalPages);
  });

  test('a hero photo is printed only when the parent switched it on', () async {
    final photo = base64Encode(_png());
    final stories = <StoryBook>[
      _story('p', <StoryPage>[_page(1)]),
    ];
    Future<int> size(bool on) async {
      final volume = await service.build(
        stories,
        language: AppLanguage.english,
        options: FamilyVolumeOptions(includeCoverPhotos: on),
        materialFor: (_) async => FamilyVolumeMaterial(coverPhotoBase64: photo),
      );
      return volume.bytes.length;
    }

    final off = await size(false);
    final none = (await service.build(
      stories,
      language: AppLanguage.english,
      materialFor: _none,
    )).bytes.length;
    expect(off, none);
    expect(await size(true), greaterThan(off));
  });

  test('the title and dedication are bounded', () {
    final options = FamilyVolumeOptions(
      title: ' \n${'x' * 200}\t',
      dedication: 'y' * 1000,
    );
    expect(options.printableTitle.runes.length, maxVolumeTitleLength);
    expect(options.printableTitle.contains('\n'), isFalse);
    expect(options.printableDedication.runes.length, lessThanOrEqualTo(240));
  });
}
