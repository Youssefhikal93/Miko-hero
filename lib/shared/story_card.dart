import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/story_artwork.dart';
import 'package:miko_hero/shared/story_motion.dart';

/// Shape one story takes inside the shared mosaic.
enum StoryCardVariant {
  /// Two-column cover tile: title, page count and date, heart, Demo badge.
  large,

  /// One-column cover tile: the cover, the title, and the heart, Demo badge
  /// and overflow control where the surrounding feature allows any command.
  small,

  /// Book-shaped cover for a big shelf: the title sits under the cover so it
  /// stays readable three to a row on a phone, with the heart and overflow
  /// control on the cover's corners.
  compact,
}

/// Story tile that exposes only observable story actions.
///
/// Every variant is one full-size tap target that opens the story. The
/// secondary commands the surrounding feature allows live behind a single
/// overflow menu on both
/// shapes, so the tile face stays a book cover. The card never decides which
/// commands exist: the feature does, by passing them in [StoryCardActions].
class StoryCard extends StatelessWidget {
  /// Creates a book tile with the actions allowed by its surrounding feature.
  const StoryCard({
    required this.story,
    required this.actions,
    this.variant = StoryCardVariant.large,
    this.seriesVolume,
    super.key,
  });

  /// Volume number printed as a small "Book N" label; null for a book that is
  /// not part of a series.
  final int? seriesVolume;

  /// Story represented by the tile.
  final StoryBook story;

  /// Commands exposed by the current library, review, or home surface.
  final StoryCardActions actions;

  /// Shape this tile takes in its mosaic.
  final StoryCardVariant variant;

  /// Height of a two-column cover tile.
  static const double largeHeight = 188;

  /// Height of a one-column cover tile.
  static const double smallHeight = 158;

