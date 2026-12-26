import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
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
    KingdomBackdrop.candy => AppIcon3D.themeCandy,
    KingdomBackdrop.desert => AppIcon3D.themeDesert,
    KingdomBackdrop.snow => AppIcon3D.themeSnow,
    KingdomBackdrop.jungle => AppIcon3D.themeJungle,
    KingdomBackdrop.volcano => AppIcon3D.themeVolcano,
    KingdomBackdrop.space => AppIcon3D.themeSpace,
    KingdomBackdrop.castle => AppIcon3D.themeCastle,
    KingdomBackdrop.rainbow => AppIcon3D.rainbow,
  };
}

/// Localizes one theme while keeping its stable storage name.
String kingdomThemeName(AppLocalizations text, KingdomBackdrop backdrop) {
  return switch (backdrop) {
    KingdomBackdrop.nightSky => text.backdropNightSky,
    KingdomBackdrop.meadow => text.backdropMeadow,
    KingdomBackdrop.ocean => text.backdropOcean,
    KingdomBackdrop.sunset => text.backdropSunset,
    KingdomBackdrop.candy => text.backdropCandy,
    KingdomBackdrop.desert => text.backdropDesert,
    KingdomBackdrop.snow => text.backdropSnow,
    KingdomBackdrop.jungle => text.backdropJungle,
    KingdomBackdrop.volcano => text.backdropVolcano,
    KingdomBackdrop.space => text.backdropSpace,
    KingdomBackdrop.castle => text.backdropCastle,
    KingdomBackdrop.rainbow => text.backdropRainbow,
  };
}
