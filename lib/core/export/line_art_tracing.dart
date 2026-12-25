import 'dart:math' as math;
import 'dart:typed_data';

/// Paper in a mask made by [traceCrests].
const int maskPaper = 0;

/// A line in a mask made by [traceCrests].
const int maskInk = 1;

const int _weak = 2;
const int _visited = 3;

/// How strong, next to a certain outline, an edge must be to continue one.
const double weakShare = 0.4;

/// How far the crest of a weaker line may stop short of the line it meets.
const int _junction = 3;

/// Length a weak line needs to be kept for ending at a certain one, as a share
/// of the longest side. Hairs of fur and knitting are shorter.
const double _longLine = 0.05;

/// Turns [crests] into a mask of lines.
///
/// Crests of at least [high] and all ink in [base] are kept. Weaker crests are
/// kept where they touch a kept one, or where they form a long line that ends
/// at one. [tick] is awaited every few thousand pixels.
Future<Uint8List> traceCrests(
  Float32List crests,
  int width,
  int height, {
  required double high,
  required Uint8List base,
  required Future<void> Function() tick,
}) async {
  final mask = await joinedEdges(
    crests,
    width,
    height,
    high: high,
    base: base,
    tick: tick,
  );
  final low = high * weakShare;
  for (var i = 0; i < mask.length; i++) {
    if (mask[i] == maskPaper && crests[i] >= low) mask[i] = _weak;
  }
  final queue = Int32List(mask.length);
  final long = math.max(width, height) * _longLine;
  for (var start = 0; start < mask.length; start++) {
    if ((start & 0x3fff) == 0) await tick();
    if (mask[start] != _weak) continue;
    mask[start] = _visited;
    queue[0] = start;
    final length = await _spread(mask, queue, 1, width, height, _visited, tick);
    var keep = false;
    for (var i = 0; !keep && length >= long && i < length; i++) {
      keep = _isNearInk(mask, queue[i], width, height);
    }
    for (var i = 0; i < length; i++) {
      mask[queue[i]] = keep ? maskInk : maskPaper;
    }
  }
  return mask;
}

/// Marks [edges] of at least [high], all ink in [base], and weaker edges that
/// touch either.
Future<Uint8List> joinedEdges(
  Float32List edges,
  int width,
  int height, {
  required double high,
  required Future<void> Function() tick,
  Uint8List? base,
}) async {
  final low = high * weakShare;
  final mask = Uint8List(edges.length);
  final queue = Int32List(edges.length);
  var tail = 0;
  for (var i = 0; i < edges.length; i++) {
    if (edges[i] >= high || base?[i] == maskInk) {
      mask[i] = maskInk;
      queue[tail++] = i;
    } else if (edges[i] >= low) {
      mask[i] = _weak;
    }
  }
  await _spread(mask, queue, tail, width, height, maskInk, tick);
  for (var i = 0; i < mask.length; i++) {
    if (mask[i] == _weak) mask[i] = maskPaper;
  }
  return mask;
}

/// Erases connected lines from [mask] of which [keeps] refuses the pixels: the
/// first [count] entries of `line` are the indexes of one line.
Future<void> dropLines(
  Uint8List mask,
  int width,
  int height, {
  required bool Function(Int32List line, int count) keeps,
  required Future<void> Function() tick,
}) async {
  for (var i = 0; i < mask.length; i++) {
    if (mask[i] == maskInk) mask[i] = _weak;
  }
  final queue = Int32List(mask.length);
  for (var start = 0; start < mask.length; start++) {
    if ((start & 0x3fff) == 0) await tick();
    if (mask[start] != _weak) continue;
    mask[start] = maskInk;
    queue[0] = start;
    final count = await _spread(mask, queue, 1, width, height, maskInk, tick);
    if (keeps(queue, count)) continue;
    for (var i = 0; i < count; i++) {
      mask[queue[i]] = maskPaper;
    }
  }
}

/// Marks every weak pixel connected to the first [tail] in [queue] as [mark],
/// adds it to the queue, and returns how many the queue then holds.
Future<int> _spread(
  Uint8List mask,
  Int32List queue,
  int tail,
  int width,
  int height,
  int mark,
  Future<void> Function() tick,
) async {
  for (var head = 0; head < tail; head++) {
    final x = queue[head] % width;
    final y = queue[head] ~/ width;
    for (var ny = math.max(0, y - 1); ny <= math.min(height - 1, y + 1); ny++) {
      for (
        var nx = math.max(0, x - 1);
        nx <= math.min(width - 1, x + 1);
        nx++
      ) {
        final n = ny * width + nx;
        if (mask[n] != _weak) continue;
        mask[n] = mark;
        queue[tail++] = n;
      }
    }
    if ((head & 0x3fff) == 0x3fff) await tick();
  }
  return tail;
}

bool _isNearInk(Uint8List mask, int index, int width, int height) {
  final x = index % width;
  final y = index ~/ width;
  final bottom = math.min(height - 1, y + _junction);
  final right = math.min(width - 1, x + _junction);
  for (var ny = math.max(0, y - _junction); ny <= bottom; ny++) {
    for (var nx = math.max(0, x - _junction); nx <= right; nx++) {
      if (mask[ny * width + nx] == maskInk) return true;
    }
  }
  return false;
}

/// Whether the first [count] pixels of [line] close around paper, as the ring
/// of an eye or a button does and a scratch does not.
bool enclosesPaper(Int32List line, int count, int width) {
  const smallest = 10;
  var left = width;
  var right = 0;
  var top = line[0] ~/ width;
  var bottom = top;
  for (var i = 0; i < count; i++) {
    final x = line[i] % width;
    final y = line[i] ~/ width;
    left = math.min(left, x);
    right = math.max(right, x);
    top = math.min(top, y);
    bottom = math.max(bottom, y);
  }
  // One pixel of paper all round lets the outside be filled from a corner.
  final columns = right - left + 3;
  final rows = bottom - top + 3;
  final filled = Uint8List(columns * rows);
  for (var i = 0; i < count; i++) {
    final x = line[i] % width - left + 1;
    final y = line[i] ~/ width - top + 1;
    filled[y * columns + x] = 1;
  }
  final queue = Int32List(filled.length);
  var tail = 1;
  filled[0] = 1;
  for (var head = 0; head < tail; head++) {
    final x = queue[head] % columns;
    for (final (dx, step) in <(int, int)>[
      (-1, -1),
      (1, 1),
      (0, -columns),
      (0, columns),
    ]) {
      final n = queue[head] + step;
      if (x + dx < 0 || x + dx >= columns) continue;
      if (n < 0 || n >= filled.length || filled[n] == 1) continue;
      filled[n] = 1;
      queue[tail++] = n;
    }
  }
  return filled.length - tail - count >= smallest;
}
