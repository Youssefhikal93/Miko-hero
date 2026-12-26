import 'dart:math' as math;
import 'dart:typed_data';

/// Finds how steeply the picture in [planes] changes at every pixel.
///
/// `edges` holds the strength, in grey levels per pixel, and `across` the index
/// distance to the neighbour straight across that edge. Every colour channel is
/// measured and the strongest one wins, so a green dinosaur on a yellow-green
/// hill is outlined even though both are equally bright. [tick] is awaited
/// after every row.
Future<({Float32List edges, Int32List across})> measureEdges(
  List<Float32List> planes,
  int width,
  int height, {
  required Future<void> Function() tick,
  required void Function(double fraction) onProgress,
}) async {
  final edges = Float32List(width * height);
  final across = Int32List(width * height);
  for (final (index, plane) in planes.indexed) {
    final soft = await _blur(plane, width, height, tick);
    await _addEdges(soft, edges, across, width, height, tick);
    onProgress((index + 1) / planes.length);
  }
  return (edges: edges, across: across);
}

/// A small Gaussian blur, so grain and canvas texture are not outlined.
Future<Float32List> _blur(
  Float32List source,
  int width,
  int height,
  Future<void> Function() tick,
) async {
  const sigma = 1.3;
  const radius = 4;
  final kernel = List<double>.generate(
    radius * 2 + 1,
    (i) => math.exp(-math.pow(i - radius, 2) / (2 * sigma * sigma)),
  );
  final total = kernel.reduce((a, b) => a + b);
  for (var i = 0; i < kernel.length; i++) {
    kernel[i] /= total;
  }
  final sideways = Float32List(source.length);
  for (var y = 0; y < height; y++) {
    final row = y * width;
    for (var x = 0; x < width; x++) {
      var sum = 0.0;
      for (var k = -radius; k <= radius; k++) {
        final sx = (x + k).clamp(0, width - 1);
        sum += source[row + sx] * kernel[k + radius];
      }
      sideways[row + x] = sum;
    }
    await tick();
  }
  final result = Float32List(source.length);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      var sum = 0.0;
      for (var k = -radius; k <= radius; k++) {
        final sy = (y + k).clamp(0, height - 1);
        sum += sideways[sy * width + x] * kernel[k + radius];
      }
      result[y * width + x] = sum;
    }
    await tick();
  }
  return result;
}

/// Raises [edges] to the Sobel gradient length of [plane] wherever that is
/// stronger, and notes its direction in [across].
Future<void> _addEdges(
  Float32List plane,
  Float32List edges,
  Int32List across,
  int width,
  int height,
  Future<void> Function() tick,
) async {
  for (var y = 1; y < height - 1; y++) {
    final up = (y - 1) * width;
    final mid = y * width;
    final down = (y + 1) * width;
    for (var x = 1; x < width - 1; x++) {
      final gx =
          (plane[up + x + 1] + 2 * plane[mid + x + 1] + plane[down + x + 1]) -
          (plane[up + x - 1] + 2 * plane[mid + x - 1] + plane[down + x - 1]);
      final gy =
          (plane[down + x - 1] + 2 * plane[down + x] + plane[down + x + 1]) -
          (plane[up + x - 1] + 2 * plane[up + x] + plane[up + x + 1]);
      final edge = math.sqrt(gx * gx + gy * gy) / 8;
      if (edge <= edges[mid + x]) continue;
      edges[mid + x] = edge;
      across[mid + x] = _stepAcross(gx, gy, width);
    }
    await tick();
  }
}

/// The index distance across an edge whose tone changes by [gx] to the right
/// and [gy] downwards, in a picture [width] pixels wide.
int _stepAcross(double gx, double gy, int width) {
  final ax = gx.abs();
  final ay = gy.abs();
  // Boundaries at 22.5 and 67.5 degrees.
  if (ay < ax * 0.4142) return 1;
  if (ax < ay * 0.4142) return width;
  return (gx > 0) == (gy > 0) ? width + 1 : width - 1;
}
