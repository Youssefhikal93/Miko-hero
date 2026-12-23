import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/widgets.dart' as pw;

/// Longest side, in pixels, a picture keeps in a "Smaller file" PDF: about 130
/// dots per inch on an A4 page, which still prints cleanly.
const int smallPictureLongSide = 1100;

/// JPEG quality of a picture in a "Smaller file" PDF.
const int smallPictureQuality = 72;

/// How much of a picture's width or height a crop may remove before the picture
/// is shown whole instead.
///
/// The crop always keeps the middle, where the hero is drawn, so a modest crop
/// only trims scenery; a large one could cut a face, so the whole picture is
/// shown on its own background instead.
const double maxPictureCrop = 0.4;

/// Whether a picture fills its frame (trimming the edges, keeping the middle)
/// or is shown whole inside it.
pw.BoxFit pictureFit(
  num pictureWidth,
  num pictureHeight,
  double frameWidth,
  double frameHeight, {
  double maxCrop = maxPictureCrop,
}) {
  if (pictureWidth <= 0 ||
      pictureHeight <= 0 ||
      frameWidth <= 0 ||
      frameHeight <= 0) {
    return pw.BoxFit.contain;
  }
  final pictureAspect = pictureWidth / pictureHeight;
  final frameAspect = frameWidth / frameHeight;
  // Share of the picture left visible when it fills the frame.
  final visible = frameAspect > pictureAspect
      ? pictureAspect / frameAspect
      : frameAspect / pictureAspect;
  return 1 - visible <= maxCrop ? pw.BoxFit.cover : pw.BoxFit.contain;
}

/// Hands the event loop a turn, so a long job does not freeze the page.
typedef PdfYield = Future<void> Function();

/// Saves [bytes] as a smaller JPEG, or returns them untouched.
///
/// Pictures that cannot be read, or that would not get smaller, come back as
/// they were, so a damaged picture fails later exactly as it does without this
/// step. Yields before and after the work, which is the part that cannot be
/// split.
Future<Uint8List> shrinkPicture(
  Uint8List bytes, {
  int longSide = smallPictureLongSide,
  int quality = smallPictureQuality,
  PdfYield? yieldToEventLoop,
}) async {
  final yielder = yieldToEventLoop ?? _yieldNow;
  await yielder();
  try {
    final decoded = img.decodeImage(bytes);
    if (decoded == null || decoded.width <= 0 || decoded.height <= 0) {
      return bytes;
    }
    await yielder();
    var picture = decoded;
    if (picture.width > longSide || picture.height > longSide) {
      picture = picture.width >= picture.height
          ? img.copyResize(
              picture,
              width: longSide,
              interpolation: img.Interpolation.average,
            )
          : img.copyResize(
              picture,
              height: longSide,
              interpolation: img.Interpolation.average,
            );
      await yielder();
    }
    if (picture.hasAlpha) {
      // A JPEG has no transparency; lay the picture on white paper.
      final paper = img.Image(
        width: picture.width,
        height: picture.height,
        numChannels: 3,
      )..clear(img.ColorRgb8(255, 255, 255));
      img.compositeImage(paper, picture);
      picture = paper;
    }
    final smaller = img.encodeJpg(picture, quality: quality);
    await yielder();
    return smaller.length < bytes.length ? Uint8List.fromList(smaller) : bytes;
  } on Object {
    return bytes;
  }
}

/// [shrinkPicture] for every picture in [pictures], one after another.
Future<Map<String, Uint8List>> shrinkPictures(
  Map<String, Uint8List> pictures, {
  PdfYield? yieldToEventLoop,
}) async {
  final result = <String, Uint8List>{};
  for (final entry in pictures.entries) {
    result[entry.key] = entry.value.isEmpty
        ? entry.value
        : await shrinkPicture(entry.value, yieldToEventLoop: yieldToEventLoop);
  }
  return result;
}

Future<void> _yieldNow() => Future<void>.delayed(Duration.zero);
