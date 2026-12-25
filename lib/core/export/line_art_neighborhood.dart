import 'dart:math' as math;
import 'dart:typed_data';

/// The average of a value around every pixel of a picture.
///
/// Averaged over squares first, so a wide neighbourhood costs one pass over
/// the picture, and read back smoothly between their centres.
class LineArtNeighborhood {
  const LineArtNeighborhood._(this._cells, this._columns, this._rows);

  /// Side, in pixels, of the squares values are averaged over.
  static const _side = 8;

  final Float32List _cells;
  final int _columns;
  final int _rows;

  /// Averages [valueAt], given a pixel's index, over about [share] of the
  /// picture's longest side in every direction. [tick] is awaited after every
  /// row.
  static Future<LineArtNeighborhood> average(
    double Function(int index) valueAt,
    int width,
    int height, {
    required double share,
    required Future<void> Function() tick,
  }) async {
    final columns = (width / _side).ceil();
    final rows = (height / _side).ceil();
    final sums = Float32List(columns * rows);
    final counts = Int32List(columns * rows);
    for (var y = 0; y < height; y++) {
      final row = (y ~/ _side) * columns;
      for (var x = 0; x < width; x++) {
        final cell = row + x ~/ _side;
        sums[cell] += valueAt(y * width + x);
        counts[cell]++;
      }
      await tick();
    }
    final reach = math.max(1, (math.max(columns, rows) * share).round());
    final cells = Float32List(sums.length);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < columns; x++) {
        var sum = 0.0;
        var count = 0;
        final bottom = math.min(rows - 1, y + reach);
        final right = math.min(columns - 1, x + reach);
        for (var ny = math.max(0, y - reach); ny <= bottom; ny++) {
          for (var nx = math.max(0, x - reach); nx <= right; nx++) {
            sum += sums[ny * columns + nx];
            count += counts[ny * columns + nx];
          }
        }
        cells[y * columns + x] = sum / count;
      }
      await tick();
    }
    return LineArtNeighborhood._(cells, columns, rows);
  }

  /// The average around the pixel at [x], [y].
  double at(int x, int y) {
    final gx = ((x + 0.5) / _side - 0.5).clamp(0.0, _columns - 1.0);
    final gy = ((y + 0.5) / _side - 0.5).clamp(0.0, _rows - 1.0);
    final left = gx.floor();
    final top = gy.floor();
    final right = math.min(left + 1, _columns - 1);
    final bottom = math.min(top + 1, _rows - 1);
    final fx = gx - left;
    final fy = gy - top;
    final upper =
        _cells[top * _columns + left] * (1 - fx) +
        _cells[top * _columns + right] * fx;
    final lower =
        _cells[bottom * _columns + left] * (1 - fx) +
        _cells[bottom * _columns + right] * fx;
    return upper * (1 - fy) + lower * fy;
  }
}
