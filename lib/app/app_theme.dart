import 'package:flutter/material.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';

/// Bundled variable typeface every interface surface speaks in.
///
/// Declared in `pubspec.yaml` from `assets/fonts/Outfit-Variable.ttf`, which is
/// licensed under the SIL Open Font License. The file carries a `wght` axis
/// whose default instance is the thinnest weight, so every style built here
/// also pins the axis through `fontVariations`.
const interfaceFontFamily = 'Outfit';

/// Bundled family used wherever [interfaceFontFamily] has no glyphs.
///
/// Outfit is Latin-only, so Arabic chrome is set in the Naskh face the offline
/// export already bundles rather than in a face that would render nothing.
const arabicInterfaceFontFamily = 'NotoNaskhArabic';

/// Interface family for [language].
///
/// This is the single place the Arabic fallback is decided, and it follows the
/// same script rule story prose already uses for the easy-reading font.
String interfaceFontFamilyFor(AppLanguage language) {
  return language.usesLatinScript
      ? interfaceFontFamily
      : arabicInterfaceFontFamily;
}

/// Iam - hero visual system shared by every target platform.
///
/// This is the single source of the redesign palette and of the small text
/// styles that repeat across screens. No feature names a colour or a caption
/// metric of its own; `test/app/app_theme_test.dart` scans `lib/features` and
/// `lib/shared` and fails when one does.
///
/// Two long-standing ambiguities are settled here, and the tokens below are
/// named so that the answers stay visible:
///
/// **Quiet ink: [frost] or [mutedDeep]?** The surface underneath decides.
/// [mutedDeep] is the quiet ink on the app's own dark chrome — a tile, a card,
/// a row — where it reads as deliberately recessive. [frost] is the quiet ink
/// printed *on artwork*, where [mutedDeep] would sink into whatever the PC
/// happened to draw. The two meta styles differ in nothing else: [caption] and
/// [coverCaption] are the same size and carry only that one difference.
///
/// [candle] is the default accent until a child saves a colour. All interface
/// emphasis follows that saved accent, including links, tiles and reader
/// controls. Bedtime mode changes the page and prose palette while retaining
/// the active accent for controls and narration highlights.
abstract final class AppTheme {
  /// Home in the navigation bars. The five destinations keep their own colours
  /// in every theme, so a child finds a page by colour before reading its name.
  static const navHome = Color(0xFFFF6F61);

  /// Create in the navigation bars.
  static const navCreate = Color(0xFF9B7BFF);

  /// Library in the navigation bars.
  static const navLibrary = Color(0xFF2BB8E6);

  /// My Kingdom in the navigation bars.
  static const navKingdom = Color(0xFFF5A800);

  /// Settings in the navigation bars.
  static const navSettings = Color(0xFF7F8FBF);

  /// The first of [greetingColors].
  static const greetingGold = Color(0xFFFFD166);

  /// The colours a child's name is written in when Home greets them, light
  /// enough to read on the sky of every world.
  static const greetingColors = <Color>[
    greetingGold,
    Color(0xFFFF9DBB),
    Color(0xFFCDB0FF),
    Color(0xFF86E3FF),
  ];

  /// Tower Clear in the decorative Home castle.
  static const castleTowerClear = Color(0x003E5260);

  /// Mist Clear in the decorative Home castle.
  static const castleMistClear = Color(0x006E9097);

  /// Moon Halo Clear in the decorative Home castle.
  static const castleMoonHaloClear = Color(0x007FA4AD);

  /// Stone Highlight in the decorative Home castle.
  static const castleStoneHighlight = Color(0x125F747A);

  /// Moon Crater in the decorative Home castle.
  static const castleMoonCrater = Color(0x12708587);

  /// Mist in the decorative Home castle.
  static const castleMist = Color(0x226E9097);

  /// Bridge Joint in the decorative Home castle.
  static const castleBridgeJoint = Color(0x445D7074);

  /// Moon Halo in the decorative Home castle.
  static const castleMoonHalo = Color(0x557FA4AD);

  /// Mortar in the decorative Home castle.
  static const castleMortar = Color(0x70303B40);

  /// Tower Shade in the decorative Home castle.
  static const castleTowerShade = Color(0x99081722);

  /// Tower Shadow in the decorative Home castle.
  static const castleTowerShadow = Color(0xBB071620);

