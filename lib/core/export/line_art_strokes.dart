import 'dart:math' as math;
import 'dart:typed_data';

import 'package:miko_hero/core/export/line_art_neighborhood.dart';

/// Thins [edges] to the crest of each edge and returns the result.
///
/// A strong edge is several pixels wide; only the pixels where it is steepest
/// keep their strength, the rest become 0. [across] holds, for every pixel, the
/// index distance to its neighbour straight across the edge. [tick] is awaited
/// after every row.
Future<Float32List> edgeCrests(
  Float32List edges,
  Int32List across,
  int width,
  int height,
  Future<void> Function() tick,
) async {
  final crests = Float32List(edges.length);
  for (var y = 1; y < height - 1; y++) {
    for (var x = 1; x < width - 1; x++) {
      final i = y * width + x;
      final edge = edges[i];
      final step = across[i];
      if (edge > 0 && edge >= edges[i - step] && edge > edges[i + step]) {
        crests[i] = edge;
      }
    }
    await tick();
  }
  return crests;
}

/// Share of crest pixels around a point from which it counts as texture, and
/// from which that texture is fully weakened. One outline fills about 0.04.
const _textureFrom = 0.12;
const _textureFull = 0.22;

/// How much further than others a crest inside full texture must stand out.
const _textureLoss = 0.6;

/// Weakens [crests] where they are packed together, as in fur, knitting and
/// foliage, so those print as a few strokes and not as a black scribble.
///
/// Crests under [least] are too weak to be drawn and are not counted. [tick]
/// is awaited after every row.
Future<void> softenTexture(
  Float32List crests,
  int width,
  int height, {
  required double least,
  required Future<void> Function() tick,
}) async {
  final crowd = await LineArtNeighborhood.average(
    (i) => crests[i] >= least ? 1 : 0,
    width,
    height,
    share: 0.012,
    tick: tick,
  );
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final i = y * width + x;
      if (crests[i] < least) continue;
      final texture =
          (crowd.at(x, y) - _textureFrom) / (_textureFull - _textureFrom);
      if (texture > 0) crests[i] /= 1 + _textureLoss * math.min(1, texture);
    }
    await tick();
  }
}

/// Draws every [ink] pixel of [mask] with one pen, so all lines print equally
/// bold and tiny gaps along them close.
///
/// [reach] is how far the pen goes to each side: 1 gives lines of 3 pixels, 2
/// lines of 5. A [square] pen also fills its corners, for slightly fuller lines.
Future<Uint8List> inkLines(
  Uint8List mask,
  int width,
  int height, {
  required int ink,
  required int reach,
  required bool square,
  required Future<void> Function() tick,
}) async {
  final drawn = Uint8List(mask.length);
  for (var y = reach; y < height - reach; y++) {
    for (var x = reach; x < width - reach; x++) {
      if (mask[y * width + x] != ink) continue;
      for (var dy = -reach; dy <= reach; dy++) {
        final half = !square && dy.abs() == reach ? reach - 1 : reach;
        final row = (y + dy) * width + x;
        for (var dx = -half; dx <= half; dx++) {
          drawn[row + dx] = ink;
        }
      }
    }
    await tick();
  }
  return drawn;
}
