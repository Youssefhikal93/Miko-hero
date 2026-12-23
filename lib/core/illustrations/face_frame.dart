import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// The square of a photo a parent framed around the face.
///
/// Stored as three fractions rather than as a second picture, so a profile
/// carries a few bytes and the photo stays the single source. [x] and [y] are
/// the square's top-left corner as a fraction of the photo's width and height;
/// [size] is its side as a fraction of the photo's shorter side.
class FaceFrame {
  /// Creates a frame; use [FaceFrame.tryParse] for stored or foreign data.
  const FaceFrame({required this.x, required this.y, required this.size});

  /// The frame a photo without a parent-made one is read with.
  ///
  /// A portrait photo is cut from the top, where the face usually is; a
  /// landscape one from the middle.
  factory FaceFrame.automatic(int width, int height) {
    if (height > width) return const FaceFrame(x: 0, y: 0, size: 1);
    return FaceFrame(x: (width - height) / 2 / width, y: 0, size: 1);
  }

  /// Smallest side a frame may have, as a fraction of the shorter photo side.
  static const double minimumSize = 0.15;

  /// Left edge as a fraction of the photo width.
  final double x;

  /// Top edge as a fraction of the photo height.
  final double y;

  /// Side as a fraction of the photo's shorter side.
  final double size;

  /// Reads a stored frame, or null for anything absent or out of range.
  static FaceFrame? tryParse(Object? json) {
    if (json is! Map) return null;
    final x = json['x'];
    final y = json['y'];
    final size = json['size'];
    if (x is! num || y is! num || size is! num) return null;
    final frame = FaceFrame(
      x: x.toDouble(),
      y: y.toDouble(),
      size: size.toDouble(),
    );
    return frame.isValid ? frame : null;
  }

  /// Whether every number is finite and inside its range.
  bool get isValid =>
      x.isFinite &&
      y.isFinite &&
      size.isFinite &&
      x >= 0 &&
      x <= 1 &&
      y >= 0 &&
      y <= 1 &&
      size >= minimumSize &&
      size <= 1;

  /// The stored form.
  Map<String, Object> toJson() => <String, Object>{
    'x': _round(x),
    'y': _round(y),
    'size': _round(size),
  };

  /// The square in pixels of a [width] by [height] photo, always inside it.
  ({int left, int top, int side}) pixels(int width, int height) {
    final shorter = width < height ? width : height;
    final side = (size * shorter).round().clamp(1, shorter);
    final left = (x * width).round().clamp(0, width - side);
    final top = (y * height).round().clamp(0, height - side);
    return (left: left, top: top, side: side);
  }

  @override
  bool operator ==(Object other) =>
      other is FaceFrame &&
      _round(other.x) == _round(x) &&
      _round(other.y) == _round(y) &&
      _round(other.size) == _round(size);

  @override
  int get hashCode => Object.hash(_round(x), _round(y), _round(size));

  static double _round(double value) => (value * 1000).round() / 1000;
}

/// Longest side, in pixels, of a face close-up sent to the picture model.
///
/// The model accepts reference images smaller than 512 by 512.
const faceCropEdge = 384;

/// Cuts the framed face out of a stored photo and re-encodes it as PNG.
///
/// Re-encoding drops camera metadata, so only pixels leave the device. A null
/// [frame] uses [FaceFrame.automatic], which is how photos saved before
/// framing existed keep working.
Future<String> faceCropPng(
  String photoBase64,
  FaceFrame? frame, {
  int edge = faceCropEdge,
}) async {
  final bytes = base64Decode(photoBase64);
  final codec = await ui.instantiateImageCodec(Uint8List.fromList(bytes));
  try {
    final source = (await codec.getNextFrame()).image;
    try {
      final region = (frame ?? FaceFrame.automatic(source.width, source.height))
          .pixels(source.width, source.height);
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(
        source,
        ui.Rect.fromLTWH(
          region.left.toDouble(),
          region.top.toDouble(),
          region.side.toDouble(),
          region.side.toDouble(),
        ),
        ui.Rect.fromLTWH(0, 0, edge.toDouble(), edge.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.high,
      );
      final picture = recorder.endRecording();
      final cut = await picture.toImage(edge, edge);
      picture.dispose();
      try {
        final data = await cut.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw const FormatException('Face crop failed.');
        return base64Encode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      } finally {
        cut.dispose();
      }
    } finally {
      source.dispose();
    }
  } finally {
    codec.dispose();
  }
}
