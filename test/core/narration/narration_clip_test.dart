import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_store_io.dart';

void main() {
  group('fingerprint', () {
    test('ignores spacing but notices an edit', () {
      final original = narrationTextFingerprint('The moon is bright.');
      expect(narrationTextFingerprint('  The moon   is bright.\n'), original);
      expect(narrationTextFingerprint('The moon is dim.'), isNot(original));
    });

    test('a clip only matches the words it was read from', () {
      final clip = NarrationClip(
        bytes: Uint8List(1),
        mimeType: 'audio/webm',
        textFingerprint: narrationTextFingerprint('Once upon a time.'),
      );
      expect(clip.matches('Once upon a time.'), isTrue);
      expect(clip.matches('Once upon a night.'), isFalse);
    });
  });

  group('file store', () {
    late Directory root;
    late FileNarrationClipStore store;

    setUp(() {
      root = Directory.systemTemp.createTempSync('clips');
      store = FileNarrationClipStore(resolveSupportDirectory: () async => root);
    });
    tearDown(() => root.deleteSync(recursive: true));

    NarrationClip clip(int byte) => NarrationClip(
      bytes: Uint8List.fromList(<int>[byte, byte]),
      mimeType: 'audio/mp4',
      textFingerprint: 'abc-1',
    );

    test('round-trips a clip and replaces it', () async {
      await store.write('story-1', 0, clip(1));
      final read = await store.read('story-1', 0);
      expect(read!.bytes, <int>[1, 1]);
      expect(read.mimeType, 'audio/mp4');
      expect(read.textFingerprint, 'abc-1');
      await store.write('story-1', 0, clip(2));
      expect((await store.read('story-1', 0))!.bytes, <int>[2, 2]);
      expect(await store.read('story-1', 1), isNull);
    });

    test('deleting one story keeps every other story', () async {
      await store.write('story-1', 0, clip(1));
      await store.write('story-1', 1, clip(1));
      await store.write('story-12', 0, clip(3));
      await store.removeForStory('story-1');
      expect(await store.read('story-1', 0), isNull);
      expect(await store.read('story-1', 1), isNull);
      expect(await store.read('story-12', 0), isNotNull);
    });

    test('clear removes everything and refuses unsafe keys', () async {
      await store.write('story-1', 0, clip(1));
      await store.clear();
      expect(await store.read('story-1', 0), isNull);
      expect(
        () => store.write('../escape', 0, clip(1)),
        throwsA(isA<NarrationClipStoreException>()),
      );
    });
  });
}
