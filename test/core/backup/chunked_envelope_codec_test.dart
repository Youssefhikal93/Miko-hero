import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/backup/chunked_envelope_codec.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/illustrations/picture_slot.dart';

const _password = 'family-safe-password';

Future<Uint8List> _fastKey(BackupKeyDerivation d) async {
  final password = utf8.encode(d.password);
  return Uint8List.fromList(
    List<int>.generate(
      32,
      (i) => d.salt[i % 16] ^ password[i % password.length] ^ i,
    ),
  );
}

/// A body that is not zeros, so a flipped byte or reorder is visible.
Uint8List _bytes(int length, int seed) =>
    Uint8List.fromList(List<int>.generate(length, (i) => (i * 7 + seed) & 255));

ChunkedEnvelopeCodec _codec({
  ChunkedFileKind kind = ChunkedFileKind.backup,
  int? maximumBytes,
}) => ChunkedEnvelopeCodec(
  kind: kind,
  deriver: _fastKey,
  maximumBytes: maximumBytes ?? maximumPictureBackupBytes,
);

void main() {
  test('pictures and the document round-trip across several pieces', () async {
    final pictures = <PictureSlot>[
      PictureSlot.memory(id: 'page-1', bytes: _bytes(1500000, 1)),
      PictureSlot.memory(id: 'hero-abc', bytes: _bytes(40000, 2), eTag: 'v1-x'),
    ];
    final file = await _codec().encode(
      <String, Object?>{'name': 'Miko'},
      pictures,
      _password,
    );

    final opened = await _codec().decode(file, _password);

    expect(opened.document['name'], 'Miko');
    expect(opened.pictures.map((p) => p.id), <String>['page-1', 'hero-abc']);
    expect((await opened.pictures[0].load())!, _bytes(1500000, 1));
    expect(opened.pictures[1].eTag, 'v1-x');
    expect(opened.pictures[0].eTag, isNull);
    // Raw bytes, not base64: the file is barely larger than its pictures.
    expect(file.length, lessThan(1540000 + 2000));
    expect(
      file.length,
      estimateChunkedFileBytes(utf8.encode('{"name":"Miko"}').length, pictures),
    );
  });

  test(
    'a wrong password and an edited byte both fail authentication',
    () async {
      final slots = <PictureSlot>[
        PictureSlot.memory(id: 'p', bytes: _bytes(2200000, 3)),
      ];
      final file = await _codec().encode(<String, Object?>{}, slots, _password);

      await expectLater(
        _codec().decode(file, 'not-the-password'),
        throwsA(isA<BackupAuthenticationException>()),
      );
      // Third piece of three: a change anywhere in the stream is detected.
      final edited = Uint8List.fromList(file)..[file.length - 100] ^= 1;
      await expectLater(
        _codec().decode(edited, _password),
        throwsA(isA<BackupAuthenticationException>()),
      );
    },
  );

  test('dropping the last piece or reordering pieces is refused', () async {
    final slots = <PictureSlot>[
      PictureSlot.memory(id: 'p', bytes: _bytes(2200000, 3)),
    ];
    final file = await _codec().encode(<String, Object?>{}, slots, _password);
    const piece = chunkPlaintextBytes + 16;
    final truncated = file.sublist(0, 34 + 2 * piece);
    await expectLater(
      _codec().decode(truncated, _password),
      throwsA(isA<BackupAuthenticationException>()),
    );
    final swapped = Uint8List.fromList(file)
      ..setRange(34, 34 + piece, file.sublist(34 + piece, 34 + 2 * piece))
      ..setRange(34 + piece, 34 + 2 * piece, file.sublist(34, 34 + piece));
    await expectLater(
      _codec().decode(swapped, _password),
      throwsA(isA<BackupAuthenticationException>()),
    );
  });

  test('a story file and a backup refuse each other', () async {
    final file = await _codec(kind: ChunkedFileKind.story).encode(
      <String, Object?>{},
      <PictureSlot>[PictureSlot.memory(id: 'p', bytes: _bytes(100, 1))],
      _password,
    );
    await expectLater(
      _codec().decode(file, _password),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test('a picture that cannot be read is skipped, the rest survive', () async {
    final slots = <PictureSlot>[
      PictureSlot.memory(id: 'a', bytes: _bytes(3000, 1)),
      PictureSlot(
        id: 'gone',
        length: 5000,
        load: () async => throw StateError('unreadable'),
      ),
      PictureSlot(id: 'changed', length: 5000, load: () async => _bytes(10, 1)),
      PictureSlot.memory(id: 'b', bytes: _bytes(4000, 2)),
    ];
    final file = await _codec().encode(<String, Object?>{}, slots, _password);

    final opened = await _codec().decode(file, _password);

    expect(opened.pictures.map((p) => p.id), <String>['a', 'b']);
  });

  test('a file over the cap is refused when written and when read', () async {
    final slots = <PictureSlot>[
      PictureSlot.memory(id: 'p', bytes: _bytes(5000, 1)),
    ];
    await expectLater(
      _codec(maximumBytes: 4000).encode(<String, Object?>{}, slots, _password),
      throwsA(isA<BackupTooLargeException>()),
    );
    final file = await _codec().encode(<String, Object?>{}, slots, _password);
    await expectLater(
      _codec(maximumBytes: 4000).decode(file, _password),
      throwsA(isA<BackupTooLargeException>()),
    );
  });

  test('a truncated or foreign byte string is a format error', () async {
    final file = await _codec().encode(
      <String, Object?>{},
      const <PictureSlot>[],
      _password,
    );
    await expectLater(
      _codec().decode(file.sublist(0, 20), _password),
      throwsA(isA<BackupFormatException>()),
    );
    final wrongChunkSize = Uint8List.fromList(file)..[31] = 0xFF;
    await expectLater(
      _codec().decode(wrongChunkSize, _password),
      throwsA(isA<BackupFormatException>()),
    );
  });

  test(
    'ids that are not usable cache keys are never written or read',
    () async {
      final slots = <PictureSlot>[
        PictureSlot.memory(id: '../escape', bytes: _bytes(100, 1)),
        PictureSlot.memory(id: 'fine', bytes: _bytes(100, 2)),
      ];
      final file = await _codec().encode(<String, Object?>{}, slots, _password);
      final opened = await _codec().decode(file, _password);
      expect(opened.pictures.map((p) => p.id), <String>['fine']);
    },
  );
}
