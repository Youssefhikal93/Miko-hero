import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:miko_hero/core/export/story_pdf_pictures.dart';
import 'package:pdf/widgets.dart' as pw;

/// A noisy picture: dull to compress, so a smaller JPEG is a real saving.
Uint8List _photo({int width = 1600, int height = 1200, bool alpha = false}) {
  final image = img.Image(
    width: width,
    height: height,
    numChannels: alpha ? 4 : 3,
  );
  var seed = 7;
  for (final pixel in image) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    pixel
      ..r = (seed >> 3) & 255
      ..g = (seed >> 11) & 255
      ..b = (seed >> 19) & 255;
    if (alpha) pixel.a = 200;
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  group('pictureFit', () {
    test('trims a little and keeps the middle', () {
      expect(pictureFit(1000, 1000, 400, 500), pw.BoxFit.cover);
    });

    test('shows the whole picture rather than cut a large part away', () {
      expect(pictureFit(1600, 900, 300, 600), pw.BoxFit.contain);
    });

    test('a frame of the picture\'s own shape never crops', () {
      expect(pictureFit(800, 600, 400, 300), pw.BoxFit.cover);
    });

    test('unusable sizes show the picture whole', () {
      expect(pictureFit(0, 0, 100, 100), pw.BoxFit.contain);
    });
  });

  group('shrinkPicture', () {
    test('saves a big picture as a smaller one', () async {
      final original = _photo();

      final smaller = await shrinkPicture(original);

      expect(smaller.length, lessThan(original.length ~/ 4));
      final decoded = img.decodeImage(smaller)!;
      expect(decoded.width, lessThanOrEqualTo(smallPictureLongSide));
      expect(decoded.width / decoded.height, closeTo(1600 / 1200, 0.01));
    });

    test('lays a see-through picture on white paper', () async {
      final smaller = await shrinkPicture(_photo(alpha: true));

      expect(img.decodeImage(smaller), isNotNull);
    });

    test('hands a damaged picture back untouched', () async {
      final damaged = Uint8List.fromList(
        List<int>.generate(500, (i) => i % 256),
      );

      expect(await shrinkPicture(damaged), same(damaged));
    });

    test('hands back a picture it could not make smaller', () async {
      final tiny = Uint8List.fromList(
        img.encodePng(img.Image(width: 2, height: 2, numChannels: 3)),
      );

      expect(await shrinkPicture(tiny), same(tiny));
    });

    test('yields so a page that is waiting is not frozen', () async {
      var yields = 0;

      await shrinkPicture(_photo(), yieldToEventLoop: () async => yields++);

      expect(yields, greaterThanOrEqualTo(3));
    });

    test('shrinks every picture and leaves empty ones alone', () async {
      final result = await shrinkPictures(<String, Uint8List>{
        'a': _photo(width: 1300, height: 1300),
        'empty': Uint8List(0),
      });

      expect(
        result['a']!.length,
        lessThan(_photo(width: 1300, height: 1300).length),
      );
      expect(result['empty'], isEmpty);
    });
  });
}
