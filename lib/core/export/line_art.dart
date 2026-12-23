import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Why a picture could not be turned into usable colouring lines.
enum LineArtFailure {
  /// The bytes are not a picture this device can decode.
  unreadable,

  /// The picture is one flat tone, so there is nothing to outline.
  blank,

  /// The picture is too pale or too soft to give clear lines.
  lowContrast,
}

/// Raised inside [LineArt.trace] when the caller asked it to stop.
class LineArtCancelled implements Exception {
  /// Creates the cancellation signal.
  const LineArtCancelled();

  @override
  String toString() => 'LineArtCancelled';
}

/// A flag the caller flips to stop a running [LineArt.trace].
class LineArtToken {
  /// Whether a stop has been requested.
  bool get isCancelled => _cancelled;
  bool _cancelled = false;

  /// Asks the running work to stop at its next slice.
  void cancel() => _cancelled = true;
}

/// The outcome of tracing one picture.
class LineArtResult {
  const LineArtResult._({
    this.pixels,
    this.png,
    this.width = 0,
    this.height = 0,
    this.inkShare = 0,
    this.failure,
  });

  /// A usable drawing.
  const LineArtResult.success({
    required Uint8List pixels,
    required Uint8List png,
    required int width,
    required int height,
    required double inkShare,
  }) : this._(
         pixels: pixels,
         png: png,
         width: width,
         height: height,
         inkShare: inkShare,
       );

  /// A picture that gave no usable lines.
  const LineArtResult.failed(LineArtFailure failure) : this._(failure: failure);

  /// One byte per pixel, row by row: 0 is a black line, 255 is white paper.
  /// Nothing else ever appears. Null when [failure] is set.
  final Uint8List? pixels;

  /// The same drawing as a greyscale PNG, ready to place on a page.
  final Uint8List? png;

  /// Drawing width in pixels.
  final int width;

  /// Drawing height in pixels.
  final int height;

  /// Share of the sheet covered by lines, from 0 to 1.
  final double inkShare;

  /// Why no drawing was made; null when [pixels] holds one.
  final LineArtFailure? failure;

  /// Whether a drawing was made.
  bool get isUsable => failure == null;
}

/// Turns a picture into clean black lines on white paper, on this device.
///
/// The picture is flattened to grey, softened a little so grain and brush
/// texture do not become lines, and its steepest changes of tone are kept as
/// outlines: strong edges are always kept, and weaker ones only where they
/// join a strong one, so outlines stay in one piece. Tiny loose specks are then
/// dropped. Nothing is sent anywhere and the input bytes are never altered.
///
/// All the work happens in short slices that hand control back to the event
/// loop, because on the web there is no second thread: a page that keeps
/// working while a book is traced needs the main thread back every few
/// milliseconds.
class LineArt {
  const LineArt._();

  /// Longest side, in pixels, the drawing is made at.
  static const int defaultMaxSide = 1000;

  /// Steepest tone change, in grey levels per pixel, that may be an outline.
  /// A picture whose strongest edges stay under this has too little contrast.
  static const double edgeFloor = 7;

  /// Share of the sheet below which the result is too empty to colour.
  static const double minInkShare = 0.004;

  /// Share of the sheet above which lines are tightened so it stays colourable.
  static const double maxInkShare = 0.16;

  /// Smallest loose line fragment, in pixels at full size, worth keeping.
  static const int minFragment = 70;

  /// Traces [bytes] into line art.
  ///
  /// [onProgress] receives 0 to 1. [token] stops the work; the call then throws
  /// [LineArtCancelled]. [sliceMilliseconds] is how long it computes before
  /// yielding to the event loop; [yieldToEventLoop] is replaceable so tests can
  /// count the hand-backs.
  static Future<LineArtResult> trace(
    Uint8List bytes, {
    int maxSide = defaultMaxSide,
    LineArtToken? token,
    void Function(double progress)? onProgress,
    int sliceMilliseconds = 10,
    Future<void> Function()? yieldToEventLoop,
  }) async {
    final run = _Run(
      token: token,
      onProgress: onProgress,
      sliceMilliseconds: sliceMilliseconds,
      yieldToEventLoop:
          yieldToEventLoop ?? () => Future<void>.delayed(Duration.zero),
    );
    final decoded = _decode(bytes, maxSide);
    if (decoded == null) {
      return const LineArtResult.failed(LineArtFailure.unreadable);
    }
    await run.tick();
    final width = decoded.width;
    final height = decoded.height;
    final planes = await _toPlanes(decoded, run);
    run.report(0.15);

    var range = 0.0;
    for (final plane in planes) {
      range = math.max(range, _toneRange(plane));
    }
    if (range < 3) return const LineArtResult.failed(LineArtFailure.blank);

    // Edges are found in each colour channel and the strongest one wins, so a
    // green dinosaur on a yellow-green hill is outlined even though both are
    // equally bright.
    final edges = Float32List(width * height);
    for (var c = 0; c < planes.length; c++) {
      final blurred = await _blur(planes[c], width, height, run);
      final channel = await _edgeStrength(blurred, width, height, run);
      for (var i = 0; i < edges.length; i++) {
        if (channel[i] > edges[i]) edges[i] = channel[i];
      }
      run.report(0.15 + 0.4 * (c + 1) / planes.length);
    }

    final high = _highThreshold(edges);
    if (high == null) {
      return const LineArtResult.failed(LineArtFailure.lowContrast);
    }
    var mask = await _hysteresis(edges, width, height, high, run);
    run.report(0.75);
    await _dropFragments(mask, width, height, run);
    var share = _share(mask);
    // A busy picture would turn into a black blot: tighten until it can be
    // coloured, at most a few times.
    var tighten = high;
    for (var attempt = 0; share > maxInkShare && attempt < 4; attempt++) {
      tighten *= 1.35;
      mask = await _hysteresis(edges, width, height, tighten, run);
      await _dropFragments(mask, width, height, run);
      share = _share(mask);
    }
    run.report(0.9);
    if (share < minInkShare) {
      return const LineArtResult.failed(LineArtFailure.lowContrast);
    }

    final pixels = Uint8List(width * height);
    for (var i = 0; i < pixels.length; i++) {
      pixels[i] = mask[i] == _ink ? 0 : 255;
    }
    final png = _encode(pixels, width, height);
    run.report(1);
    return LineArtResult.success(
      pixels: pixels,
      png: png,
      width: width,
      height: height,
      inkShare: share,
    );
  }

