import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/home/home_glass.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/story_card.dart';

/// The book Home offers to open again: its cover, its name, and a play button.
///
/// Nothing about a reading position is stored, so the tile promises nothing
/// about one: it states how long the book is and opens the reader. The words
/// sit under the cover rather than on it, so the picture is all picture.
class HomeKeepReadingTile extends StatelessWidget {
  /// Creates the tile for one unfinished story of the active child.
  const HomeKeepReadingTile({
    required this.story,
    this.wide = false,
    super.key,
  });

  /// Story opened when the tile is tapped.
  final StoryBook story;

  /// Whether the tile spans a wide page, with the cover beside the words
  /// instead of above them, so a full-width cover is not stretched thin.
  final bool wide;

  /// Cover height, short enough that the title shows without scrolling.
  static const double coverHeight = 176;

  /// Least height of the whole tile on a wide page, where it takes the full width.
  static const double wideHeight = 220;

  @override
  /// Keeps the whole book one tap target that opens the reader.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final cover = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        StoryCoverArt(story: story, shaded: false),
        if (!BridgeStoryProvenance.marksStory(story))
          const PositionedDirectional(
            top: 14,
            start: 14,
            child: StoryDemoBadge(),
          ),
      ],
    );
    final details = Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  text.keepReading,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    // Light enough to read over whatever shows through.
                    color: Color.lerp(colors.primary, AppTheme.light, 0.55),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  story.content.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(height: 1.2),
                ),
                const SizedBox(height: 4),
                Text(
                  text.storyPageCount(story.content.pages.length),
                  style: AppTheme.caption.copyWith(color: AppTheme.light),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 30,
            backgroundColor: colors.primary,
            child: Icon(
              AppIcons.narrationPlay,
              size: 38,
              color: colors.onPrimary,
            ),
          ),
        ],
      ),
    );
    return HomeGlass(
      key: const ValueKey<String>('home-keep-reading'),
      onTap: () => context.go('/story/${story.id}'),
      child: wide
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: wideHeight),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(flex: 3, child: cover),
                    Expanded(flex: 2, child: details),
                  ],
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(height: coverHeight, child: cover),
                details,
              ],
            ),
    );
  }
}

/// The parent's row of stories no child can read yet.
///
/// Shown only while drafts exist, and its tap leads to the review route, which
/// is where the parent gate already lives.
class HomeDraftsRow extends StatelessWidget {
  /// Creates the row for a family with [draftCount] stories awaiting review.
  const HomeDraftsRow({required this.draftCount, super.key});

  /// Number of generated stories still waiting for a parent decision.
  final int draftCount;

  @override
  /// Says who the row is for, so a child is never puzzled by it.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return HomeGlass(
      key: const ValueKey<String>('home-drafts-waiting'),
      onTap: () => context.go('/review'),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                AppIcons.factCheck,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    text.draftsWaitingForReview(draftCount),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    text.draftsWaitingHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.caption.copyWith(color: AppTheme.light),
                  ),
                ],
              ),
            ),
            const Icon(AppIcons.forward, color: AppTheme.mutedDeep),
          ],
        ),
      ),
    );
  }
}
