import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miko_hero/core/export/line_art.dart';

/// A 400 x 400 picture: [paint] decides every pixel's grey level.
Uint8List _picture(int Function(int x, int y) paint, {int size = 400}) {
  final image = img.Image(width: size, height: size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final v = paint(x, y).clamp(0, 255);
      image.setPixelRgb(x, y, v, v, v);
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

/// Dark disc and square on a pale ground, with a soft gradient behind them.
Uint8List _shapes() => _picture((x, y) {
  final inDisc = (x - 130) * (x - 130) + (y - 200) * (y - 200) < 70 * 70;
  final inSquare = x > 240 && x < 340 && y > 140 && y < 260;
  if (inDisc) return 60;
  if (inSquare) return 110;
  return 200 + (x ~/ 20);
});

Future<LineArtResult> _trace(Uint8List bytes) =>
    LineArt.trace(bytes, maxSide: 400);

int _ink(LineArtResult r) => r.pixels!.where((p) => p == 0).length;

void main() {
  group('a picture with clear shapes', () {
    late LineArtResult result;
    setUpAll(() async => result = await _trace(_shapes()));

    test('becomes line art', () {
      expect(result.isUsable, isTrue);
      expect(result.width, 400);
    });

    test('is pure black and pure white and nothing else', () {
      expect(result.pixels!.every((p) => p == 0 || p == 255), isTrue);
    });

    test('is mostly white paper to colour in', () {
      final share = _ink(result) / result.pixels!.length;
      expect(share, greaterThan(LineArt.minInkShare));
      expect(share, lessThan(LineArt.maxInkShare));
      expect(result.inkShare, closeTo(share, 1e-9));
    });

    test('outlines the disc without a gap', () {
      // Walking out from the centre in every direction must meet a line before
      // leaving the disc plus a margin: a closed outline, so the colour stays in.
      for (var degrees = 0; degrees < 360; degrees += 5) {
        var met = false;
        for (var r = 55; r <= 90 && !met; r++) {
          final x = (130 + r * math.cos(degrees * math.pi / 180)).round();
          final y = (200 + r * math.sin(degrees * math.pi / 180)).round();
          met = result.pixels![y * result.width + x] == 0;
        }
        expect(met, isTrue, reason: 'gap in the outline at $degrees degrees');
      }
    });

    test('keeps the inside and the far corners white', () {
      expect(result.pixels![200 * result.width + 130], 255);
      expect(result.pixels![10 * result.width + 10], 255);
      expect(result.pixels![390 * result.width + 390], 255);
    });

    test('leaves no loose specks', () {
      // Every ink pixel belongs to a run of at least a fragment's worth.
      final seen = Uint8List(result.pixels!.length);
      final w = result.width;
      for (var start = 0; start < seen.length; start++) {
        if (result.pixels![start] != 0 || seen[start] == 1) continue;
        final stack = <int>[start];
        seen[start] = 1;
        var size = 0;
        while (stack.isNotEmpty) {
          final i = stack.removeLast();
          size++;
          for (final n in <int>[i - 1, i + 1, i - w, i + w]) {
            if (n < 0 || n >= seen.length) continue;
            if (result.pixels![n] == 0 && seen[n] == 0) {
              seen[n] = 1;
              stack.add(n);
            }
          }
        }
        expect(size, greaterThanOrEqualTo(LineArt.minFragment ~/ 2));
      }
    });

    test('the PNG decodes to the same drawing', () {
      final back = img.decodePng(result.png!)!;
      expect(back.width, result.width);
      expect(back.getPixel(130, 200).r, 255);
      var black = 0;
      for (final p in back) {
        if (p.r == 0) black++;
      }
      expect(black, _ink(result));
    });
  });

  test('speckled noise is not drawn as lines', () async {
    var seed = 7;
    final noisy = _picture((x, y) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final grain = (seed >> 16) % 9;
      final inDisc = (x - 200) * (x - 200) + (y - 200) * (y - 200) < 90 * 90;
      return (inDisc ? 70 : 215) + grain;
    });
    final result = await _trace(noisy);
    expect(result.isUsable, isTrue);
    expect(result.inkShare, lessThan(LineArt.maxInkShare));
  });

  test('a blank picture is flagged blank', () async {
    final result = await _trace(_picture((x, y) => 255));
    expect(result.failure, LineArtFailure.blank);
    expect(result.pixels, isNull);
  });

  test('a flat grey picture is flagged blank', () async {
    final result = await _trace(_picture((x, y) => 128));
    expect(result.failure, LineArtFailure.blank);
  });

  test('a smooth gradient has nothing to outline', () async {
    final result = await _trace(_picture((x, y) => x * 255 ~/ 399));
    expect(result.failure, LineArtFailure.lowContrast);
  });

  test('a very pale drawing is flagged low contrast', () async {
    final pale = _picture((x, y) {
      final inDisc = (x - 200) * (x - 200) + (y - 200) * (y - 200) < 90 * 90;
      return inDisc ? 236 : 246;
    });
    final result = await _trace(pale);
    expect(result.failure, LineArtFailure.lowContrast);
  });

  test('bytes that are not a picture are unreadable', () async {
    expect(
      (await _trace(Uint8List.fromList(<int>[1, 2, 3, 4]))).failure,
      LineArtFailure.unreadable,
    );
    expect((await _trace(Uint8List(0))).failure, LineArtFailure.unreadable);
  });

  test('transparent areas count as white paper', () async {
    final image = img.Image(width: 300, height: 300, numChannels: 4);
    for (var y = 0; y < 300; y++) {
      for (var x = 0; x < 300; x++) {
        final inDisc = (x - 150) * (x - 150) + (y - 150) * (y - 150) < 80 * 80;
        image.setPixelRgba(x, y, 20, 20, 20, inDisc ? 255 : 0);
      }
    }
    final result = await LineArt.trace(
      Uint8List.fromList(img.encodePng(image)),
      maxSide: 300,
    );
    expect(result.isUsable, isTrue);
    expect(result.pixels![5 * 300 + 5], 255);
  });

  test('the source bytes are never changed', () async {
    final source = _shapes();
    final copy = Uint8List.fromList(source);
    await _trace(source);
    expect(source, copy);
  });

  test('work is handed back to the event loop in slices', () async {
    var handBacks = 0;
    await LineArt.trace(
      _shapes(),
      maxSide: 400,
      sliceMilliseconds: 0,
      yieldToEventLoop: () async => handBacks++,
    );
    expect(handBacks, greaterThan(50));
  });

  test('progress climbs to one', () async {
    final seen = <double>[];
    await LineArt.trace(_shapes(), maxSide: 400, onProgress: seen.add);
    expect(seen.last, 1);
    expect(seen, orderedEquals(<double>[...seen]..sort()));
  });

  test('cancelling stops the work', () async {
    final token = LineArtToken();
    final future = LineArt.trace(
      _shapes(),
      maxSide: 400,
      token: token,
      sliceMilliseconds: 0,
      yieldToEventLoop: () async => token.cancel(),
    );
    await expectLater(future, throwsA(isA<LineArtCancelled>()));
  });
}
