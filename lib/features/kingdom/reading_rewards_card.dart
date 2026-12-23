import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/features/kingdom/kingdom_scenery_view.dart';
import 'package:miko_hero/features/kingdom/kingdom_style_card.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/reading_badge_view.dart';

/// Earned reading badges and progress toward the next one for one child.
///
/// Shows counts only. There is deliberately no streak, calendar, or daily goal,
/// so a week without reading never takes anything away from a child. Scenery
/// won by the badges sits below: the pieces already won, and only the single
/// next one still to win.
class ReadingRewardsCard extends ConsumerWidget {
  /// Creates the reward summary for the active My Kingdom profile.
  const ReadingRewardsCard({required this.profile, super.key});

  /// Active child whose finished stories produced these badges.
  final ChildProfile profile;

  @override
  /// Renders the finished count, every badge, and the next milestone.
  Widget build(BuildContext context, WidgetRef ref) {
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
            const SizedBox(height: 22),
            _scenery(context, ref, text, finished),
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

  /// The scenery won so far, plus the one next piece shown locked.
  Widget _scenery(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations text,
    int finished,
  ) {
    final theme = profile.kingdomTheme;
    final chosen = KingdomScenery.shown(theme.scenery, finished);
    final next = KingdomScenery.nextAfter(finished);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(text.sceneryTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final scenery in KingdomScenery.unlockedWith(finished))
              SizedBox(
                width: 76,
                height: 56,
                child: KingdomChoice(
                  key: ValueKey<String>('scenery-${scenery.name}'),
                  selected: chosen == scenery,
                  label: kingdomSceneryName(text, scenery),
                  onTap: () => _choose(context, ref, scenery),
                  child: scenery == KingdomScenery.none
                      ? const Center(child: Icon(AppIcons.close))
                      : KingdomSceneryView(scenery: scenery),
                ),
              ),
            if (next != null)
              SizedBox(
                width: 76,
                height: 56,
                child: KingdomChoice(
                  key: ValueKey<String>('scenery-locked-${next.name}'),
                  selected: false,
                  label: text.sceneryLocked(kingdomSceneryName(text, next)),
                  onTap: () {},
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Opacity(
                        opacity: 0.35,
                        child: KingdomSceneryView(scenery: next),
                      ),
                      const Center(child: Icon(AppIcons.lock)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (next != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(text.sceneryNext(kingdomSceneryName(text, next))),
        ],
      ],
    );
  }

  /// Saves the chosen scenery for this child alone.
  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    KingdomScenery scenery,
  ) async {
    final text = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(profileControllerProvider)
          .setKingdomTheme(
            profile.id,
            profile.kingdomTheme.withScenery(scenery),
          );
    } on Exception {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    }
  }
}
