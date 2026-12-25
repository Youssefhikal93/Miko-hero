import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:miko_hero/core/export/line_art_edges.dart';
import 'package:miko_hero/core/export/line_art_shadows.dart';
import 'package:miko_hero/core/export/line_art_strokes.dart';
import 'package:miko_hero/core/export/line_art_tracing.dart';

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
/// The picture is softened a little so grain and brush texture do not become
/// lines, and its steepest changes of tone or colour are kept as outlines,
/// judged against the light around them so shapes in shadow are outlined too.
/// Strong edges are always kept, and weaker ones only where they join a strong
/// one, so outlines stay in one piece. Each is drawn with one even pen, and
/// loose specks are dropped. Nothing is sent anywhere and the input bytes are
/// never altered.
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

  /// Share of the sheet lines may cover before faint ones are left out, so it
  /// stays colourable.
  static const double maxInkShare = 0.16;

  /// Share of the sheet always open to lines found beside the clear ones.
  static const double _shadowShare = 0.04;

  /// Smallest loose line fragment, in pixels at full size, worth keeping.
  static const int minFragment = 70;

  /// Length of line, in ink pixels per pixel of the longest side, under which a
  /// loose line must also be [_certain] to be kept.
  static const double _shortLine = 0.35;

  /// How far over the threshold the strongest edge of a short line must be.
  static const double _certain = 2.2;

  /// Longest side, in pixels, from which the pen is five pixels wide and not
  /// three, so lines print about equally bold (0.6 to 0.8 mm on A4).
  static const int _largePicture = 800;

  /// Longest side, in pixels, under which the pen is a little finer, because
  /// eyes and paws are only a few pixels wide there.
  static const int _smallPicture = 600;

  /// Smallest drawn piece of a clear line, in ink pixels, worth keeping.
  static const int _clearSpeck = 20;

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

    final (edges: edges, across: across) = await measureEdges(
      planes,
      width,
      height,
      tick: run.tick,
      onProgress: (fraction) => run.report(0.15 + 0.4 * fraction),
    );
    final clear = await _clearLines(edges, across, width, height, run);
    run.report(0.65);

    final lifted = await liftShadowEdges(
      edges,
      planes,
      width,
      height,
      run.tick,
    );
    final high = _highThreshold(lifted);
    if (high == null) {
      return const LineArtResult.failed(LineArtFailure.lowContrast);
    }
    final crests = await edgeCrests(lifted, across, width, height, run.tick);
    await softenTexture(
      crests,
      width,
      height,
      least: high * weakShare,
      tick: run.tick,
    );
    var mask = await _draw(crests, clear, width, height, high, run);
    var share = _share(mask);
    // A busy picture would turn into a black blot: close in on the lowest
    // threshold that still leaves enough paper to colour. The clear lines stay
    // whatever it is, and must not starve the rest: a busy frame may use up the
    // sheet while the eyes in a dark face still wait.
    final clearInk = _share(await _ink(clear, width, height, run));
    final most = math.max(maxInkShare, clearInk + _shadowShare);
    if (share > most) {
      var tooLow = high;
      var enough = high * 3.4;
      for (var attempt = 0; attempt < 5; attempt++) {
        final middle = math.sqrt(tooLow * enough);
        final tried = await _draw(crests, clear, width, height, middle, run);
        final triedShare = _share(tried);
        final fits = triedShare <= most;
        if (fits) {
          enough = middle;
        } else {
          tooLow = middle;
        }
        // Until one fits, the least crowded so far is the best there is.
        if (fits || share > most) {
          mask = tried;
          share = triedShare;
        }
      }
    }
    run.report(0.9);
    if (share < minInkShare) {
      return const LineArtResult.failed(LineArtFailure.lowContrast);
    }

    final pixels = Uint8List(width * height);
    for (var i = 0; i < pixels.length; i++) {
      pixels[i] = mask[i] == maskInk ? 0 : 255;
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

  /// The crests of every edge that is clear by the light of the whole picture.
  ///
  /// These are always drawn, so a face or a companion in plain light can never
  /// give way to what is found in the shadows. The threshold rises until the
  /// full width of the edges leaves enough paper.
  static Future<Uint8List> _clearLines(
    Float32List edges,
    Int32List across,
    int width,
    int height,
    _Run run,
  ) async {
    final lines = Uint8List(edges.length);
    final high = _highThreshold(edges);
    if (high == null) return lines;
    var mask = lines;
    for (var attempt = 0; attempt < 5; attempt++) {
      mask = await joinedEdges(
        edges,
        width,
        height,
        high: high * math.pow(1.35, attempt),
        tick: run.tick,
      );
      await dropLines(
        mask,
        width,
        height,
        keeps: (_, count) => count >= minFragment,
        tick: run.tick,
      );
      if (_share(mask) <= maxInkShare) break;
    }
    final crests = await edgeCrests(edges, across, width, height, run.tick);
    for (var i = 0; i < lines.length; i++) {
      if (mask[i] == maskInk && crests[i] > 0) lines[i] = maskInk;
    }
    return lines;
  }

  /// The [clear] lines and those of [crests] for one threshold, drawn with the
  /// pen and without loose specks.
  static Future<Uint8List> _draw(
    Float32List crests,
    Uint8List clear,
    int width,
    int height,
    double high,
    _Run run,
  ) async {
    final traced = await traceCrests(
      crests,
      width,
      height,
      high: high,
      base: clear,
      tick: run.tick,
    );
    final mask = await _ink(traced, width, height, run);
    // A star in a night sky is short but certain, and an eye is short but
    // closed; a wrinkle of watercolour paper is neither.
    final certain = high * _certain;
    final long = math.max(width, height) * _shortLine;
    await dropLines(
      mask,
      width,
      height,
      keeps: (line, count) {
        if (count < _clearSpeck) return false;
        var strongest = 0.0;
        for (var i = 0; i < count; i++) {
          if (clear[line[i]] == maskInk) return true;
          strongest = math.max(strongest, crests[line[i]]);
        }
        return count >= minFragment &&
            (count >= long ||
                strongest >= certain ||
                enclosesPaper(line, count, width));
      },
      tick: run.tick,
    );
    return mask;
  }

  /// Draws [lines] with the pen that suits the size of the picture.
  static Future<Uint8List> _ink(
    Uint8List lines,
    int width,
    int height,
    _Run run,
  ) {
    final longest = math.max(width, height);
    return inkLines(
      lines,
      width,
      height,
      ink: maskInk,
      reach: longest >= _largePicture ? 2 : 1,
      square: longest >= _smallPicture && longest < _largePicture,
      tick: run.tick,
    );
  }

  static double _share(Uint8List mask) {
    var ink = 0;
    for (final value in mask) {
      if (value == maskInk) ink++;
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
