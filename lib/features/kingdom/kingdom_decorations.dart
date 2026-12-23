import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/shared/icon_3d.dart';

/// Resolves the bundled 3D picture that stands for one favourite symbol.
///
/// Bounded on purpose: every symbol is a picture shipped inside the app, so
/// drawing one never needs a download.
AppIcon3D kingdomSymbolIcon(KingdomSymbol symbol) {
  return switch (symbol) {
    KingdomSymbol.star => AppIcon3D.star,
    KingdomSymbol.rocket => AppIcon3D.rocket,
    KingdomSymbol.crown => AppIcon3D.crown,
    KingdomSymbol.butterfly => AppIcon3D.butterfly,
    KingdomSymbol.dragon => AppIcon3D.dragon,
    KingdomSymbol.flower => AppIcon3D.flower,
    KingdomSymbol.football => AppIcon3D.football,
    KingdomSymbol.music => AppIcon3D.music,
    KingdomSymbol.book => AppIcon3D.book,
    KingdomSymbol.paw => AppIcon3D.paw,
    KingdomSymbol.rainbow => AppIcon3D.rainbow,
    KingdomSymbol.sparkles => AppIcon3D.sparkles,
  };
}

/// Resolves the 3D picture that stands for one app-wide theme.
AppIcon3D kingdomThemeIcon(KingdomBackdrop backdrop) {
  return switch (backdrop) {
    KingdomBackdrop.nightSky => AppIcon3D.themeNight,
    KingdomBackdrop.meadow => AppIcon3D.themeMeadow,
    KingdomBackdrop.ocean => AppIcon3D.themeOcean,
    KingdomBackdrop.sunset => AppIcon3D.themeSunset,
  };
}
