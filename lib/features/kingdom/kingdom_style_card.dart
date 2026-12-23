import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/features/kingdom/kingdom_color_picker.dart';
import 'package:miko_hero/features/kingdom/kingdom_decorations.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/icon_3d.dart';

/// One child's look: the app-wide theme, the accent colour, and their symbol.
///
/// Three pickers and nothing else. The theme repaints every screen, not only
/// My Kingdom, and choosing one also applies the accent that belongs with it so
/// the two can never clash; the colour row is there for a child who wants a
/// different accent on the same world.
class KingdomStyleCard extends ConsumerWidget {
  /// Creates the look controls for the active My Kingdom profile.
  const KingdomStyleCard({required this.profile, super.key});

  /// Active child whose look is edited and saved.
  final ChildProfile profile;

  @override
  /// Saves every choice immediately and confirms it in one line.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final theme = profile.kingdomTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              text.kingdomStyleTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(text.kingdomStyleBody(profile.name)),
            const SizedBox(height: 20),
            _label(context, text.kingdomBackdrop),
            _worlds(context, ref, text, theme),
            const SizedBox(height: 22),
            _label(context, text.themeColor),
            _colors(context, ref, text),
            const SizedBox(height: 22),
            _label(context, text.kingdomSymbol),
            _symbols(context, ref, text, theme),
          ],
        ),
      ),
    );
  }

  /// Names one picker.
  Widget _label(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    );
  }

  /// The four worlds, each previewed in its own colours.
  Widget _worlds(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations text,
    KingdomTheme theme,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: KingdomBackdrop.values
              .map((world) {
                final surfaces = AppSurfaces.forBackdrop(world);
                return SizedBox(
                  width: width,
                  child: KingdomChoice(
                    key: ValueKey<String>('backdrop-${world.name}'),
                    selected: theme.backdrop == world,
                    label: _backdropLabel(text, world),
                    accent: surfaces.accent,
                    gradient: surfaces.backdrop,
                    onTap: () => _saveWorld(context, ref, world),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon3D(kingdomThemeIcon(world), size: 52),
                          const SizedBox(height: 8),
                          Text(
                            _backdropLabel(text, world),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: AppTheme.light),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        );
      },
    );
  }

  /// Round colour swatches, then the door to any other colour.
  Widget _colors(BuildContext context, WidgetRef ref, AppLocalizations text) {
    final choices = <(String, Color)>[
      (text.goldenTheme, AppTheme.candle),
      (text.roseTheme, AppTheme.girlPink),
      (text.purpleTheme, AppTheme.purple),
      (text.cyanTheme, AppTheme.boyCyan),
      (text.greenTheme, AppTheme.green),
      (text.sunsetTheme, AppTheme.orange),
    ];
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        for (final (label, color) in choices)
          SizedBox.square(
            dimension: 52,
            child: KingdomChoice(
              key: ValueKey<String>('theme-${color.toARGB32()}'),
              selected: color.toARGB32() == profile.themeColorValue,
              label: label,
              accent: color,
              round: true,
              onTap: () => _saveColor(context, ref, color),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.4, -0.5),
                      colors: <Color>[
                        Color.lerp(color, AppTheme.light, 0.55)!,
                        color,
                      ],
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => _chooseCustomColor(context, ref),
          icon: const Icon3D(AppIcon3D.palette, size: 26),
          label: Text(text.customColor),
        ),
      ],
    );
  }

  /// The twelve symbols as pictures a child can pick without reading.
  Widget _symbols(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations text,
    KingdomTheme theme,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        // Twelve symbols fill three rows on a phone and two on a wide card.
        final columns = constraints.maxWidth >= 520 ? 6 : 4;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        final height = width < 84 ? width : 84.0;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: KingdomSymbol.values
              .map((symbol) {
                return SizedBox(
                  width: width,
                  height: height,
                  child: KingdomChoice(
                    key: ValueKey<String>('symbol-${symbol.name}'),
                    selected: theme.symbol == symbol,
                    label: _symbolLabel(text, symbol),
                    onTap: () =>
                        _saveTheme(context, ref, theme.withSymbol(symbol)),
                    child: Center(
                      child: Icon3D(
                        kingdomSymbolIcon(symbol),
                        size: height * 0.62,
                      ),
                    ),
                  ),
                );
              })
              .toList(growable: false),
        );
      },
    );
  }

  /// Saves a world together with the accent that belongs to it.
  Future<void> _saveWorld(
    BuildContext context,
    WidgetRef ref,
    KingdomBackdrop world,
  ) {
    return _confirm(context, (text) async {
      await ref
          .read(profileControllerProvider)
          .setKingdomLook(
            profile.id,
            theme: profile.kingdomTheme.withBackdrop(world),
            themeColorValue: AppSurfaces.forBackdrop(world).accent.toARGB32(),
          );
      return text.kingdomStyleSaved(profile.name);
    });
  }

  /// Saves one accent colour for this child alone.
  Future<void> _saveColor(BuildContext context, WidgetRef ref, Color color) {
    return _confirm(context, (text) async {
      await ref
          .read(profileControllerProvider)
          .setThemeColor(profile.id, color.toARGB32());
      return text.profileThemeSaved(profile.name);
    });
  }

  /// Opens the local picker and saves only a colour the parent confirmed.
  Future<void> _chooseCustomColor(BuildContext context, WidgetRef ref) async {
    final selected = await showKingdomColorPicker(
      context,
      initialColor: Color(profile.themeColorValue),
    );
    if (selected == null || !context.mounted) return;
    await _saveColor(context, ref, selected);
  }

  /// Saves a changed decoration, such as another favourite symbol.
  Future<void> _saveTheme(
    BuildContext context,
    WidgetRef ref,
    KingdomTheme theme,
  ) {
    return _confirm(context, (text) async {
      await ref
          .read(profileControllerProvider)
          .setKingdomTheme(profile.id, theme);
      return text.kingdomStyleSaved(profile.name);
    });
  }

  /// Runs one save and replaces the notice on screen with how it went.
  Future<void> _confirm(
    BuildContext context,
    Future<String> Function(AppLocalizations text) save,
  ) async {
    final text = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      message = await save(text);
    } on Exception {
      message = text.somethingWentWrong;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// One tappable picture in a picker, ringed when it is the saved choice.
///
/// Shared by the theme, colour and symbol rows so all three say "chosen" the
/// same way: a ring in the accent and a soft tint behind the picture.
class KingdomChoice extends StatelessWidget {
  /// Creates one choice around [child].
  const KingdomChoice({
    required this.selected,
    required this.label,
    required this.onTap,
    required this.child,
    this.accent,
    this.gradient,
    this.round = false,
    this.showsLabel = false,
    super.key,
  });

  /// Whether this is the choice currently saved for the child.
  final bool selected;

  /// Name read by a screen reader and shown on hover.
  final String label;

  /// Command that saves this choice.
  final VoidCallback onTap;

  /// Picture drawn inside the choice.
  final Widget child;

  /// Ring colour; the active child's accent when absent.
  final Color? accent;

  /// Optional preview painted behind the picture.
  final Gradient? gradient;

  /// Whether the choice is a circle rather than a rounded square.
  final bool round;

  /// Whether [child] already prints [label], so no tooltip repeats it.
  final bool showsLabel;

  @override
  /// Keeps the whole face one tap target with a visible chosen state.
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    final ring = accent ?? Theme.of(context).colorScheme.primary;
    final radius = BorderRadius.circular(round ? 999 : 20);
    final choice = Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedScale(
        scale: selected ? 1.04 : 1,
        duration: const Duration(milliseconds: 160),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: gradient == null
                ? (selected ? ring.withValues(alpha: 0.2) : surfaces.sunken)
                : null,
            gradient: gradient,
            borderRadius: radius,
            border: Border.all(
              color: selected ? ring : surfaces.hairline,
              width: selected ? 3 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: ExcludeSemantics(child: child),
            ),
          ),
        ),
      ),
    );
    return showsLabel ? choice : Tooltip(message: label, child: choice);
  }
}

