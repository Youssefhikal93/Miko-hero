import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/story_artwork.dart';

/// The reader's two look-closer surfaces: a page picker and a picture zoom.
///
/// Both are plain modal questions like the ones in `reader_dialogs.dart`: they
/// take what is current and hand back what the child chose, and neither
/// touches narration or the page position.

/// Lets a child jump to any page by its picture, returning the page's index.
///
/// Returns null when the sheet is dismissed without a choice.
Future<int?> showReaderPagePicker(
  BuildContext context, {
  required StoryBook story,
  required int currentIndex,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    sheetAnimationStyle: _stillWhenAsked(context),
    builder: (context) => _PagePicker(story: story, currentIndex: currentIndex),
  );
}

/// Shows one page picture full screen, pinch-zoomable until dismissed.
Future<void> showPictureZoom(BuildContext context, Uint8List bytes) {
  return showDialog<void>(
    context: context,
    animationStyle: _stillWhenAsked(context),
    builder: (context) => _PictureZoom(bytes: bytes),
  );
}

/// No slide or fade for a child whose device asks for reduced motion.
AnimationStyle? _stillWhenAsked(BuildContext context) {
  return MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null;
}

/// Grid of page thumbnails, the open page ringed in the accent.
class _PagePicker extends StatelessWidget {
  const _PagePicker({required this.story, required this.currentIndex});

  final StoryBook story;
  final int currentIndex;

  @override
  /// Uses as many columns as the width allows so a long book stays short.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final pages = story.content.pages;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(text.choosePage, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Flexible(
            child: GridView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 120,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: pages.length,
              itemBuilder: (context, index) => _Thumbnail(
                story: story,
                page: pages[index],
                index: index,
                count: pages.length,
                open: index == currentIndex,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One page's picture (or story gradient) with its number, tappable.
class _Thumbnail extends ConsumerWidget {
  const _Thumbnail({
    required this.story,
    required this.page,
    required this.index,
    required this.count,
    required this.open,
  });

  final StoryBook story;
  final StoryPage page;
  final int index;
  final int count;
  final bool open;

  @override
  /// Reads the shared page picture cache, so no thumbnail ever shows a spinner.
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = Theme.of(context).colorScheme.primary;
    final bytes = StoryArtwork.pageOf(ref, page);
    final label = AppLocalizations.of(context).pageProgress(index + 1, count);
    void choose() => Navigator.of(context).pop(index);
    return Semantics(
      button: true,
      selected: open,
      label: label,
      excludeSemantics: true,
      onTap: choose,
      child: InkWell(
        key: ValueKey<String>('page-thumbnail-$index'),
        borderRadius: BorderRadius.circular(16),
        onTap: choose,
        child: Container(
          decoration: BoxDecoration(
            gradient: StoryArtwork.gradientOf(story),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: open ? accent : AppSurfaces.of(context).hairline,
              width: open ? 4 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              if (bytes != null)
                Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  cacheWidth: 240,
                  gaplessPlayback: true,
                )
              else
                StoryPlaceholderArt(art: StoryArtwork.placeholderArtOf(story)),
              PositionedDirectional(
                end: 6,
                bottom: 4,
                child: Text(
                  '${page.number}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    shadows: <Shadow>[
                      Shadow(blurRadius: 6, color: AppTheme.night),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-screen picture the child can pinch and drag, with an always-there exit.
class _PictureZoom extends StatelessWidget {
  const _PictureZoom({required this.bytes});

  final Uint8List bytes;

  @override
  /// Keeps the close control inside the safe area, reachable by keyboard.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Dialog.fullscreen(
      backgroundColor: AppTheme.night,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          InteractiveViewer(
            key: const ValueKey<String>('picture-zoom'),
            maxScale: 5,
            child: Image.memory(bytes, fit: BoxFit.contain),
          ),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: SafeArea(
              child: IconButton.filledTonal(
                autofocus: true,
                onPressed: () => Navigator.of(context).pop(),
                tooltip: text.close,
                iconSize: 28,
                icon: const Icon(AppIcons.close),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