  @override
  /// Renders the requested shape without changing what the story can do.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return StoryHover(
      child: switch (variant) {
        StoryCardVariant.large => _large(context, text),
        StoryCardVariant.small => _small(context),
        StoryCardVariant.compact => _compact(context),
      },
    );
  }

  /// Builds the cover tile that carries the full story identity.
  Widget _large(BuildContext context, AppLocalizations text) {
    return _StoryTileSurface(
      height: largeHeight,
      onTap: actions.open,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          StoryCoverArt(story: story),
          const _CoverScrim(),
          const BookSpine(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: <Widget>[
                if (_isDemo || seriesVolume != null)
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: _badges(),
                  ),
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (story.isFavorite) const _FavoriteHeart(size: 22),
                      if (_hasSecondaryActions)
                        _StoryOverflowMenu(
                          story: story,
                          actions: actions,
                          color: AppTheme.onCover,
                        ),
                    ],
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        story.content.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.onCover,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _meta(context, text),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.coverCaption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the compact cover tile used for the books behind the newest one.
  Widget _small(BuildContext context) {
    return _StoryTileSurface(
      height: smallHeight,
      onTap: actions.open,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          StoryCoverArt(story: story),
          const _CoverScrim(),
          const BookSpine(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Text(
                story.content.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: AppTheme.onCover),
              ),
            ),
          ),
          if (_hasSecondaryActions)
            PositionedDirectional(
              top: 4,
              start: 12,
              end: 2,
              child: Row(
                children: <Widget>[
                  Expanded(
                    // Very large type shrinks the badge instead of the cover.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: _badges(),
                    ),
                  ),
                  if (story.isFavorite) const _FavoriteHeart(size: 20),
                  _StoryOverflowMenu(
                    story: story,
                    actions: actions,
                    color: AppTheme.onCover,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the small book used once a shelf holds many books.
  ///
  /// The cover keeps one book shape (the same artwork every other cover uses)
  /// and the title is printed beneath it, so a narrow tile never hides it.
  Widget _compact(BuildContext context) {
    return Semantics(
      container: true,
      label: story.content.title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: actions.open,
          borderRadius: BorderRadius.circular(storyTileRadius),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(compactCoverRadius),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: AppTheme.coverShadow,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(compactCoverRadius),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        StoryCoverArt(story: story),
                        const BookSpine(),
                        if (story.isFavorite)
                          const PositionedDirectional(
                            bottom: 4,
                            start: 10,
                            child: _FavoriteHeart(size: 18),
                          ),
                        if (seriesVolume != null)
                          PositionedDirectional(
                            top: 8,
                            start: 12,
                            child: SeriesVolumeLabel(volume: seriesVolume!),
                          ),
                        if (_hasSecondaryActions)
                          PositionedDirectional(
                            top: 2,
                            end: 2,
                            child: _StoryOverflowMenu(
                              story: story,
                              actions: actions,
                              color: AppTheme.onCover,
                              compact: true,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                story.content.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(height: 1.15),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The small labels printed on a cover: Demo and the series volume.
  Widget _badges() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (_isDemo) const StoryDemoBadge(),
        if (_isDemo && seriesVolume != null) const SizedBox(width: 6),
        if (seriesVolume != null) SeriesVolumeLabel(volume: seriesVolume!),
      ],
    );
  }

  /// Corner radius of a compact cover.
  static const double compactCoverRadius = 12;

  /// Reads the story's length and age the way the shelf refers to a book.
  String _meta(BuildContext context, AppLocalizations text) {
    final pages = text.storyPageCount(story.content.pages.length);
    final created = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    ).format(story.createdAt.toLocal());
    return '$pages · $created';
  }

  /// Whether the surrounding feature allows anything besides opening the book.
  bool get _hasSecondaryActions => actions.secondaryCommands.isNotEmpty;

  /// Whether this book is offline sample content rather than written prose.
  bool get _isDemo => !BridgeStoryProvenance.marksStory(story);
}

/// Observable story-card commands grouped to keep widget construction stable.
class StoryCardActions {
  /// Creates actions supported by the card's current feature surface.
  const StoryCardActions({
    required this.open,
    this.delete,
    this.favorite,
    this.collections,
    this.share,
    this.illustrate,
    this.continueStory,
    this.series,
    this.translate,
  });

  /// Starts the next volume of the story when the parent surface allows it.
  final VoidCallback? continueStory;

  /// Lists every book of the story's series when it has more than one.
  final VoidCallback? series;

  /// Opens the approved reader or parent draft review.
  final VoidCallback open;

  /// Permanently deletes the story when the parent surface allows it.
  final VoidCallback? delete;

  /// Toggles the child-facing favorite marker when available.
  final VoidCallback? favorite;

  /// Opens parent-managed collection labels when available.
  final VoidCallback? collections;

  /// Saves the story as an encrypted single-story file when available.
  final VoidCallback? share;

  /// Asks the paired PC to draw this story's page pictures when available.
  final VoidCallback? illustrate;

  /// Opens the parent-gated second-language editor when available.
  final VoidCallback? translate;

  /// Every allowed command except opening, in one deliberate menu order.
  ///
  /// The favorite marker comes first because it is the one command a child
  /// uses, and deletion comes last because it is the one that cannot be
  /// undone. A feature that allows nothing here gets no overflow control at
  /// all rather than an empty menu.
  List<StoryCardCommand> get secondaryCommands {
    return <StoryCardCommand>[
      if (favorite != null)
        StoryCardCommand(kind: StoryCardCommandKind.favorite, run: favorite!),
      if (collections != null)
        StoryCardCommand(
          kind: StoryCardCommandKind.collections,
          run: collections!,
        ),
      if (series != null)
        StoryCardCommand(kind: StoryCardCommandKind.series, run: series!),
      if (continueStory != null)
        StoryCardCommand(
          kind: StoryCardCommandKind.continueStory,
          run: continueStory!,
        ),
      if (illustrate != null)
        StoryCardCommand(
          kind: StoryCardCommandKind.illustrate,
          run: illustrate!,
        ),
      if (translate != null)
        StoryCardCommand(kind: StoryCardCommandKind.translate, run: translate!),
      if (share != null)
        StoryCardCommand(kind: StoryCardCommandKind.share, run: share!),
      if (delete != null)
        StoryCardCommand(kind: StoryCardCommandKind.delete, run: delete!),
    ];
  }
}

/// Secondary story command a feature allowed, and what it is.
enum StoryCardCommandKind {
  /// Toggles the child-facing favorite marker.
  favorite,

  /// Opens the parent-gated collection editor.
  collections,

  /// Lists the books of this story's series.
  series,

  /// Opens the story form for the next volume, behind the parent gate.
  continueStory,

  /// Asks the paired PC for this story's pictures.
  illustrate,

  /// Opens the parent-gated second-language editor.
  translate,

  /// Writes the parent-gated encrypted single-story file.
  share,

  /// Deletes the story behind the parent gate.
  delete,
}

/// One entry of the overflow menu: what it is and the command it runs.
class StoryCardCommand {
  /// Pairs a command kind with the callback its feature supplied.
  const StoryCardCommand({required this.kind, required this.run});

  /// Which of the secondary commands this entry is.
  final StoryCardCommandKind kind;

  /// The feature's callback, run unchanged so gating stays where it lives.
  final VoidCallback run;
}

/// The one overflow control both tiles carry.
class _StoryOverflowMenu extends StatelessWidget {
  /// Creates a menu over the commands the feature allowed.
  const _StoryOverflowMenu({
    required this.story,
    required this.actions,
    this.color = AppTheme.frost,
    this.compact = false,
  });

  /// Whether the control is the small dark disc used on a compact cover.
  final bool compact;

  /// Story every listed command applies to.
  final StoryBook story;

  /// Commands allowed by the surrounding feature.
  final StoryCardActions actions;

  /// Ink the control is drawn in, lighter when it sits on cover artwork.
  final Color color;

  @override
  /// Lists allowed commands only, and runs each one exactly as it was given.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return PopupMenuButton<StoryCardCommand>(
      tooltip: text.moreStoryActions,
      padding: EdgeInsets.zero,
      iconSize: compact ? 20 : 24,
      style: compact
          ? IconButton.styleFrom(backgroundColor: AppTheme.coverPill)
          : null,
      icon: Icon(AppIcons.moreActions, color: color),
      onSelected: (command) => command.run(),
      itemBuilder: (context) => <PopupMenuEntry<StoryCardCommand>>[
        for (final command in actions.secondaryCommands)
          PopupMenuItem<StoryCardCommand>(
            value: command,
            child: Row(
              children: <Widget>[
                Icon(_iconFor(command.kind), size: 20),
                const SizedBox(width: 12),
                // A menu is only as wide as the longest label it can show, so
                // the label wraps instead of running past its own edge.
                Expanded(child: Text(_labelFor(text, command.kind))),
              ],
            ),
          ),
      ],
    );
  }

  /// Keeps every command recognizable by the icon it had on the card face.
  IconData _iconFor(StoryCardCommandKind kind) {
    return switch (kind) {
      StoryCardCommandKind.favorite =>
        story.isFavorite ? AppIcons.favourite : AppIcons.notFavourite,
      StoryCardCommandKind.collections => AppIcons.collection,
      StoryCardCommandKind.series => AppIcons.stories,
      StoryCardCommandKind.continueStory => AppIcons.sparkle,
      StoryCardCommandKind.illustrate => AppIcons.illustrate,
      StoryCardCommandKind.translate => AppIcons.language,
      StoryCardCommandKind.share => AppIcons.storyFile,
      StoryCardCommandKind.delete => AppIcons.delete,
    };
  }

  /// Reuses the wording each command already had as an icon tooltip.
  String _labelFor(AppLocalizations text, StoryCardCommandKind kind) {
    return switch (kind) {
      StoryCardCommandKind.favorite =>
        story.isFavorite ? text.removeFavorite : text.addFavorite,
      StoryCardCommandKind.collections => text.manageCollections,
      StoryCardCommandKind.series => text.moreOfThisStory,
      StoryCardCommandKind.continueStory => text.continueStory,
      StoryCardCommandKind.illustrate => text.illustrateStory,
      StoryCardCommandKind.translate => text.translateStoryAction,
      StoryCardCommandKind.share => text.shareStoryFile,
      StoryCardCommandKind.delete => text.delete,
    };
  }
}

/// Shared tile body: one rounded surface whose whole face opens the story.
class _StoryTileSurface extends StatelessWidget {
  /// Creates a tile of fixed [height] around [child].
  const _StoryTileSurface({
    required this.height,
    required this.onTap,
    required this.child,
  });

  /// Height the tile keeps so mosaic rows line up.
  final double height;

  /// The story-opening command, which owns the whole tile.
  final VoidCallback onTap;

  /// Tile content drawn inside the clipped surface.
  final Widget child;

  @override
  /// Keeps the open action a full-size tap target on every variant.
  Widget build(BuildContext context) {
    return Material(
      color: AppSurfaces.of(context).tile,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(storyTileRadius),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(height: height, child: child),
      ),
    );
  }
}

/// A soft spine down a cover's leading edge: one dark band and a thin light
/// line, in translucent black and white so it suits every theme and artwork.
class BookSpine extends StatelessWidget {
  /// Creates the spine overlay; place it inside a stack that fills the cover.
  const BookSpine({super.key});

  @override
  /// Paints the band on the start side, mirrored for right-to-left.
  Widget build(BuildContext context) {
    return const PositionedDirectional(
      top: 0,
      bottom: 0,
      start: 0,
      width: 9,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: AppTheme.bookSpine),
        ),
      ),
    );
  }
}

