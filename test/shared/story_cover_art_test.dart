import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/story_card.dart';

import '../support/seeded_device.dart';

const _latin =
    'The Extraordinarily Patient Lantern Maker of the Moonlit Harbour Village';
const _arabic =
    'مغامرة الأميرة الصغيرة الشجاعة في حديقة القمر السحرية والنجوم المتلألئة';

/// Where a book's cover comes from, and that its title stays readable on it.
void main() {
  final page = base64Decode(transparentPixelPhoto);
  final cover = base64Decode(
    // A different one-pixel PNG, so the two can be told apart.
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  testWidgets('the cover is the dedicated picture, then the first page', (
    tester,
  ) async {
    Future<void> pump(
      StoryBook story, {
      Uint8List? first,
      Uint8List? own,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            illustrationBytesProvider(
              'story-p0',
            ).overrideWith((ref) async => first),
            illustrationBytesProvider(
              'cover-x',
            ).overrideWith((ref) async => own),
          ],
          child: _app(
            const Locale('en'),
            1,
            StoryCard(
              story: story,
              variant: StoryCardVariant.small,
              actions: StoryCardActions(open: () {}),
            ),
            width: 200,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Image shown() => tester.widget<Image>(
      find.byKey(const ValueKey<String>('story-cover-image')),
    );

    await pump(
      _book('Moon', cover: 'cover-x'),
      first: page,
      own: cover,
    );
    expect((shown().image as MemoryImage).bytes, cover);
    // A drawn cover is a portrait: the tile aims at its face, not its middle.
    expect(shown().alignment, const Alignment(0, -0.5));

    await pump(_book('Moon', cover: 'cover-x'), first: page);
    expect((shown().image as MemoryImage).bytes, page);
    expect(shown().alignment, Alignment.center);

    await pump(_book('Moon', cover: null));
    expect(
      find.byKey(const ValueKey<String>('story-cover-image')),
      findsNothing,
    );
  });

  for (final (name, locale, title) in [
    ('Latin', const Locale('en'), _latin),
    ('Arabic', const Locale('ar'), _arabic),
  ]) {
    for (final (variant, width) in [
      (StoryCardVariant.large, 343.0),
      (StoryCardVariant.small, 165.0),
      (StoryCardVariant.compact, 105.0),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'a long $name title on a ${variant.name} card at text scale $scale '
          'does not overflow and stays readable',
          (tester) async {
            tester.view
              ..physicalSize = const Size(375, 900)
              ..devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  illustrationBytesProvider(
                    'cover-x',
                  ).overrideWith((ref) async => cover as dynamic),
                ],
                child: _app(
                  locale,
                  scale,
                  StoryCard(
                    story: _book(title, cover: 'cover-x'),
                    variant: variant,
                    actions: StoryCardActions(open: () {}, favorite: () {}),
                  ),
                  width: width,
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(tester.takeException(), isNull);
            if (variant == StoryCardVariant.compact) return;
            // Worst case: a white picture, dimmed by the cover shade, under
            // the scrim at the height where the title's first line starts.
            final tile = tester.getRect(find.byType(StoryCard));
            final top = tester.getRect(find.text(title)).top;
            final fromBottom = ((tile.bottom - top) / tile.height).clamp(0, 1);
            final contrast = _worstContrast(fromBottom.toDouble());
            // Large text (at scale 2 every title is) needs 3:1; small text 4.5:1.
            expect(contrast, greaterThanOrEqualTo(scale >= 2 ? 3.0 : 4.5));
          },
        );
      }
    }
  }
}

/// Contrast of white words over a white picture, the cover shade and the
/// scrim, [fromBottom] of the way up the tile (0 bottom, 1 top).
double _worstContrast(double fromBottom) {
  const scrim = AppTheme.coverScrim;
  final low = scrim.colors.first;
  final high = scrim.colors.last;
  final t = (fromBottom / scrim.stops!.last).clamp(0.0, 1.0);
  final alpha = Color.lerp(low, high, t)!;
  final shaded = 255 * (1 - AppTheme.coverShade.a);
  double channel(double base, int ink) => base * (1 - alpha.a) + ink * alpha.a;
  final r = channel(shaded, (alpha.r * 255).round());
  final g = channel(shaded, (alpha.g * 255).round());
  final b = channel(shaded, (alpha.b * 255).round());
  double lin(double c) {
    final v = c / 255;
    return v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  final luminance = 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
  return 1.05 / (luminance + 0.05);
}

Widget _app(
  Locale locale,
  double scale,
  Widget child, {
  required double width,
}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.dark(null, locale: locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: app!,
    ),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: width, child: child),
      ),
    ),
  );
}

StoryBook _book(String title, {required String? cover}) {
  return StoryBook(
    id: 'story-moon',
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: title,
      coverId: cover,
      request: const StoryRequest(
        hero: StoryHero(
          profileId: 'miko',
          name: 'Miko',
          gender: ChildGender.girl,
        ),
        prompt: StoryPrompt(
          theme: 'moon garden',
          moral: 'kindness',
          preferences: ChildStoryPreferences(),
        ),
        presentation: StoryPresentation(
          language: AppLanguage.english,
          length: StoryLength.short,
          style: IllustrationStyle.watercolor,
        ),
      ),
      pages: <StoryPage>[
        StoryPage(
          number: 1,
          text: 'A kind beginning.',
          sceneDescription: BridgeStoryProvenance(
            scene: 'A garden.',
            storyId: 'cloud-story-moon',
            illustrationId: 'story-p0',
          ).toSceneDescription(),
        ),
      ],
    ),
  );
}