/// Localizes one backdrop flavor while keeping its stable storage name.
String _backdropLabel(AppLocalizations text, KingdomBackdrop backdrop) {
  return switch (backdrop) {
    KingdomBackdrop.nightSky => text.backdropNightSky,
    KingdomBackdrop.meadow => text.backdropMeadow,
    KingdomBackdrop.ocean => text.backdropOcean,
    KingdomBackdrop.sunset => text.backdropSunset,
  };
}

/// Localizes one favourite symbol while keeping its stable storage name.
String _symbolLabel(AppLocalizations text, KingdomSymbol symbol) {
  return switch (symbol) {
    KingdomSymbol.star => text.symbolStar,
    KingdomSymbol.rocket => text.symbolRocket,
    KingdomSymbol.crown => text.symbolCrown,
    KingdomSymbol.butterfly => text.symbolButterfly,
    KingdomSymbol.dragon => text.symbolDragon,
    KingdomSymbol.flower => text.symbolFlower,
    KingdomSymbol.football => text.symbolFootball,
    KingdomSymbol.music => text.symbolMusic,
    KingdomSymbol.book => text.symbolBook,
    KingdomSymbol.paw => text.symbolPaw,
    KingdomSymbol.rainbow => text.symbolRainbow,
    KingdomSymbol.sparkles => text.symbolSparkles,
  };
}
