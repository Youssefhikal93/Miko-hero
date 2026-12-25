import 'dart:math' as math;
import 'dart:typed_data';

import 'package:miko_hero/core/export/line_art_neighborhood.dart';

/// Brightness from which edges are left exactly as they were measured.
const _lit = 150.0;

/// Keeps the lift finite in black areas.
const _black = 6.0;

/// The most an edge may be strengthened.
const _maxLift = 8.0;

/// Weakest measured edge that may be lifted. Grain, JPEG blocks and colour
/// banding in a dark sky stay under this.
const _minEdge = 1.5;

/// Strengthens [edges] where the picture around them is dark.
///
/// The same railing changes far fewer grey levels in shadow than in sunlight,
/// so one cut-off for the whole picture loses it. Each edge is scaled by how
/// dark its surroundings are, as the eye does; edges in lit areas are not
/// touched. [planes] are the picture's red, green and blue, 0 to 255, and
/// [tick] is awaited after every row.
Future<void> liftShadowEdges(
  Float32List edges,
  List<Float32List> planes,
  int width,
  int height,
  Future<void> Function() tick,
) async {
  final [red, green, blue] = planes;
  final light = await LineArtNeighborhood.average(
    (i) {
      // Halfway between the brightest channel, which calls a blue night well
      // lit, and the mean of all three, which calls a plain red coat dark.
      final brightest = math.max(red[i], math.max(green[i], blue[i]));
      return (brightest + (red[i] + green[i] + blue[i]) / 3) / 2;
    },
    width,
    height,
    share: 0.024,
    tick: tick,
  );
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final edge = edges[y * width + x];
      if (edge < _minEdge) continue;
      final local = light.at(x, y);
      if (local >= _lit) continue;
      edges[y * width + x] =
          edge * math.min(_maxLift, (_lit + _black) / (local + _black));
    }
    await tick();
  }
}
