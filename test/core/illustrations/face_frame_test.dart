import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/illustrations/person_reference.dart';

Future<String> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFCC8844),
  );
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return base64Encode(data!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a stored frame must be finite and inside its ranges', () {
    expect(FaceFrame.tryParse({'x': 0.1, 'y': 0.2, 'size': 0.5}), isNotNull);
    expect(FaceFrame.tryParse({'x': -0.1, 'y': 0, 'size': 0.5}), isNull);
    expect(FaceFrame.tryParse({'x': 0, 'y': 0, 'size': 0.05}), isNull);
    expect(FaceFrame.tryParse({'x': 0, 'y': 0, 'size': 1.5}), isNull);
    expect(FaceFrame.tryParse({'x': 'a', 'y': 0, 'size': 1}), isNull);
    expect(FaceFrame.tryParse(null), isNull);
    expect(FaceFrame.tryParse({'x': double.nan, 'y': 0, 'size': 1}), isNull);
  });

  test('the square always stays inside the photo', () {
    const frame = FaceFrame(x: 0.9, y: 0.9, size: 0.5);
    final box = frame.pixels(200, 400);
    expect(box.side, 100);
    expect(box.left + box.side, lessThanOrEqualTo(200));
    expect(box.top + box.side, lessThanOrEqualTo(400));
  });

  test('a photo without a frame is cut from the top, or the middle', () {
    expect(FaceFrame.automatic(200, 400).pixels(200, 400).top, 0);
    final landscape = FaceFrame.automatic(400, 200).pixels(400, 200);
    expect(landscape.left, 100);
    expect(landscape.side, 200);
  });

  test('the face crop is a square PNG small enough for the model', () async {
    final photo = await _png(60, 90);
    final cropped = await faceCropPng(
      photo,
      const FaceFrame(x: 0.1, y: 0.1, size: 0.5),
      edge: 64,
    );
    final bytes = base64Decode(cropped);
    expect(bytes.take(4), <int>[0x89, 0x50, 0x4E, 0x47]);
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    expect((image.width, image.height), (64, 64));
    expect(faceCropEdge, lessThan(512));
    expect(await faceCropPng(photo, null, edge: 32), isNotEmpty);
  });

  test('references fill four slots person by person, best first', () {
    ReferenceImage face(String id) =>
        ReferenceImage(role: ReferenceRole.face, base64: 'f$id');
    ReferenceImage drawn(String id) =>
        ReferenceImage(role: ReferenceRole.drawn, base64: 'd$id');
    final two = allocateReferences([
      [face('a'), drawn('a')],
      [face('b'), drawn('b')],
      [face('c'), drawn('c')],
    ]);
    expect(two.map((r) => r.base64), ['fa', 'fb', 'fc', 'da']);
    final alone = allocateReferences([
      [face('a'), drawn('a')],
    ]);
    expect(alone.map((r) => r.base64), ['fa', 'da']);
    expect(allocateReferences(<List<ReferenceImage>>[]), isEmpty);
  });

  test('the hero version follows photo, frame, words and gender', () async {
    final photo = await _png(20, 20);
    final other = await _png(21, 20);
    PersonReference person({
      String? photoBase64,
      FaceFrame? frame,
      String words = '',
      String gender = 'girl',
    }) => PersonReference(
      id: 'p1',
      photoBase64: photoBase64 ?? photo,
      gender: gender,
      faceFrame: frame,
      appearance: words,
    );
    final base = await person().heroVersion();
    expect(await person().heroVersion(), base);
    expect(await person(photoBase64: other).heroVersion(), isNot(base));
    expect(
      await person(frame: const FaceFrame(x: 0, y: 0, size: 0.5)).heroVersion(),
      isNot(base),
    );
    expect(await person(words: 'red glasses').heroVersion(), isNot(base));
    expect(await person(gender: 'boy').heroVersion(), isNot(base));
    expect(await person(words: '  ').heroVersion(), base);
    final key = await person().heroKey();
    expect(RegExp(r'^hero-[0-9a-f]{48}$').hasMatch(key), isTrue);
    expect(
      key,
      isNot(
        await PersonReference(
          id: 'p2',
          photoBase64: photo,
          gender: 'girl',
        ).heroKey(),
      ),
    );
  });
}
