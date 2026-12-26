import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/story_artwork.dart';
import 'package:miko_hero/shared/story_card.dart';

import '../support/seeded_device.dart';

/// Books without drawn pictures wear a stable, recognisable bundled cover.
void main() {
  StoryBook story(
    String id, {
    String theme = 'a moon garden',
    IllustrationStyle style = IllustrationStyle.pictureBook,
    bool favorite = false,
  }) => book(
    profileId: 'miko',
    id: id,
    theme: theme,
    style: style,
    isFavorite: favorite,
  );

  test('the same book always gets the same cover', () {
    expect(
      StoryArtwork.placeholderArtOf(story('a')),
      StoryArtwork.placeholderArtOf(story('a')),
    );
  });

  test('a recognised world picks its tile in any interface language', () {
    const ideas = <String, int>{
      'Ramadankvällar i Egypten': 0,
      'En raketresa till Saturnus': 1,
    };
    for (final entry in ideas.entries) {
      final art = StoryArtwork.placeholderArtOf(story('x', theme: entry.key));
      expect(art.atlas, CoverAtlas.adventures);
      expect(art.tile, entry.value);
    }
    final english = AppLocalizations.supportedLocales
        .map(lookupAppLocalizations)
        .map((t) => t.oceanIdea);
    for (final idea in english) {
      expect(StoryArtwork.placeholderArtOf(story('y', theme: idea)).tile, 2);
    }
  });

  test('an unknown world follows a non-default style, else the hash', () {
    final watercolor = StoryArtwork.placeholderArtOf(
      story('z', style: IllustrationStyle.watercolor),
    );
    expect(watercolor.atlas, CoverAtlas.styles);
    expect(watercolor.tile, IllustrationStyle.watercolor.index);

    final looks = <CoverPlaceholder>{
      for (var i = 0; i < 40; i++) StoryArtwork.placeholderArtOf(story('b$i')),
    };
    expect(looks.length, greaterThan(15));
    expect(looks.map((l) => l.tile).toSet().length, 6);
  });

  for (final variant in StoryCardVariant.values) {
    testWidgets('a $variant cover paints the art and a readable heart', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 360,
                  child: StoryCard(
                    story: story('s', favorite: true),
                    variant: variant,
                    actions: StoryCardActions(open: () {}, favorite: () {}),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(StoryPlaceholderArt), findsOneWidget);
      final heart = tester.widget<Icon>(find.byIcon(AppIcons.favourite));
      expect(heart.color, const Color(0xFFFFFFFF));
      expect(tester.takeException(), isNull);
    });
  }
}