  /// Torch Stand in the decorative Home castle.
  static const castleTorchStand = Color(0xFF070F16);

  /// Window Shadow in the decorative Home castle.
  static const castleWindowShadow = Color(0xFF07121A);

  /// Gate Dark in the decorative Home castle.
  static const castleGateDark = Color(0xFF08131B);

  /// Twilight behind the hero.
  static const castleSkyTop = Color(0xFF09131E);

  /// Arch Shadow in the decorative Home castle.
  static const castleArchShadow = Color(0xFF0B141A);

  /// Portcullis in the decorative Home castle.
  static const castlePortcullis = Color(0xFF111B20);

  /// Bridge Near in the decorative Home castle.
  static const castleBridgeNear = Color(0xFF14232B);

  /// Mountain in the decorative Home castle.
  static const castleMountain = Color(0xFF172C35);

  /// Horizon in the decorative Home castle.
  static const castleHorizon = Color(0xFF203945);

  /// Stone Left in the decorative Home castle.
  static const castleStoneLeft = Color(0xFF233844);

  /// Stone Right in the decorative Home castle.
  static const castleStoneRight = Color(0xFF25343E);

  /// Gate Warm in the decorative Home castle.
  static const castleGateWarm = Color(0xFF342B23);

  /// Battlement in the decorative Home castle.
  static const castleBattlement = Color(0xFF394B57);

  /// Stone Face in the decorative Home castle.
  static const castleStoneFace = Color(0xFF42525B);

  /// Tower Ledge in the decorative Home castle.
  static const castleTowerLedge = Color(0xFF44525A);

  /// Bridge Far in the decorative Home castle.
  static const castleBridgeFar = Color(0xFF4C4C40);

  /// Bridge Rail in the decorative Home castle.
  static const castleBridgeRail = Color(0xFF506068);

  /// Parapet in the decorative Home castle.
  static const castleParapet = Color(0xFF53616A);

  /// Parapet Highlight in the decorative Home castle.
  static const castleParapetHighlight = Color(0xFF6C7B7C);

  /// Arch Rim in the decorative Home castle.
  static const castleArchRim = Color(0xFF798078);

  /// Moon in the decorative Home castle.
  static const castleMoon = Color(0xFFC8D5CE);

  /// Star in the decorative Home castle.
  static const castleStar = Color(0xFFC9DAD9);

  /// Flame in the decorative Home castle.
  static const castleFlame = Color(0xFFFFD79A);

  /// Window Light in the decorative Home castle.
  static const castleWindowLight = Color(0xFFFFE4B3);

  /// Deep background the whole application sits on.
  static const night = Color(0xFF0A0D18);

  /// Raised tile surface used by cards, dialogs, and grouped content.
  static const tile = Color(0xFF151A2E);

  /// Recessed surface used by fields, icon buttons, and navigation chrome.
  static const sunken = Color(0xFF141930);

  /// Default accent before a profile supplies its saved colour.
  static const candle = Color(goldenProfileThemeColorValue);

  /// Lighter candle used for warm inline emphasis such as link-style actions.
  static const candleLight = Color(0xFFFFC469);

  /// Ink printed on candle-colored surfaces.
  static const onCandle = Color(0xFF2A1900);

  /// Primary text color on every dark surface.
  static const light = Color(0xFFF2EFEA);

  /// Bright secondary tone for icons and small chrome labels.
  ///
  /// Also the quiet ink for meta text printed *on artwork*, where [mutedDeep]
  /// would disappear into the picture. See [coverCaption].
  static const frost = Color(0xFFC6CBDC);

  /// Secondary text color for supporting sentences.
  static const muted = Color(0xFFB8BED0);

  /// Quietest text color, used for captions and inactive labels.
  ///
  /// The quiet ink on the app's own chrome — tiles, cards and rows. Meta text
  /// over a cover uses [frost] instead. See [caption]. Light enough to clear
  /// 4.5:1 on the brightest edge of every world in [AppSurfaces].
  static const mutedDeep = Color(0xFFA5ACC2);

  /// Hairline border separating tiles from the background.
  static const hairline = Color(0xFF262D45);

  /// Hairline in a warm tint, reserved for parent-facing notices.
  static const hairlineWarm = Color(0xFF3A3320);

  /// Deeper orange used in gradients and focused states.
  static const orange = Color(0xFFFF7426);