/// The favourite marker a story carries once a child has starred it.
class _FavoriteHeart extends StatelessWidget {
  /// Creates the heart at the size its tile has room for.
  const _FavoriteHeart({required this.size});

  /// Glyph size in logical pixels.
  final double size;

  @override
  /// White on the same dark disc as the menu, so it reads on any cover.
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppTheme.coverPill,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.28),
          child: Icon(AppIcons.favourite, size: size, color: AppTheme.onCover),
        ),
      ),
    );
  }
}

/// The small "Book N" label a cover carries when its story is a series.
class SeriesVolumeLabel extends StatelessWidget {
  /// Creates the label for volume [volume].
  const SeriesVolumeLabel({required this.volume, super.key});

  /// One-based volume number.
  final int volume;

  @override
  /// Renders the localized label on the same dark pill as the Demo badge.
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('series-volume-label'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.coverPill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        AppLocalizations.of(context).seriesBookLabel(volume),
        style: AppTheme.badgeLabel,
      ),
    );
  }
}

/// Darkening wash between cover artwork and the text printed on it.
class _CoverScrim extends StatelessWidget {
  /// Creates the shared bottom-weighted scrim.
  const _CoverScrim();

  @override
  /// Keeps a title readable over whatever the PC happened to draw.
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(gradient: AppTheme.coverScrim),
    );
  }
}

