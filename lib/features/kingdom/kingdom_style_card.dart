import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/features/kingdom/kingdom_decorations.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/icon_3d.dart';

/// One child's look: the app-wide theme and their favourite symbol.
///
/// Two pickers and nothing else. The theme repaints every screen, not only My
/// Kingdom, and brings its own accent, so the colours always belong together.
/// Some themes are prizes: they stand in the same row, dimmed under a lock, and
/// say how many more stories open them.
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

  /// Every theme, each previewed in its own colours; the free ones first.
  Widget _worlds(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations text,
    KingdomTheme theme,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        // Twelve themes fill six rows on a phone, three or two when wider.
        final columns = switch (constraints.maxWidth) {
          >= 840 => 6,
          >= 520 => 4,
          _ => 2,
        };
        const worlds = KingdomBackdrop.values;
        return Column(
          children: <Widget>[
            for (var first = 0; first < worlds.length; first += columns)
              Padding(
                padding: EdgeInsets.only(top: first == 0 ? 0 : gap),
                // A row is as tall as its tallest tile, which is a prize's.
                child: IntrinsicHeight(
                  child: Row(
                    spacing: gap,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final world in worlds.skip(first).take(columns))
                        Expanded(
                          child: _world(context, ref, text, theme, world),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  /// One theme: a choice once it is free or won, a prize to read for until then.
  ///
  /// A theme already in use stays open even if a deleted story takes the child
  /// back below its number, so nothing won is ever taken away.
  Widget _world(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations text,
    KingdomTheme theme,
    KingdomBackdrop world,
  ) {
    final surfaces = AppSurfaces.forBackdrop(world);
    final selected = theme.backdrop == world;
    final left = selected ? 0 : world.storiesLeft(profile.finishedStoryCount);
    final locked = left > 0;
    final name = kingdomThemeName(text, world);
    final goal = text.themeLocked(text.themeStoriesLeft(left), name);
    return KingdomChoice(
      key: ValueKey<String>('backdrop-${world.name}'),
      selected: selected,
      label: locked ? goal : name,
      accent: selected ? null : surfaces.accent,
      gradient: surfaces.backdrop,
      showsLabel: true,
      onTap: () => locked
          ? _notify(ScaffoldMessenger.of(context), goal)
          : _saveWorld(context, ref, world),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Opacity(
              opacity: locked ? 0.45 : 1,
              child: Icon3D(kingdomThemeIcon(world), size: 52),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppTheme.light),
            ),
            if (locked) ...<Widget>[
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(AppIcons.lock, size: 14, color: AppTheme.frost),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      text.themeStoriesLeft(left),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.coverCaption,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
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
                    onTap: () => _saveSymbol(context, ref, symbol),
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
            change: (theme) => theme.withBackdrop(world),
            themeColorValue: AppSurfaces.forBackdrop(world).accent.toARGB32(),
          );
      return text.kingdomStyleSaved(profile.name);
    });
  }

  /// Saves another favourite symbol.
  Future<void> _saveSymbol(
    BuildContext context,
    WidgetRef ref,
    KingdomSymbol symbol,
  ) {
    return _confirm(context, (text) async {
      await ref
          .read(profileControllerProvider)
          .setKingdomTheme(profile.id, (theme) => theme.withSymbol(symbol));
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
    _notify(messenger, message);
  }

  /// Shows one line, replacing the one on screen.
  void _notify(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// One tappable picture in a picker, ringed when it is the saved choice.
///
/// Shared by the theme, symbol and scenery rows so all three say "chosen" the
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
