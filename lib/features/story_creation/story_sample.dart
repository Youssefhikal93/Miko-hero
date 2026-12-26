import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/icon_3d.dart';

/// Localized labels for the optional directions saved with a request.
extension StoryFilterLabel on StoryFilter {
  /// Names a filter in the interface language.
  String label(AppLocalizations text) => switch (this) {
    StoryFilter.islamic => text.islamicFlavor,
    StoryFilter.funny => text.funnyFlavor,
    StoryFilter.learning => text.learningFlavor,
    StoryFilter.bedtime => text.bedtimeFlavor,
  };

  /// Picture a child recognizes the filter by.
  AppIcon3D get icon => switch (this) {
    StoryFilter.islamic => AppIcon3D.flavorIslamic,
    StoryFilter.funny => AppIcon3D.flavorFunny,
    StoryFilter.learning => AppIcon3D.flavorLearning,
    StoryFilter.bedtime => AppIcon3D.flavorBedtime,
  };
}

/// Compares the same scene in nine media, or one of six adventure worlds.
/// The atlas always uses physical coordinates even in an RTL interface.
class StorySample extends StatelessWidget {
  /// Creates an illustrated, selectable tile with an accessible text label.
  const StorySample({
    required this.index,
    required this.label,
    required this.selected,
    required this.onTap,
    this.isStyle = false,
    super.key,
  });

  /// Physical tile in the atlas.
  final int index;

  /// Localized name.
  final String label;

  /// Whether this tile is active.
  final bool selected;

  /// Disabled while writing.
  final VoidCallback? onTap;

  /// Use the illustrated style previews instead of the adventure atlas.
  final bool isStyle;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final radius = BorderRadius.circular(20);
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: selected ? accent : AppSurfaces.of(context).hairline,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 4),
              color: selected
                  ? accent.withValues(alpha: .42)
                  : AppSurfaces.of(context).night,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            children: [
              Column(
                children: [
                  AspectRatio(
                    aspectRatio: isStyle ? 1 : 1.16,
                    child: isStyle
                        ? Image.asset(
                            IllustrationStyle.values[index].previewAsset,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          )
                        : ClipRect(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: ClipRect(
                                child: Align(
                                  widthFactor: .33,
                                  heightFactor: .495,
                                  alignment: Alignment(
                                    (index % 3) - 1.0,
                                    index < 3 ? -1 : 1,
                                  ),
                                  child: Image.asset(
                                    'assets/brand/adventures.png',
                                    width: 600,
                                    height: 400,
                                    fit: BoxFit.fill,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    color: selected ? accent : AppSurfaces.of(context).tile,
                    constraints: BoxConstraints(
                      minHeight: isStyle
                          ? 12 + MediaQuery.textScalerOf(context).scale(14) * 3
                          : 38,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 3,
                      vertical: 5,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: selected
                            ? Theme.of(context).colorScheme.onPrimary
                            : AppTheme.light,
                      ),
                    ),
                  ),
                ],
              ),
              if (selected)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: accent,
                    child: Icon(
                      AppIcons.approveStory,
                      size: 16,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