  /// Pink accent applied after selecting a girl profile.
  static const girlPink = Color(roseProfileThemeColorValue);

  /// Soft pink used for girl-profile gradients and secondary controls.
  static const girlRose = Color(0xFFFF91C5);

  /// Cyan accent applied after selecting a boy profile.
  static const boyCyan = Color(cyanProfileThemeColorValue);

  /// Accent of the night-sky theme.
  static const purple = Color(0xFF9C6BFF);

  /// Accent of the meadow theme.
  static const green = Color(0xFF43D19E);

  /// Blue used for boy-profile gradients and secondary controls.
  static const boyBlue = Color(0xFF3987FF);

  /// Warm, dimmed prose color used by the reader's bedtime mode.
  ///
  /// Deliberately softer than white while staying well above the contrast a
  /// child needs to keep reading in a dark room.
  static const bedtimeProse = Color(0xFFE9CFA4);

  /// Warm page surface behind bedtime prose.
  static const bedtimeSurface = Color(0xFF1B1409);

  /// Dimming and warming wash drawn over bedtime illustrations.
  static const bedtimeWash = LinearGradient(
    colors: <Color>[Color(0xB3140A02), Color(0x8CFF9A3C)],
  );

  /// Violet the redesign closes its cover placeholders on.
  ///
  /// Deliberately not [purple]: that token names a kingdom palette a parent can
  /// pick for a child, so borrowing it would make an unrelated decoration
  /// choice and a story's artwork move together. Read by
  /// `StoryArtwork.placeholderColors` for the colorful-3D style, and by nothing
  /// else.
  static const violet = Color(0xFF8A31CB);

  /// Ink printed directly on cover artwork.
  ///
  /// "Cover" is any story picture a caption sits on: a shelf tile, the review
  /// cover, or a reader page's placeholder. Pure white, because the artwork
  /// underneath is a photograph-like render rather than a known surface.
  static const onCover = Color(0xFFFFFFFF);

  /// Softer on-cover ink for decorative glyphs rather than words.
  static const onCoverMuted = Color(0xCCFFFFFF);

  /// Translucent disc a placeholder face sits in on top of artwork.
  static const onCoverVeil = Color(0x3DFFFFFF);

