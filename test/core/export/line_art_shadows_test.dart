import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miko_hero/core/export/line_art.dart';

const _side = 400;

typedef _Rgb = (int, int, int);

_Rgb _grey(int level) => (level, level, level);

Future<LineArtResult> _trace(_Rgb Function(int x, int y) paint) {
  final image = img.Image(width: _side, height: _side);
  for (var y = 0; y < _side; y++) {
    for (var x = 0; x < _side; x++) {
      final (r, g, b) = paint(x, y);
      image.setPixelRgb(x, y, r, g, b);
    }
  }
  return LineArt.trace(
    Uint8List.fromList(img.encodePng(image)),
    maxSide: _side,
  );
}

bool _inDisc(int x, int y, int centerY, [int radius = 60]) =>
    (x - 200) * (x - 200) + (y - centerY) * (y - centerY) < radius * radius;

/// A bright upper half with a clear shape, above whatever [shadow] paints: the
/// strong lines up there must not cost the lower half its own.
Future<LineArtResult> _aboveShadow(_Rgb Function(int x, int y) shadow) =>
    _trace(
      (x, y) => y < 200 ? _grey(_inDisc(x, y, 100) ? 60 : 215) : shadow(x, y),
    );

/// Directions, out of 72, in which no line rings the disc at [centerY].
int _gaps(LineArtResult result, int centerY, [int radius = 60]) {
  var gaps = 0;
  for (var degrees = 0; degrees < 360; degrees += 5) {
    final dx = math.cos(degrees * math.pi / 180);
    final dy = math.sin(degrees * math.pi / 180);
    var met = false;
    for (var r = radius - 8; r <= radius + 8 && !met; r++) {
      final x = (200 + r * dx).round();
      final y = (centerY + r * dy).round();
      met = result.pixels![y * _side + x] == 0;
    }
    if (!met) gaps++;
  }
  return gaps;
}

/// Ink in the lower half, clear of the line along its upper edge.
int _shadowInk(LineArtResult result) =>
    result.pixels!.skip(215 * _side).where((value) => value == 0).length;

int Function(int range) _grain() {
  var seed = 7;
  return (range) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return (seed >> 16) % range;
  };
}

void main() {
  test('an edge between two dark tones keeps its line', () async {
    final result = await _aboveShadow(
      (x, y) => _grey(_inDisc(x, y, 300) ? 34 : 18),
    );
    expect(_gaps(result, 100), 0);
    expect(_gaps(result, 300), 0);
  });

  test('two dark colours of the same brightness are told apart', () async {
    final result = await _aboveShadow(
      (x, y) => _inDisc(x, y, 300) ? (38, 14, 14) : (14, 14, 38),
    );
    expect(_gaps(result, 300), 0);
  });

  test('a flat shadow stays white', () async {
    final result = await _aboveShadow((x, y) => _grey(18));
    expect(_shadowInk(result), 0);
  });

  test('grain in a shadow stays white', () async {
    final grain = _grain();
    final result = await _aboveShadow((x, y) => _grey(16 + grain(8)));
    expect(_shadowInk(result), 0);
  });

  test('a star in a night sky is kept', () async {
    final result = await _aboveShadow(
      (x, y) => _inDisc(x, y, 300, 6) ? (190, 180, 120) : (20, 18, 50),
    );
    expect(_shadowInk(result), greaterThan(LineArt.minFragment));
  });

  test('a scene that is dark all over is drawn', () async {
    final result = await _trace(
      (x, y) => _grey(_inDisc(x, y, 200, 80) ? 34 : 18),
    );
    expect(result.failure, isNull);
    expect(_gaps(result, 200, 80), 0);
  });

  test('a soft edge that meets a clear one is kept', () async {
    final result = await _aboveShadow((x, y) => _grey(x < 200 ? 120 : 138));
    for (var y = 215; y < 385; y++) {
      final row = result.pixels!.sublist(y * _side + 190, y * _side + 210);
      expect(row, contains(0), reason: 'gap in the line at row $y');
    }
  });

  test('clear and faint lines print equally bold', () async {
    // Two uprights, one edge ten times as strong as the other.
    final result = await _trace(
      (x, y) => _grey(x < 130 ? 20 : (x < 270 ? 230 : 180)),
    );
    for (final edge in <int>[130, 270]) {
      final ink = result.pixels!
          .sublist(200 * _side + edge - 20, 200 * _side + edge + 20)
          .where((value) => value == 0)
          .length;
      expect(ink, inInclusiveRange(3, 4), reason: 'edge at $edge');
    }
  });

  test('the same picture always gives the same drawing', () async {
    _Rgb paint(int x, int y) => _grey(_inDisc(x, y, 300) ? 34 : 18);
    final first = await _aboveShadow(paint);
    final second = await _aboveShadow(paint);
    expect(second.png, first.png);
  });

  group('a picture with nothing to outline is still refused', () {
    test('black, or one very dark tone, is blank', () async {
      for (final level in <int>[0, 9]) {
        final result = await _trace((x, y) => _grey(level));
        expect(result.failure, LineArtFailure.blank);
      }
    });

    test('grainy near-black is low contrast', () async {
      final grain = _grain();
      final result = await _trace((x, y) => _grey(4 + grain(6)));
      expect(result.failure, LineArtFailure.lowContrast);
    });

    test('a smooth dark gradient is low contrast', () async {
      final result = await _trace((x, y) => _grey(x * 60 ~/ 399));
      expect(result.failure, LineArtFailure.lowContrast);
    });

    test('shapes barely darker than black are low contrast', () async {
      final result = await _trace(
        (x, y) => _grey(_inDisc(x, y, 200, 80) ? 12 : 8),
      );
      expect(result.failure, LineArtFailure.lowContrast);
    });
  });
}
