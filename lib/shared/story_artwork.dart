import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/shared/adventure_ideas.dart';

/// Every story's artwork: the picture the PC drew, or the colours standing in.
///
/// One table decides what a book looks like before ComfyUI has drawn it, and
/// one lookup decides whether it has. The shelf tile, the reader page and the
/// creation form's style swatch all read them here, so the swatch a parent taps
/// is the artwork the story comes back wearing.
abstract final class StoryArtwork {
  /// Placeholder colours of one illustration style for one hero.
  ///
  /// The single hue table. Ordered as the gradient paints them, so the list is
  /// directly comparable between the swatch, the cover and the page.
  static List<Color> placeholderColors(
    IllustrationStyle style,
    ChildGender gender,
  ) {
    final primary = AppTheme.primaryFor(gender);
    final secondary = AppTheme.secondaryFor(gender);
    return switch (style) {
      IllustrationStyle.pictureBook => <Color>[primary, secondary],
      IllustrationStyle.watercolor => <Color>[
        secondary,
        primary.withValues(alpha: 0.78),
      ],
      // The violet is a palette decision, not an artwork-private one: the
      // redesign reference paints its own cover placeholders with it. It is
      // [AppTheme.violet] rather than [AppTheme.purple] so a parent choosing a
      // purple kingdom cannot repaint a story's artwork.
      IllustrationStyle.colorful3d => <Color>[
        primary,
        secondary,
        AppTheme.violet,
      ],
      // The looks under evaluation reuse the hero's two accents until each
      // is offered with a sample picture of its own.
      IllustrationStyle.classicWatercolor => <Color>[
        secondary.withValues(alpha: 0.7),
        primary.withValues(alpha: 0.55),
      ],
      IllustrationStyle.paperCutout => <Color>[primary, secondary, primary],
      IllustrationStyle.coloredPencil => <Color>[
        primary.withValues(alpha: 0.85),
        secondary.withValues(alpha: 0.85),
      ],
      IllustrationStyle.cozy3d => <Color>[
        secondary,
        primary,
        primary.withValues(alpha: 0.7),
      ],
      IllustrationStyle.scandinavian => <Color>[secondary, primary],
      IllustrationStyle.arabicStorybook => <Color>[primary, AppTheme.violet],
    };
  }

  /// Placeholder gradient of one illustration style for one hero.
  static LinearGradient placeholderGradient(
    IllustrationStyle style,
    ChildGender gender,
  ) {
    return LinearGradient(colors: placeholderColors(style, gender));
  }

  /// Placeholder gradient [story] falls back to on every surface showing it.
  static LinearGradient gradientOf(StoryBook story) {
    final request = story.content.request;
    return placeholderGradient(request.presentation.style, request.gender);
  }

  /// Colours the creation form previews one illustration style with.
  ///
  /// The same table the story will be painted from, so a girl no longer taps a
  /// cyan card and receives rose artwork. A request with no hero chosen yet has
  /// no gender either, and previews the neutral palette it would produce.
  static List<Color> swatchFor(IllustrationStyle style, ChildGender? gender) {
    return placeholderColors(style, gender ?? ChildGender.unspecified);
  }

  /// The bundled picture a book without drawn pictures wears as its cover.
  ///
  /// The one decision, shared by every surface that shows a cover: the world
  /// the story is set in when it can be recognised (its theme text is one of
  /// the six world ideas in any interface language, or it is flavoured
  /// bedtime or Islamic), else the style tile of a non-default illustration
  /// style, else one of the six worlds picked by a stable hash of the id. A
  /// hash of the id also tilts the colours and may mirror the picture, so
  /// books of one world still differ, and the same book never changes.
  static CoverPlaceholder placeholderArtOf(StoryBook story) {
    final request = story.content.request;
    final hash = _stableHash(story.id);
    final world =
        AdventureIdeas.worldOf(request.prompt.theme) ??
        (request.prompt.filters.contains(StoryFilter.bedtime)
            ? 5
            : request.prompt.filters.contains(StoryFilter.islamic)
            ? 0
            : null);
    final style = request.presentation.style;
    final CoverAtlas atlas;
    final int tile;
    if (world != null) {
      atlas = CoverAtlas.adventures;
      tile = world;
    } else if (IllustrationStyle.bridgeStyles.contains(style) &&
        style != IllustrationStyle.pictureBook) {
      // Only the original styles have fallback tiles in this atlas.
      atlas = CoverAtlas.styles;
      tile = style.index;
    } else {
      atlas = CoverAtlas.adventures;
      tile = hash % 6;
    }
    const hues = <double>[0, 28, -28, 56, -56];
    final variant = hash ~/ 6;
    return CoverPlaceholder(
      atlas: atlas,
      tile: tile,
      hueDegrees: hues[variant % hues.length],
      mirrored: (variant ~/ hues.length).isOdd,
    );
  }

