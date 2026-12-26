import 'dart:async';

import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/features/kingdom/kingdom_decorations.dart';
import 'package:miko_hero/features/kingdom/kingdom_scenery_view.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/reading_badge_view.dart';

/// A short, silent cheer for a story read to its last page for the first time.
///
/// Lays over the top of the page instead of opening a dialog, so the child
/// still has the last page to read. It makes no sound, closes itself after a
/// few seconds, can be closed at once, and holds perfectly still when the
/// device asks for reduced motion. When the story also won a badge or a piece
/// of Kingdom scenery, the card names it.
class StoryFinishedCelebration extends StatefulWidget {
  /// Creates the cheer, optionally naming what was just won.
  const StoryFinishedCelebration({
    required this.onDismiss,
    this.badge,
    this.scenery,
    this.theme,
    this.visibleFor = const Duration(seconds: 6),
    super.key,
  });

  /// Badge reached by this story, if any.
  final ReadingBadge? badge;

  /// Scenery unlocked by this story, if any.
  final KingdomScenery? scenery;

  /// App-wide theme this story unlocked, if any.
  final KingdomBackdrop? theme;

  /// How long the card stays before it closes itself.
  final Duration visibleFor;

  /// Puts the celebration away.
  final VoidCallback onDismiss;

  @override
  State<StoryFinishedCelebration> createState() =>
      _StoryFinishedCelebrationState();
}

class _StoryFinishedCelebrationState extends State<StoryFinishedCelebration> {
  Timer? _timer;

  @override
  /// Starts the countdown to closing on its own.
  void initState() {
    super.initState();
    _timer = Timer(widget.visibleFor, widget.onDismiss);
  }

  @override
  /// Cancels the countdown so a closed card never fires later.
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  /// Announces the cheer to a screen reader and bounces only when allowed.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    final surfaces = AppSurfaces.of(context);
    final badge = widget.badge;
    final scenery = widget.scenery;
    final theme = widget.theme;
    final card = Semantics(
      liveRegion: true,
      child: Material(
        elevation: 12,
        color: Color.lerp(surfaces.tile, accent, 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: accent, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon3D(
                badge == null ? AppIcon3D.party : readingBadgeIcon(badge),
                size: 64,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      text.storyFinishedTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (badge != null)
                      Text(text.badgeEarned(readingBadgeName(text, badge))),
                    if (scenery != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          SizedBox(
                            width: 44,
                            height: 28,
                            child: KingdomSceneryView(scenery: scenery),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              text.sceneryWon(
                                kingdomSceneryName(text, scenery),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (theme != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon3D(kingdomThemeIcon(theme)),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              text.themeWon(kingdomThemeName(text, theme)),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey<String>('dismiss-finished-celebration'),
                onPressed: widget.onDismiss,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(AppIcons.close),
              ),
            ],
          ),
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.6, end: 1),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: card,
    );
  }
}
