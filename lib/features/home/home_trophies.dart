import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/reading_badge_view.dart';

/// The active child's four trophies, standing beside the greeting.
///
/// Won ones shine, the next one fills a golden ring as stories are finished,
/// and one line says how close it is. The count comes from the child's own
/// finished-story history and nothing here can change it; a tap opens My
/// Kingdom, where each badge is explained.
class HomeTrophies extends StatelessWidget {
  /// Creates the trophy row for one child.
  const HomeTrophies({required this.profile, this.wide = false, super.key});

  /// Child whose finished stories won the trophies.
  final ChildProfile profile;

  /// Whether the row stands beside the greeting instead of under it.
  final bool wide;

  @override
  /// Cheers once every trophy is won, and otherwise points at the next one.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final finished = profile.finishedStoryCount;
    final next = ReadingBadge.nextAfter(finished);
    final message = next == null
        ? text.allBadgesEarned
        : text.storiesToNextTrophy(next.requiredStories - finished);
    final earned = text.readingBadgesEarned(
      ReadingBadge.earnedWith(finished).length,
      ReadingBadge.values.length,
    );
    // Large text needs the whole width, so the line then wraps underneath.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    void open() => context.go('/kingdom');
    return Semantics(
      button: true,
      label: '${text.readingBadgesTitle}: $earned. $message',
      excludeSemantics: true,
      onTap: open,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey<String>('home-reading-badges'),
          borderRadius: BorderRadius.circular(24),
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Wrap(
              spacing: 10,
              runSpacing: 4,
              direction: wide ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: wide
                  ? WrapCrossAlignment.start
                  : WrapCrossAlignment.center,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final badge in ReadingBadge.values)
                      _Trophy(
                        badge: badge,
                        finished: finished,
                        isNext: badge == next,
                        size: wide ? 46 : 38,
                      ),
                  ],
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide
                        ? 230
                        : largeText
                        ? double.infinity
                        : 136,
                  ),
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: next == null
                          ? AppTheme.greetingGold
                          : AppTheme.light,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      // The castle stands right behind these words.
                      shadows: <Shadow>[
                        Shadow(
                          color: AppSurfaces.of(context).night,
                          blurRadius: 8,
                        ),
                        Shadow(
                          color: AppSurfaces.of(context).night,
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One trophy: bright when won, ringed with its progress when it is next.
class _Trophy extends StatelessWidget {
  /// Creates one trophy inside a square of [size].
  const _Trophy({
    required this.badge,
    required this.finished,
    required this.isNext,
    required this.size,
  });

  final ReadingBadge badge;
  final int finished;
  final bool isNext;
  final double size;

  @override
  /// Keeps every trophy in the same square, so the row never shifts.
  Widget build(BuildContext context) {
    final picture = Icon3D(
      readingBadgeIcon(badge),
      size: isNext ? size - 14 : size - 2,
      dimmed: !isNext && !badge.isEarnedWith(finished),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: SizedBox.square(
        dimension: size,
        child: isNext
            ? DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppSurfaces.of(context).sunken.withValues(alpha: 0.7),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CircularProgressIndicator(
                      value: finished / badge.requiredStories,
                      strokeWidth: 4,
                      strokeCap: StrokeCap.round,
                      color: AppTheme.greetingGold,
                      backgroundColor: AppTheme.light.withValues(alpha: 0.28),
                    ),
                    Center(child: picture),
                  ],
                ),
              )
            : Center(child: picture),
      ),
    );
  }
}