  /// FNV-1a over the id, so a book keeps its cover on every device and run.
  static int _stableHash(String id) {
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  /// Cached bytes of [story]'s cover picture, or null while it has none.
  ///
  /// The book's dedicated cover when one was drawn and is on this device, else
  /// the first page's picture. A book with neither (older books, demo books, a
  /// cover that failed) resolves to no bytes and keeps its bundled art.
  static Uint8List? coverOf(WidgetRef ref, StoryBook story) {
    final drawn = ownCoverOf(ref, story);
    if (drawn != null) return drawn;
    final pages = story.content.pages;
    if (pages.isEmpty) return null;
    return pageOf(ref, pages.first);
  }

  /// Cached bytes of [story]'s dedicated cover only, or null when it has none
  /// here: no fallback to a page, so a parent sees what really is the cover.
  static Uint8List? ownCoverOf(WidgetRef ref, StoryBook story) {
    final coverId = story.content.coverId;
    if (coverId == null) return null;
    return ref.watch(illustrationBytesProvider(coverId)).value;
  }

  /// Cached bytes of one page's picture, or null while it has none.
  ///
  /// Watches the shared per-page provider, so one finished download repaints
  /// exactly the surfaces showing that page.
  static Uint8List? pageOf(WidgetRef ref, StoryPage page) {
    final provenance = BridgeStoryProvenance.fromSceneDescription(
      page.sceneDescription,
    );
    if (provenance == null) return null;
    return ref
        .watch(illustrationBytesProvider(provenance.illustrationId))
        .value;
  }
}

/// Which bundled atlas a picture-less cover is cut from.
enum CoverAtlas {
  /// Six adventure worlds, three across and two down.
  adventures('assets/brand/adventures.png', 1536, 1024, 3, <double>[
    0.4,
    0.42,
    0.42,
    0.26,
    0.42,
    0.5,
  ]),

  /// The same fox in the three illustration styles, side by side.
  styles('assets/brand/styles.png', 2172, 724, 3, <double>[0.5, 0.5, 0.5]);

  const CoverAtlas(
    this.asset,
    this.width,
    this.height,
    this.columns,
    this.focus,
  );

  /// Bundled image path.
  final String asset;

  /// Pixel width of the whole atlas.
  final int width;

  /// Pixel height of the whole atlas.
  final int height;

  /// Square tiles per row.
  final int columns;

  /// How far down each tile its face or main subject sits, 0 to 1.
  final List<double> focus;

  /// Side of one square tile in atlas pixels.
  double get tileSide => width / columns;
}

/// One stable choice of bundled cover picture; see
/// [StoryArtwork.placeholderArtOf].
class CoverPlaceholder {
  /// Creates the choice of [tile] in [atlas] with its tint and mirroring.
  const CoverPlaceholder({
    required this.atlas,
    required this.tile,
    this.hueDegrees = 0,
    this.mirrored = false,
  });

  /// Atlas the picture is cut from.
  final CoverAtlas atlas;

  /// Tile number, row by row from the top left.
  final int tile;

  /// Hue turn applied so books of one world differ.
  final double hueDegrees;

  /// Whether the picture is flipped left to right.
  final bool mirrored;

  @override
  bool operator ==(Object other) =>
      other is CoverPlaceholder &&
      other.atlas == atlas &&
      other.tile == tile &&
      other.hueDegrees == hueDegrees &&
      other.mirrored == mirrored;

  @override
  int get hashCode => Object.hash(atlas, tile, hueDegrees, mirrored);
}

/// Paints a [CoverPlaceholder] to fill its box, cropped inside its square tile
/// so a wide or tall cover never shows a neighbouring tile. A wide box is
/// aimed at the tile's own subject, so it never cuts through a face.
class StoryPlaceholderArt extends StatelessWidget {
  /// Creates the picture for [art].
  const StoryPlaceholderArt({required this.art, super.key});

  /// Which tile, tint and orientation to paint.
  final CoverPlaceholder art;

  @override
  /// Scales the atlas so the tile covers the box, then crops to the box.
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final atlas = art.atlas;
        final side = math.max(box.maxWidth, box.maxHeight);
        final scale = side / atlas.tileSide;
        final column = art.tile % atlas.columns;
        final row = art.tile ~/ atlas.columns;
        final top = (box.maxHeight / 2 - atlas.focus[art.tile] * side).clamp(
          box.maxHeight - side,
          0.0,
        );
        final picture = ClipRect(
          child: Stack(
            children: <Widget>[
              Positioned(
                left: (box.maxWidth - side) / 2 - column * side,
                top: top - row * side,
                width: atlas.width * scale,
                height: atlas.height * scale,
                child: Image.asset(
                  atlas.asset,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stack) =>
                      const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        );
        Widget result = art.hueDegrees == 0
            ? picture
            : ColorFiltered(
                colorFilter: ColorFilter.matrix(_hueMatrix(art.hueDegrees)),
                child: picture,
              );
        if (art.mirrored) {
          result = Transform.flip(flipX: true, child: result);
        }
        return result;
      },
    );
  }

  /// Colour matrix turning every hue by [degrees], brightness preserved.
  static List<double> _hueMatrix(double degrees) {
    final r = degrees * math.pi / 180;
    final c = math.cos(r);
    final s = math.sin(r);
    return <double>[
      0.213 + c * 0.787 - s * 0.213,
      0.715 - c * 0.715 - s * 0.715,
      0.072 - c * 0.072 + s * 0.928,
      0,
      0,
      0.213 - c * 0.213 + s * 0.143,
      0.715 + c * 0.285 + s * 0.140,
      0.072 - c * 0.072 - s * 0.283,
      0,
      0,
      0.213 - c * 0.213 - s * 0.787,
      0.715 - c * 0.715 + s * 0.715,
      0.072 + c * 0.928 + s * 0.072,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];
  }
}