  static img.Image? _decode(Uint8List bytes, int maxSide) {
    if (bytes.isEmpty) return null;
    try {
      var decoded = img.decodeImage(bytes);
      if (decoded == null || decoded.width < 8 || decoded.height < 8) {
        return null;
      }
      final longest = math.max(decoded.width, decoded.height);
      // Only ever shrink: enlarging a small picture adds time, not detail.
      if (longest > maxSide) {
        decoded = img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? maxSide : null,
          height: decoded.height > decoded.width ? maxSide : null,
          interpolation: img.Interpolation.average,
        );
      }
      return decoded;
    } on Object {
      return null;
    }
  }

  /// Red, green and blue planes on white paper: transparent areas count as
  /// white.
  static Future<List<Float32List>> _toPlanes(img.Image source, _Run run) async {
    final width = source.width;
    final height = source.height;
    final planes = <Float32List>[
      Float32List(width * height),
      Float32List(width * height),
      Float32List(width * height),
    ];
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = source.getPixel(x, y);
        final scale = 255 / pixel.maxChannelValue;
        final alpha = source.hasAlpha ? pixel.a / pixel.maxChannelValue : 1.0;
        final i = y * width + x;
        planes[0][i] = pixel.r * scale * alpha + 255 * (1 - alpha);
        planes[1][i] = pixel.g * scale * alpha + 255 * (1 - alpha);
        planes[2][i] = pixel.b * scale * alpha + 255 * (1 - alpha);
      }
      await run.tick();
    }
    return planes;
  }

  /// Distance between the 2nd and 98th percentile of tone, in grey levels.
  static double _toneRange(Float32List grey) {
    final counts = List<int>.filled(256, 0);
    for (final value in grey) {
      counts[value.round().clamp(0, 255)]++;
    }
    int at(double fraction) {
      final target = (grey.length * fraction).floor();
      var seen = 0;
      for (var i = 0; i < 256; i++) {
        seen += counts[i];
        if (seen > target) return i;
      }
      return 255;
    }

    return (at(0.98) - at(0.02)).toDouble();
  }

  /// A small Gaussian blur, so grain and canvas texture are not outlined.
  static Future<Float32List> _blur(
    Float32List source,
    int width,
    int height,
    _Run run,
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
    final across = Float32List(source.length);
    for (var y = 0; y < height; y++) {
      final row = y * width;
      for (var x = 0; x < width; x++) {
        var sum = 0.0;
        for (var k = -radius; k <= radius; k++) {
          final sx = (x + k).clamp(0, width - 1);
          sum += source[row + sx] * kernel[k + radius];
        }
        across[row + x] = sum;
      }
      await run.tick();
    }
    final down = Float32List(source.length);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        var sum = 0.0;
        for (var k = -radius; k <= radius; k++) {
          final sy = (y + k).clamp(0, height - 1);
          sum += across[sy * width + x] * kernel[k + radius];
        }
        down[y * width + x] = sum;
      }
      await run.tick();
    }
    return down;
  }

  /// Sobel gradient length, scaled to grey levels per pixel.
  static Future<Float32List> _edgeStrength(
    Float32List grey,
    int width,
    int height,
    _Run run,
  ) async {
    final edges = Float32List(grey.length);
    for (var y = 1; y < height - 1; y++) {
      final up = (y - 1) * width;
      final mid = y * width;
      final down = (y + 1) * width;
      for (var x = 1; x < width - 1; x++) {
        final gx =
            (grey[up + x + 1] + 2 * grey[mid + x + 1] + grey[down + x + 1]) -
            (grey[up + x - 1] + 2 * grey[mid + x - 1] + grey[down + x - 1]);
        final gy =
            (grey[down + x - 1] + 2 * grey[down + x] + grey[down + x + 1]) -
            (grey[up + x - 1] + 2 * grey[up + x] + grey[up + x + 1]);
        edges[mid + x] = math.sqrt(gx * gx + gy * gy) / 8;
      }
      await run.tick();
    }
    return edges;
  }

  /// The tone change that counts as a certain outline, or null when even the
  /// strongest edges of the picture stay under [edgeFloor].
  static double? _highThreshold(Float32List edges) {
    const bins = 400;
    const top = 40.0;
    final counts = List<int>.filled(bins + 1, 0);
    var strongest = 0.0;
    for (final value in edges) {
      if (value > strongest) strongest = value;
      counts[(value / top * bins).floor().clamp(0, bins)]++;
    }
    if (strongest < edgeFloor * 1.6) return null;
    final target = (edges.length * 0.90).floor();
    var seen = 0;
    var percentile = top;
    for (var i = 0; i <= bins; i++) {
      seen += counts[i];
      if (seen > target) {
        percentile = i / bins * top;
        break;
      }
    }
    return math.max(percentile, edgeFloor * 1.6);
  }

  static const int _ink = 1;
  static const int _weak = 2;

  /// Keeps strong edges, and weak ones only when they touch a kept edge.
  static Future<Uint8List> _hysteresis(
    Float32List edges,
    int width,
    int height,
    double high,
    _Run run,
  ) async {
    final low = high * 0.4;
    final mask = Uint8List(edges.length);
    final queue = Int32List(edges.length);
    var tail = 0;
    for (var i = 0; i < edges.length; i++) {
      final value = edges[i];
      if (value >= high) {
        mask[i] = _ink;
        queue[tail++] = i;
      } else if (value >= low) {
        mask[i] = _weak;
      }
    }
    var head = 0;
    var work = 0;
    while (head < tail) {
      final index = queue[head++];
      final x = index % width;
      final y = index ~/ width;
      for (var dy = -1; dy <= 1; dy++) {
        final ny = y + dy;
        if (ny < 0 || ny >= height) continue;
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx;
          if (nx < 0 || nx >= width) continue;
          final n = ny * width + nx;
          if (mask[n] == _weak) {
            mask[n] = _ink;
            queue[tail++] = n;
          }
        }
      }
      if ((++work & 0x3fff) == 0) await run.tick();
    }
    for (var i = 0; i < mask.length; i++) {
      if (mask[i] == _weak) mask[i] = 0;
    }
    return mask;
  }

  /// Erases connected line fragments smaller than [minFragment] pixels.
  static Future<void> _dropFragments(
    Uint8List mask,
    int width,
    int height,
    _Run run,
  ) async {
    const seen = 3;
    final queue = Int32List(mask.length);
    final size = width * height;
    var work = 0;
    for (var start = 0; start < size; start++) {
      if (mask[start] != _ink) continue;
      var head = 0;
      var tail = 0;
      queue[tail++] = start;
      mask[start] = seen;
      while (head < tail) {
        final index = queue[head++];
        final x = index % width;
        final y = index ~/ width;
        for (var dy = -1; dy <= 1; dy++) {
          final ny = y + dy;
          if (ny < 0 || ny >= height) continue;
          for (var dx = -1; dx <= 1; dx++) {
            final nx = x + dx;
            if (nx < 0 || nx >= width) continue;
            final n = ny * width + nx;
            if (mask[n] == _ink) {
              mask[n] = seen;
              queue[tail++] = n;
            }
          }
        }
      }
      final keep = tail >= minFragment;
      for (var i = 0; i < tail; i++) {
        mask[queue[i]] = keep ? seen : 0;
      }
      work += tail;
      if (work > 0x3fff) {
        work = 0;
        await run.tick();
      }
    }
    for (var i = 0; i < size; i++) {
      if (mask[i] == seen) mask[i] = _ink;
    }
  }

  static double _share(Uint8List mask) {
    var ink = 0;
    for (final value in mask) {
      if (value == _ink) ink++;
    }
    return ink / mask.length;
  }

  static Uint8List _encode(Uint8List pixels, int width, int height) {
    final image = img.Image.fromBytes(
      width: width,
      height: height,
      bytes: pixels.buffer,
      numChannels: 1,
    );
    return Uint8List.fromList(img.encodePng(image));
  }
}

/// Time slicing, progress and cancellation for one trace.
class _Run {
  _Run({
    required this.token,
    required this.onProgress,
    required this.sliceMilliseconds,
    required this.yieldToEventLoop,
  }) {
    _clock.start();
  }

  final LineArtToken? token;
  final void Function(double progress)? onProgress;
  final int sliceMilliseconds;
  final Future<void> Function() yieldToEventLoop;
  final Stopwatch _clock = Stopwatch();

  /// Hands control back once a slice has been used up; throws when cancelled.
  Future<void> tick() async {
    if (token?.isCancelled ?? false) throw const LineArtCancelled();
    if (_clock.elapsedMilliseconds < sliceMilliseconds) return;
    await yieldToEventLoop();
    _clock
      ..reset()
      ..start();
    if (token?.isCancelled ?? false) throw const LineArtCancelled();
  }

  void report(double progress) => onProgress?.call(progress);
}