  /// Bottom-weighted wash drawn between cover artwork and the text on it.
  ///
  /// Keeps a title readable over whatever the PC happened to draw. Painted by
  /// every story tile that prints words on its own cover.
  static const coverScrim = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: <double>[0, 0.65],
    colors: <Color>[Color(0xD106080F), Color(0x1406080F)],
  );

  /// Darkening blend laid over a drawn cover before content is printed on it.
  ///
  /// 55 percent black: even a pure white picture falls to a level where the
  /// white `onCover` ink keeps 4.5:1 with no scrim at all, so a long title
  /// stays readable over whatever was drawn.
  static const coverShade = Color(0x8C000000);

  /// Soft shadow under a small book cover on a big shelf.
  static const coverShadow = Color(0x40000000);

  /// Spine shading down a cover's start edge: dark, fading, a thin light line.
  static const bookSpine = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: <Color>[
      Color(0x40000000),
      Color(0x1A000000),
      Color(0x2EFFFFFF),
      Color(0x00000000),
    ],
    stops: <double>[0, 0.6, 0.72, 1],
  );

  /// Pill behind a badge that has to stay legible on any artwork.
  static const coverPill = Color(0x66000000);

  /// Ink for an action that cannot be undone, and for the check that blocks one.
  ///
  /// Used by the delete-everything control in Settings and by the required-photo
  /// message that stops a profile being saved without one. Recoverable form
  /// errors keep `ColorScheme.error`, which Material already derives.
  static const danger = Color(0xFFFF5252);

  /// Ink for a dependency that reports itself ready.
  static const ready = Color(0xFF69F0AE);

  /// Ink for a dependency that is reachable but not yet usable.
  static const attention = Color(0xFFFFAB40);

  /// Faint corner glow the shared page backdrop is lit from.
  ///
  /// `ScreenLayout` places it; the colour is a palette decision and lives here.
  static const ambientGlow = Color(0x222F2340);

  /// Neutral square a child's photo occupies before one has been chosen.
  static const mediaWell = Color(0xFF222635);

  /// Quiet meta line under a title on the app's own chrome.
  ///
  /// Merged onto the surrounding interface style, so it names only what makes
  /// it a caption. Used by every story tile, Home tile and shelf row.
  static const caption = TextStyle(fontSize: 13, color: mutedDeep);

  /// The same meta line, printed on cover artwork instead of on a tile.
  static const coverCaption = TextStyle(fontSize: 13, color: frost);

  /// Tracked capitals naming a strip of content, such as "ON THE SHELF".
  static const overline = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.3,
    color: mutedDeep,
  );

  /// The same capitals as an eyebrow inside a tile, in the tile's warm ink.
  static const overlineTile = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.3,
    color: candleLight,
  );

  /// Label of a badge that rides on artwork, such as the demo marker.
  static const badgeLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w900,
  );

  /// Two-letter language code inside its accent-tinted square.
  ///
  /// Carries no colour: the caller supplies the active accent it is drawn in.
  static const codeBadge = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.7,
  );

  /// Overrides that turn a resolved `labelLarge` into a form section heading.
  ///
  /// Merged rather than used alone so the heading keeps the label slot's own
  /// metrics; only the tracking, weight and ink are decided here.
  static const sectionLabel = TextStyle(
    color: mutedDeep,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.3,
  );

  /// Style a label needs when it is written in [language]'s own script.
  ///
  /// Null while [language] reads the Latin face the interface already speaks
  /// in, so a caller can hand the result straight to a widget's `style`. This
  /// is the only way a feature asks for an interface face: the helper behind it
  /// stays private to the theme's own decisions.
  static TextStyle? scriptStyleFor(AppLanguage language) {
    if (language.usesLatinScript) return null;
    return TextStyle(
      fontFamily: interfaceFontFamilyFor(language),
      fontVariations: const <FontVariation>[],
    );
  }

  /// Creates the dark Material theme of the active child's chosen world.
  ///
  /// [locale] selects the interface typeface only; every color still comes from
  /// the shared tokens and [accentOf] the active child. The candle carries the
  /// warm ink the design reference prints on it, any other accent a dark ink of
  /// its own hue.
  static ThemeData dark(ChildProfile? profile, {Locale? locale}) {
    final language = AppLanguage.fromCode(locale?.languageCode);
    final accent = profile == null ? candle : accentOf(profile);
    final secondary = _secondaryForPrimary(accent);
    final s = AppSurfaces.forBackdrop(
      profile?.kingdomTheme.backdrop ?? KingdomBackdrop.nightSky,
    );
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
          surface: s.tile,
        ).copyWith(
          primary: accent,
          onPrimary: accent == candle ? onCandle : _inkOn(accent),
          secondary: secondary,
          surface: s.tile,
          onSurface: light,
          onSurfaceVariant: muted,
          surfaceContainerLowest: s.night,
          surfaceContainerLow: s.night,
          surfaceContainer: s.sunken,
          surfaceContainerHigh: s.tile,
          surfaceContainerHighest: s.tile,
          outline: s.hairline,
          outlineVariant: s.hairline,
        );
    final theme = ThemeData(
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: s.night,
      canvasColor: s.night,
      dividerColor: s.hairline,
      useMaterial3: true,
      extensions: <ThemeExtension<dynamic>>[s],
      textTheme: _textTheme(),
      appBarTheme: _appBarTheme(s),
      dividerTheme: _dividerTheme(s),
      cardTheme: _cardTheme(s),
      chipTheme: _chipTheme(s, accent, language),
      inputDecorationTheme: _inputTheme(s, accent, language),
      dialogTheme: _dialogTheme(s, language),
      filledButtonTheme: _buttonTheme(accent, scheme.onPrimary, language),
      textButtonTheme: _textButtonTheme(accent, language),
      outlinedButtonTheme: _outlinedButtonTheme(s, language),
      navigationBarTheme: _navigationBarTheme(s, accent, language),
      navigationRailTheme: _navigationRailTheme(s, accent, language),
      navigationDrawerTheme: _navigationDrawerTheme(s, accent, language),
    );
    return theme.copyWith(
      textTheme: _interfaceTextTheme(theme.textTheme, language),
      primaryTextTheme: _interfaceTextTheme(theme.primaryTextTheme, language),
    );
  }

  /// The accent one child's screens and face ring are drawn in.
  ///
  /// It always belongs to the chosen theme, so the two can never clash. Until a
  /// child has chosen one, it is the colour that comes with their profile. A
  /// free colour saved by an earlier version is no longer used.
  static Color accentOf(ChildProfile profile) {
    return profile.hasCustomThemeColor
        ? AppSurfaces.forBackdrop(profile.kingdomTheme.backdrop).accent
        : Color(profile.themeColorValue);
  }

  /// Resolves the primary accent for neutral, girl, and boy profile states.
  static Color primaryFor(ChildGender gender) {
    return switch (gender) {
      ChildGender.unspecified => candle,
      ChildGender.girl => girlPink,
      ChildGender.boy => boyCyan,
    };
  }

  /// Resolves the secondary gradient color paired with a profile accent.
  static Color secondaryFor(ChildGender gender) {
    return switch (gender) {
      ChildGender.unspecified => orange,
      ChildGender.girl => girlRose,
      ChildGender.boy => boyBlue,
    };
  }

  /// Dark ink in the hue of [accent], for the words on a button of that colour.
  ///
  /// Material's own dark ink is a mid tone that falls under 4.5:1 on purple.
  static Color _inkOn(Color accent) => Color.lerp(accent, night, 0.88)!;

  /// Produces a softer companion shade for any accent.
  static Color _secondaryForPrimary(Color primary) {
    final hsl = HSLColor.fromColor(primary);
    return hsl
        .withSaturation((hsl.saturation * 0.78).clamp(0.35, 0.86))
        .withLightness((hsl.lightness + 0.16).clamp(0.48, 0.82))
        .toColor();
  }

  /// Puts one style in the interface face without touching its metrics.
  ///
  /// The Latin face is variable and defaults to its thinnest instance, so the
  /// requested weight is pinned on the `wght` axis as well as asked for.
  static TextStyle _interfaceStyle(TextStyle style, AppLanguage language) {
    final weight = style.fontWeight ?? FontWeight.w400;
    return style.copyWith(
      fontFamily: interfaceFontFamilyFor(language),
      // The Arabic face has no Latin letters, so a name like "Miko" comes from
      // the Latin face; its weight axis is pinned in both cases, and the
      // static Arabic face ignores it.
      fontFamilyFallback: language.usesLatinScript
          ? null
          : const <String>[interfaceFontFamily],
      fontVariations: <FontVariation>[
        FontVariation('wght', weight.value.toDouble()),
      ],
    );
  }

  /// Builds one interface style from scratch in the family [language] reads.
  static TextStyle _face(
    AppLanguage language, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) {
    return _interfaceStyle(
      TextStyle(fontSize: fontSize, fontWeight: fontWeight, color: color),
      language,
    );
  }

  /// Applies the interface face to every slot of a resolved text theme.
  static TextTheme _interfaceTextTheme(TextTheme base, AppLanguage language) {
    TextStyle? faced(TextStyle? style) {
      return style == null ? null : _interfaceStyle(style, language);
    }

    return TextTheme(
      displayLarge: faced(base.displayLarge),
      displayMedium: faced(base.displayMedium),
      displaySmall: faced(base.displaySmall),
      headlineLarge: faced(base.headlineLarge),
      headlineMedium: faced(base.headlineMedium),
      headlineSmall: faced(base.headlineSmall),
      titleLarge: faced(base.titleLarge),
      titleMedium: faced(base.titleMedium),
      titleSmall: faced(base.titleSmall),
      bodyLarge: faced(base.bodyLarge),
      bodyMedium: faced(base.bodyMedium),
      bodySmall: faced(base.bodySmall),
      labelLarge: faced(base.labelLarge),
      labelMedium: faced(base.labelMedium),
      labelSmall: faced(base.labelSmall),
    );
  }

  /// Defines a compact display scale that remains readable on small phones.
  static TextTheme _textTheme() {
    return const TextTheme(
      displaySmall: TextStyle(fontSize: 40, fontWeight: FontWeight.w800),
      headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(fontSize: 17, height: 1.55),
      bodyMedium: TextStyle(fontSize: 15, height: 1.5),
    );
  }

  /// Lets the app bar sit on the background instead of on its own surface.
  static AppBarThemeData _appBarTheme(AppSurfaces s) {
    return AppBarThemeData(
      backgroundColor: s.night,
      foregroundColor: light,
      iconTheme: const IconThemeData(color: frost),
      actionsIconTheme: const IconThemeData(color: frost),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  /// Draws every separator as the shared s.hairline.
  static DividerThemeData _dividerTheme(AppSurfaces s) {
    return DividerThemeData(color: s.hairline);
  }

  /// Keeps cards visually consistent without hiding focus or content edges.
  static CardThemeData _cardTheme(AppSurfaces s) {
    return CardThemeData(
      // Cards line up with the headings and panels beside them, and a pressed
      // row inside one keeps the card's rounded corners.
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: s.tile,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: s.hairline),
      ),
    );
  }

  /// Rings a chip with the active child's accent once it is selected.
  static ChipThemeData _chipTheme(
    AppSurfaces s,
    Color accent,
    AppLanguage language,
  ) {
    return ChipThemeData(
      backgroundColor: s.sunken,
      selectedColor: accent.withValues(alpha: 0.18),
      checkmarkColor: accent,
      side: WidgetStateBorderSide.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? BorderSide(color: accent)
            : BorderSide(color: s.hairline);
      }),
      labelStyle: _face(
        language,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: light,
      ),
      secondaryLabelStyle: _face(
        language,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: light,
      ),
    );
  }

  /// Gives forms a clear, high-contrast surface on all breakpoints.
  static InputDecorationTheme _inputTheme(
    AppSurfaces s,
    Color accent,
    AppLanguage language,
  ) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: s.hairline),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: s.sunken,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: BorderSide(color: accent)),
      labelStyle: _face(language, color: muted),
      hintStyle: _face(language, color: mutedDeep),
    );
  }

  /// Gives modal surfaces the same s.tile treatment as the cards behind them.
  static DialogThemeData _dialogTheme(AppSurfaces s, AppLanguage language) {
    return DialogThemeData(
      backgroundColor: s.tile,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: s.hairline),
      ),
      titleTextStyle: _face(
        language,
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: light,
      ),
      contentTextStyle: _face(language, fontSize: 15, color: muted),
    );
  }

  /// Styles primary calls to action with the active child's saved accent.
  static FilledButtonThemeData _buttonTheme(
    Color primary,
    Color foreground,
    AppLanguage language,
  ) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: foreground,
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        textStyle: _face(language, fontSize: 16, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  /// Aligns link-style actions with the active profile accent.
  static TextButtonThemeData _textButtonTheme(
    Color accent,
    AppLanguage language,
  ) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        textStyle: _face(language, fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }

  /// Outlines secondary actions with the shared s.hairline.
  static OutlinedButtonThemeData _outlinedButtonTheme(
    AppSurfaces s,
    AppLanguage language,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: light,
        side: BorderSide(color: s.hairline),
        textStyle: _face(language, fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }

  /// Highlights the current bottom destination without an opaque bar.
  static NavigationBarThemeData _navigationBarTheme(
    AppSurfaces s,
    Color accent,
    AppLanguage language,
  ) {
    return NavigationBarThemeData(
      backgroundColor: s.sunken.withValues(alpha: 0.96),
      surfaceTintColor: Colors.transparent,
      indicatorColor: accent.withValues(alpha: 0.18),
      height: 72,
      labelTextStyle: WidgetStateProperty.all(
        _face(language, fontSize: 12, fontWeight: FontWeight.w700),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected) ? accent : mutedDeep,
        );
      }),
    );
  }

  /// Keeps the desktop rail on the same recessed chrome as the bottom bar.
  static NavigationRailThemeData _navigationRailTheme(
    AppSurfaces s,
    Color accent,
    AppLanguage language,
  ) {
    return NavigationRailThemeData(
      backgroundColor: s.sunken,
      indicatorColor: accent.withValues(alpha: 0.18),
      selectedIconTheme: IconThemeData(color: accent),
      unselectedIconTheme: const IconThemeData(color: mutedDeep),
      selectedLabelTextStyle: _face(
        language,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: light,
      ),
      unselectedLabelTextStyle: _face(
        language,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: muted,
      ),
    );
  }

  /// Matches the mobile drawer to the rail it replaces on narrow screens.
  static NavigationDrawerThemeData _navigationDrawerTheme(
    AppSurfaces s,
    Color accent,
    AppLanguage language,
  ) {
    return NavigationDrawerThemeData(
      backgroundColor: s.night,
      surfaceTintColor: Colors.transparent,
      indicatorColor: accent.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return _face(
          language,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: states.contains(WidgetState.selected) ? light : muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected) ? accent : mutedDeep,
        );
      }),
    );
  }
}

