import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/home/home_glass.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/duo_icon.dart';
import 'package:miko_hero/shared/story_card.dart';

/// The book Home offers to open again: its cover, its name, and a play button.
///
/// Nothing about a reading position is stored, so the tile promises nothing
/// about one: it states how long the book is and opens the reader. The words
/// sit under the cover rather than on it, so the picture is all picture.
class HomeKeepReadingTile extends StatelessWidget {
  /// Creates the tile for one unfinished story of the active child.
  const HomeKeepReadingTile({required this.story, super.key});

  /// Story opened when the tile is tapped.
  final StoryBook story;

  /// Cover height, short enough that the title shows without scrolling.
  static const double coverHeight = 176;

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
    return HomeGlass(
      key: const ValueKey<String>('home-keep-reading'),
      onTap: () => context.go('/story/${story.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(height: coverHeight, child: cover),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        text.keepReading,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          // Light enough to read over whatever shows through.
                          color: Color.lerp(
                            colors.primary,
                            AppTheme.light,
                            0.55,
                          ),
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
          ),
        ],
      ),
    );
  }
}

/// The one-tap path to a new story, in glass tinted with the active accent.
class HomeNewStoryTile extends StatelessWidget {
  /// Creates the create-story tile.
  const HomeNewStoryTile({this.tall = false, super.key});

  /// Whether the tile stands beside the book, as tall as it, instead of lying
  /// across the page on its own row.
  final bool tall;

  @override
  /// Sends the family to the existing creation form without pre-filling it.
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // The solid disc is what the play button on the book is too: press here.
    final wand = CircleAvatar(
      radius: tall ? 58 : 34,
      backgroundColor: colors.primary,
      child: DuoIcon(
        AppDuoIcon.create,
        size: tall ? 72 : 42,
        base: AppTheme.light,
        detail: colors.onPrimary,
      ),
    );
    final styles = Theme.of(context).textTheme;
    final words = Text(
      AppLocalizations.of(context).newStory,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: tall ? TextAlign.center : TextAlign.start,
      style: (tall ? styles.headlineSmall : styles.titleLarge)?.copyWith(
        color: AppTheme.light,
        fontWeight: FontWeight.w800,
      ),
    );
    return HomeGlass(
      key: const ValueKey<String>('home-new-story'),
      tint: colors.primary,
      onTap: () => context.go('/create'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: tall
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(child: wand),
                  const SizedBox(height: 16),
                  words,
                ],
              )
            : Row(
                children: <Widget>[
                  wand,
                  const SizedBox(width: 18),
                  Expanded(child: words),
                ],
              ),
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
