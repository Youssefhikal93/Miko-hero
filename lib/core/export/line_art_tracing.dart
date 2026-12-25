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
/// Crests of at least [high] are always kept. Weaker ones are kept where they
/// touch a kept one, or where they form a long line that ends at one. [tick]
/// is awaited every few thousand pixels.
Future<Uint8List> traceCrests(
  Float32List crests,
  int width,
  int height, {
  required double high,
  required Future<void> Function() tick,
}) async {
  final low = high * weakShare;
  final mask = Uint8List(crests.length);
  final queue = Int32List(crests.length);
  var tail = 0;
  for (var i = 0; i < crests.length; i++) {
    final value = crests[i];
    if (value >= high) {
      mask[i] = maskInk;
      queue[tail++] = i;
    } else if (value >= low) {
      mask[i] = _weak;
    }
  }
  await _spread(mask, queue, tail, width, height, maskInk, tick);

  final long = math.max(width, height) * _longLine;
  for (var start = 0; start < mask.length; start++) {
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