/// Labels demo stories so sample content cannot pass as AI output.
///
/// Bridge-generated stories carry no badge: their text is real AI output
/// whether the PC has drawn their pictures yet or not.
class StoryDemoBadge extends StatelessWidget {
  /// Creates the demo badge in its one shared size.
  const StoryDemoBadge({super.key});

  @override
  /// Renders the localized badge on a dark, always-legible pill.
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.coverPill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        AppLocalizations.of(context).demoBadge,
        style: AppTheme.badgeLabel,
      ),
    );
  }
}

/// Story cover: the book's own first picture once the PC has drawn one.
///
/// Until then, and always for demo content, the deterministic gradient stands
/// in for it. Used by the parent review screen, which shows one book at a
/// time; the mosaic tiles compose the same artwork themselves.
class StoryCover extends StatelessWidget {
  /// Creates a cover for the supplied story.
  const StoryCover({required this.story, required this.height, super.key});

  /// Story whose first page, title, and style define the cover.
  final StoryBook story;

  /// Vertical cover extent in logical pixels.
  final double height;

  @override
  /// Makes demo artwork unmistakable while preserving the final layout.
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          StoryCoverArt(story: story),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Stack(
              children: <Widget>[
                const Align(
                  alignment: Alignment.topRight,
                  child: Icon(
                    AppIcons.sparkle,
                    color: AppTheme.onCoverMuted,
                    size: 28,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (!BridgeStoryProvenance.marksStory(story)) ...<Widget>[
                        const StoryDemoBadge(),
                        const SizedBox(height: 10),
                      ],
                      Text(
                        story.content.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.onCover,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                    ],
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

/// Cover artwork alone: the drawn picture when there is one, else a gradient.
///
/// A real drawn cover is deliberately darkened rather than shown at full
/// strength, because a title, a badge and a heart sit on top of it and have to
/// stay readable over whatever the PC happened to draw.
class StoryCoverArt extends ConsumerWidget {
  /// Creates the artwork layer of one story's cover.
  const StoryCoverArt({required this.story, this.shaded = true, super.key});

  /// Story whose first page and style define the artwork.
  final StoryBook story;

  /// Whether a drawn cover is dimmed for words printed over it.
  final bool shaded;

  @override
  /// Paints the cached page image over its stable fallback gradient.
  Widget build(BuildContext context, WidgetRef ref) {
    final cover = StoryArtwork.coverOf(ref, story);
    final portrait = StoryArtwork.ownCoverOf(ref, story) != null;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(gradient: StoryArtwork.gradientOf(story)),
        ),
        if (cover != null)
          _coverImage(cover, portrait: portrait)
        else
          // No drawn picture yet: the book's own bundled cover stands in.
          // Positioned, so a tile measuring its natural height skips it.
          Positioned.fill(
            child: StoryPlaceholderArt(
              art: StoryArtwork.placeholderArtOf(story),
            ),
          ),
      ],
    );
  }

  /// Paints the drawn cover behind the tile content, dimmed for readability.
  ///
  /// A dedicated cover is a 2:3 portrait with the hero's face about a quarter
  /// of the way down, so a wide tile that shows only a band of it is aimed at
  /// the face rather than the middle.
  Widget _coverImage(Uint8List bytes, {required bool portrait}) {
    return Image.memory(
      bytes,
      key: const ValueKey<String>('story-cover-image'),
      fit: BoxFit.cover,
      alignment: portrait ? const Alignment(0, -0.5) : Alignment.center,
      color: shaded ? AppTheme.coverShade : null,
      colorBlendMode: shaded ? BlendMode.darken : null,
      gaplessPlayback: true,
    );
  }
}