/// The surfaces one app-wide theme paints every screen on.
///
/// A child's chosen world — night sky, meadow, ocean and so on — is stored as
/// their [KingdomBackdrop] and resolved here into the page colour, the tile and
/// recessed surfaces, the hairline between them, and the wash behind a page.
/// [AppTheme.dark] installs the active child's set as a theme extension, so a
/// widget asks [AppSurfaces.of] instead of naming a night token itself and the
/// whole interface changes together when the child picks another world.
@immutable
class AppSurfaces extends ThemeExtension<AppSurfaces> {
  /// Creates one complete set of surface colours.
  const AppSurfaces({
    required this.night,
    required this.tile,
    required this.sunken,
    required this.hairline,
    required this.backdrop,
    required this.accent,
    Color? sky,
    this.arc = const <Color>[],
  }) : sky = sky ?? accent;

  /// Page background.
  final Color night;

  /// Raised surface of cards, tiles and dialogs.
  final Color tile;

  /// Recessed surface of fields, chips and navigation chrome.
  final Color sunken;

  /// Border separating a surface from the page.
  final Color hairline;

  /// Wash painted behind a whole page.
  final Gradient backdrop;

  /// Accent colour that belongs with this world, applied when it is chosen.
  final Color accent;

  /// Light in the sky over Home's castle; the accent unless a world has a sky
  /// of its own.
  final Color sky;

