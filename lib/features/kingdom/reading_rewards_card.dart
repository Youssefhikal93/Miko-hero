import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/reading_badge_view.dart';

/// Earned reading badges and progress toward the next one for one child.
///
/// Shows counts only. There is deliberately no streak, calendar, or daily goal,
/// so a week without reading never takes anything away from a child.
class ReadingRewardsCard extends StatelessWidget {
  /// Creates the reward summary for the active My Kingdom profile.
  const ReadingRewardsCard({required this.profile, super.key});

  /// Active child whose finished stories produced these badges.
  final ChildProfile profile;

  @override
  /// Renders the finished count, every badge, and the next milestone.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final finished = profile.finishedStoryCount;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon3D(AppIcon3D.trophy, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        text.readingBadgesTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(text.storiesFinished(finished)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: ReadingBadge.values
                  .map((badge) {
                    return Expanded(child: _badge(context, text, badge));
                  })
                  .toList(growable: false),
            ),
            const SizedBox(height: 18),
            ..._progress(context, text, finished),
          ],
        ),
      ),
    );
  }

  /// Builds one badge that shows plainly whether it is earned yet.
  Widget _badge(
    BuildContext context,
    AppLocalizations text,
    ReadingBadge badge,
  ) {
    final earned = badge.isEarnedWith(profile.finishedStoryCount);
    final name = readingBadgeName(text, badge);
    return Semantics(
      key: ValueKey<String>('reading-badge-${badge.name}'),
      label: name,
      checked: earned,
      child: Column(
        children: <Widget>[
          Icon3D(readingBadgeIcon(badge), size: 56, dimmed: !earned),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.caption.copyWith(
                color: earned ? AppTheme.light : AppTheme.mutedDeep,
                fontWeight: earned ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Describes the next milestone, or celebrates a complete collection.
  List<Widget> _progress(
    BuildContext context,
    AppLocalizations text,
    int finished,
  ) {
    final next = ReadingBadge.nextAfter(finished);
    if (next == null) {
      return <Widget>[Text(text.allBadgesEarned)];
    }
    return <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          value: finished / next.requiredStories,
          minHeight: 12,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        text.nextBadgeProgress(
          next.requiredStories - finished,
          readingBadgeName(text, next),
        ),
      ),
    ];
  }
}
