import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/story_pdf_layout.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/story_artwork.dart';

import '../../support/seeded_device.dart';

/// Cloud previews, local compatibility and unknown style recovery.
void main() {
  const evaluated = <IllustrationStyle>[
    IllustrationStyle.classicWatercolor,
    IllustrationStyle.paperCutout,
    IllustrationStyle.coloredPencil,
    IllustrationStyle.cozy3d,
    IllustrationStyle.scandinavian,
    IllustrationStyle.arabicStorybook,
  ];

  Map<String, Object?> presentation(Object style) => <String, Object?>{
    'language': 'en',
    'length': 'short',
    'style': style,
  };

  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'all nine styles have a bundled preview and a safe bridge mapping',
    () async {
      expect(IllustrationStyle.values, hasLength(9));
      for (final style in IllustrationStyle.values) {
        final data = await rootBundle.load(style.previewAsset);
        expect(
          ascii.decode(data.buffer.asUint8List(data.offsetInBytes + 8, 4)),
          'WEBP',
        );
      }
      expect(IllustrationStyle.bridgeStyles, <IllustrationStyle>[
        IllustrationStyle.pictureBook,
        IllustrationStyle.watercolor,
        IllustrationStyle.colorful3d,
      ]);
      for (final style in evaluated) {
        expect(IllustrationStyle.bridgeStyles, isNot(contains(style)));
        expect(style.forBridge, IllustrationStyle.pictureBook);
      }
      // The sample atlas holds one tile per offered style, at the enum index.
      for (final style in IllustrationStyle.bridgeStyles) {
        expect(style.index, lessThan(CoverAtlas.styles.columns));
        expect(style.forBridge, style);
      }
    },
  );

  test('every style survives storage, offered or not', () {
    for (final style in IllustrationStyle.values) {
      final restored = StoryPresentation.fromJson(
        StoryPresentation(
          language: AppLanguage.english,
          length: StoryLength.short,
          style: style,
        ).toJson(),
      );
      expect(restored.style, style);
    }
  });

  test('an unknown style name falls back to the picture book', () {
    for (final name in <String>[
      'hologram',
      '',
      'PictureBook',
      'paper_cutout',
    ]) {
      expect(
        StoryPresentation.fromJson(presentation(name)).style,
        IllustrationStyle.pictureBook,
        reason: name,
      );
    }
    expect(IllustrationStyle.tryName('hologram'), isNull);
    expect(IllustrationStyle.fromName(null), IllustrationStyle.pictureBook);
    expect(IllustrationStyle.fromName(7), IllustrationStyle.pictureBook);
    // A style that is not text at all is still a damaged file.
    expect(
      () => StoryPresentation.fromJson(presentation(3)),
      throwsFormatException,
    );
  });

  test('a stored book with a style from another build still opens', () {
    final saved =
        (jsonDecode(
              jsonEncode(
                book(
                  profileId: 'miko',
                  id: 'future',
                  style: IllustrationStyle.paperCutout,
                ).toJson(),
              ),
            )
            as Map<String, Object?>);
    final request =
        (saved['content'] as Map<String, Object?>)['request']
            as Map<String, Object?>;
    (request['presentation'] as Map<String, Object?>)['style'] = 'futureLook';

    final restored = StoryBook.fromJson(saved);

    expect(
      restored.content.request.presentation.style,
      IllustrationStyle.pictureBook,
    );
  });

  test('each look has a name in every interface language, all different', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final t = lookupAppLocalizations(locale);
      final names = <String>[
        t.pictureBookStyle,
        t.watercolorStyle,
        t.threeDStyle,
        t.classicWatercolorStyle,
        t.paperCutoutStyle,
        t.coloredPencilStyle,
        t.cozy3dStyle,
        t.scandinavianStyle,
        t.arabicStorybookStyle,
      ];
      expect(names.every((name) => name.trim().isNotEmpty), isTrue);
      expect(names.toSet(), hasLength(names.length), reason: '$locale');
    }
  });

  test('every style has its own print palette and gradient', () {
    final inks = IllustrationStyle.values
        .map((style) => StoryPdfPalette.forStyle(style).accent.toHex())
        .toSet();
    expect(inks, hasLength(IllustrationStyle.values.length));
    for (final style in IllustrationStyle.values) {
      expect(
        StoryArtwork.placeholderColors(style, ChildGender.girl),
        isNotEmpty,
      );
    }
  });

  test(
    'a book in a Cloudflare-only style never reaches for a missing sample',
    () {
      for (final style in evaluated) {
        final art = StoryArtwork.placeholderArtOf(
          book(profileId: 'miko', id: 'b', style: style),
        );
        expect(art.atlas, CoverAtlas.adventures, reason: style.name);
      }
    },
  );
}
