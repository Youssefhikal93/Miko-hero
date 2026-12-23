import 'package:flutter/material.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/story_artwork.dart';

/// Localizes one piece of scenery while keeping its stable stored name.
String kingdomSceneryName(AppLocalizations text, KingdomScenery scenery) {
  return switch (scenery) {
    KingdomScenery.none => text.sceneryNone,
    KingdomScenery.hills => text.sceneryHills,
    KingdomScenery.clouds => text.sceneryClouds,
    KingdomScenery.lanterns => text.sceneryLanterns,
    KingdomScenery.aurora => text.sceneryAurora,
  };
}

/// One piece of scenery: a picture from the bundled 3D adventure worlds.
class KingdomSceneryView extends StatelessWidget {
  /// Creates a picture of [scenery] that fills the space it is given.
  const KingdomSceneryView({required this.scenery, super.key});

  /// Scenery to show; [KingdomScenery.none] shows nothing.
  final KingdomScenery scenery;

  @override
  /// Cuts the scenery's own tile from the shared picture sheet.
  Widget build(BuildContext context) {
    final tile = switch (scenery) {
      KingdomScenery.none => null,
      KingdomScenery.hills => 3,
      KingdomScenery.clouds => 4,
      KingdomScenery.lanterns => 0,
      KingdomScenery.aurora => 1,
    };
    if (tile == null) return const SizedBox.shrink();
    return StoryPlaceholderArt(
      art: CoverPlaceholder(atlas: CoverAtlas.adventures, tile: tile),
    );
  }
}