  /// Bands of a rainbow over Home's castle, outermost first; usually none.
  final List<Color> arc;

  /// The original night palette; every value is the redesign token itself.
  static const nightSky = AppSurfaces(
    night: AppTheme.night,
    tile: AppTheme.tile,
    sunken: AppTheme.sunken,
    hairline: AppTheme.hairline,
    backdrop: RadialGradient(
      center: Alignment(0.8, -0.9),
      radius: 1.2,
      colors: <Color>[AppTheme.ambientGlow, AppTheme.night],
    ),
    accent: AppTheme.purple,
  );

  /// Soft green meadow light.
  static const meadow = AppSurfaces(
    night: Color(0xFF07150F),
    tile: Color(0xFF12291D),
    sunken: Color(0xFF0C1E15),
    hairline: Color(0xFF234A35),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF16452D), Color(0xFF07150F)],
    ),
    accent: AppTheme.green,
  );

  /// Cool blue-green ocean light.
  static const ocean = AppSurfaces(
    night: Color(0xFF06121D),
    tile: Color(0xFF10273A),
    sunken: Color(0xFF0A1B2A),
    hairline: Color(0xFF1F4563),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF104062), Color(0xFF06121D)],
    ),
    accent: AppTheme.boyCyan,
  );

  /// Warm orange sunset light.
  static const sunset = AppSurfaces(
    night: Color(0xFF180B10),
    tile: Color(0xFF2E1821),
    sunken: Color(0xFF221118),
    hairline: Color(0xFF512A36),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF6A2E24), Color(0xFF180B10)],
    ),
    accent: AppTheme.orange,
  );

  /// Pink sweet-shop light.
  static const candy = AppSurfaces(
    night: Color(0xFF1A0A16),
    tile: Color(0xFF2F1529),
    sunken: Color(0xFF230F1E),
    hairline: Color(0xFF552648),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF6B1F55), Color(0xFF1A0A16)],
    ),
    accent: AppTheme.girlPink,
  );

  /// Golden desert light.
  static const desert = AppSurfaces(
    night: Color(0xFF160F06),
    tile: Color(0xFF2B2010),
    sunken: Color(0xFF20170A),
    hairline: Color(0xFF4D3B1C),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF553C0E), Color(0xFF160F06)],
    ),
    accent: AppTheme.candle,
  );

  /// Pale, cold winter light.
  static const snow = AppSurfaces(
    night: Color(0xFF0A131D),
    tile: Color(0xFF1C2B3B),
    sunken: Color(0xFF132030),
    hairline: Color(0xFF38526B),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF284157), Color(0xFF0A131D)],
    ),
    accent: Color(0xFFA9DCFF),
  );

  /// Bright green light under giant leaves.
  static const jungle = AppSurfaces(
    night: Color(0xFF0B1307),
    tile: Color(0xFF1B2A12),
    sunken: Color(0xFF131F0C),
    hairline: Color(0xFF365020),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF2A430E), Color(0xFF0B1307)],
    ),
    accent: Color(0xFFB4E04A),
  );

  /// Red glow of a sleeping volcano.
  static const volcano = AppSurfaces(
    night: Color(0xFF160707),
    tile: Color(0xFF2C1212),
    sunken: Color(0xFF200C0C),
    hairline: Color(0xFF542020),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF701A14), Color(0xFF160707)],
    ),
    accent: Color(0xFFFF6B57),
  );

  /// Deep indigo between the planets.
  static const space = AppSurfaces(
    night: Color(0xFF080618),
    tile: Color(0xFF1A1538),
    sunken: Color(0xFF110D29),
    hairline: Color(0xFF37307A),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF2F1F80), Color(0xFF080618)],
    ),
    accent: Color(0xFF4CF0D0),
    sky: Color(0xFF5140E6),
  );

  /// Purple and gold of a royal castle.
  static const castle = AppSurfaces(
    night: Color(0xFF120719),
    tile: Color(0xFF26122F),
    sunken: Color(0xFF1B0C22),
    hairline: Color(0xFF4B2760),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[Color(0xFF4F1A6B), Color(0xFF120719)],
    ),
    accent: Color(0xFFFFD84D),
    sky: Color(0xFFB03AC9),
  );

  /// Every colour of the rainbow.
  static const rainbow = AppSurfaces(
    night: Color(0xFF0B0B1C),
    tile: Color(0xFF1C1A36),
    sunken: Color(0xFF141329),
    hairline: Color(0xFF3B3568),
    backdrop: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: <Color>[
        Color(0xFF6E1F3A),
        Color(0xFF5A3A12),
        Color(0xFF1A452B),
        Color(0xFF173E63),
        Color(0xFF3A1F66),
        Color(0xFF0B0B1C),
      ],
    ),
    accent: Color(0xFFD59BFF),
    sky: Color(0xFF4F9DFF),
    arc: <Color>[
      Color(0xFFFF6B6B),
      Color(0xFFFFA94D),
      Color(0xFFFFE066),
      Color(0xFF69DB7C),
      Color(0xFF4DABF7),
      Color(0xFFB197FC),
    ],
  );

  /// Resolves the surfaces of one stored world.
  static AppSurfaces forBackdrop(KingdomBackdrop backdrop) {
    return switch (backdrop) {
      KingdomBackdrop.nightSky => nightSky,
      KingdomBackdrop.meadow => meadow,
      KingdomBackdrop.ocean => ocean,
      KingdomBackdrop.sunset => sunset,
      KingdomBackdrop.candy => candy,
      KingdomBackdrop.desert => desert,
      KingdomBackdrop.snow => snow,
      KingdomBackdrop.jungle => jungle,
      KingdomBackdrop.volcano => volcano,
      KingdomBackdrop.space => space,
      KingdomBackdrop.castle => castle,
      KingdomBackdrop.rainbow => rainbow,
    };
  }

  /// Surfaces of the theme above [context], or the night sky without one.
  static AppSurfaces of(BuildContext context) {
    return Theme.of(context).extension<AppSurfaces>() ?? nightSky;
  }

  @override
  /// Replaces only the surfaces a caller names.
  AppSurfaces copyWith({
    Color? night,
    Color? tile,
    Color? sunken,
    Color? hairline,
    Gradient? backdrop,
    Color? accent,
    Color? sky,
    List<Color>? arc,
  }) {
    return AppSurfaces(
      night: night ?? this.night,
      tile: tile ?? this.tile,
      sunken: sunken ?? this.sunken,
      hairline: hairline ?? this.hairline,
      backdrop: backdrop ?? this.backdrop,
      accent: accent ?? this.accent,
      sky: sky ?? this.sky,
      arc: arc ?? this.arc,
    );
  }

  @override
  /// Cross-fades two worlds while the theme animates between children.
  AppSurfaces lerp(ThemeExtension<AppSurfaces>? other, double t) {
    if (other is! AppSurfaces) return this;
    return AppSurfaces(
      night: Color.lerp(night, other.night, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      sunken: Color.lerp(sunken, other.sunken, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      backdrop: Gradient.lerp(backdrop, other.backdrop, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      arc: t < 0.5 ? arc : other.arc,
    );
  }
}
