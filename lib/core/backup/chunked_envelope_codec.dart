import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';
import 'package:flutter/foundation.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/illustrations/picture_slot.dart';

/// Largest encrypted backup that carries pictures.
///
/// A rendered page is roughly one megabyte, so this holds a library of about
/// two hundred pictures. Opening a file needs about twice its size in memory
/// (the file and what it decrypts to), which is why the cap stops here rather
/// than at a number a phone browser could not survive.
const maximumPictureBackupBytes = 256 * 1024 * 1024;

/// Most pictures one encrypted file may declare.
const maximumPicturesPerFile = 5000;

/// Largest single picture accepted from a file.
const maximumPictureBytes = 16 * 1024 * 1024;

/// Largest JSON document (the library or one story) accepted from a file.
const maximumDocumentBytes = 64 * 1024 * 1024;

/// Size of one independently authenticated piece of the encrypted stream.
const chunkPlaintextBytes = 1024 * 1024;

/// Which kind of file a chunked container holds.
enum ChunkedFileKind {
  /// A complete family backup.
  backup(1, 'iam-hero-backup:v2'),

  /// One exported story.
  story(2, 'iam-hero-story:v2');

  const ChunkedFileKind(this.code, this.associatedData);

  /// Byte written into the header.
  final int code;

  /// Authenticated associated data bound to every chunk of this kind.
  final String associatedData;
}

/// A decrypted chunked container: its JSON document and its pictures.
class ChunkedContents {
  /// Groups what [ChunkedEnvelopeCodec.decode] recovered.
  const ChunkedContents({required this.document, required this.pictures});

  /// The library or story JSON.
  final Map<String, Object?> document;

  /// Pictures in file order; each one's bytes are a view into the decrypted
  /// stream, so nothing is copied until a picture is stored.
  final List<PictureSlot> pictures;
}

const _magic = <int>[0x49, 0x41, 0x4D, 0x48];
const _containerVersion = 2;
const _headerLength = 34;
const _saltLength = 16;
const _noncePrefixLength = 8;
const _macLength = 16;
const _recordEnd = 0;
const _recordDocument = 1;
const _recordPicture = 2;
const _recordSkipped = 3;
const _recordPad = 4;

/// Whether [bytes] start with the chunked container's signature.
bool isChunkedContainer(Uint8List bytes) {
  if (bytes.length < _magic.length) return false;
  for (var i = 0; i < _magic.length; i++) {
    if (bytes[i] != _magic[i]) return false;
  }
  return true;
}

/// Encrypts a JSON document and any number of pictures as one binary file.
///
/// Pictures are raw bytes in the file, not base64 inside JSON, so a file is
/// the size of its pictures rather than two thirds larger. The stream is cut
/// into one-megabyte pieces that are each authenticated with AES-256-GCM,
/// under a key from the same Argon2id derivation the older files use. Each
/// piece's associated data carries the header, its position and whether it is
/// the last, so pieces cannot be reordered, dropped from the end or moved
/// between files. Encrypting piece by piece hands control back to the browser
/// between pieces, so the page keeps painting while a large library is sealed.
class ChunkedEnvelopeCodec {
  /// Creates a codec for one file kind.
  ///
  /// [deriver] lets tests skip the isolate hop; [maximumBytes] lets tests use a
  /// small cap.
  ChunkedEnvelopeCodec({
    required this.kind,
    BackupKeyDeriver? deriver,
    this.maximumBytes = maximumPictureBackupBytes,
  }) : _derive = deriver ?? _computeKey,
       _cipher = AesGcm.with256bits();

  /// File kind this codec writes and requires.
  final ChunkedFileKind kind;

  /// Largest file this codec writes or reads.
  final int maximumBytes;

  final BackupKeyDeriver _derive;
  final AesGcm _cipher;

  /// Encrypts [document] and [pictures] with a new salt and nonce prefix.
  ///
  /// A picture that can no longer be read, or whose size changed since its slot
  /// was made, is left out and the rest are kept: losing a picture never costs
  /// the file.
  Future<Uint8List> encode(
    Map<String, Object?> document,
    List<PictureSlot> pictures,
    String password,
  ) async {
    if (password.length < minimumBackupPasswordLength) {
      throw ArgumentError.value(password, 'password');
    }
    final documentBytes = utf8.encode(jsonEncode(document));
    // A document this codec would refuse to read back is never written.
    if (documentBytes.length > maximumDocumentBytes) {
      throw const BackupTooLargeException();
    }
    final usable = pictures
        .where((slot) => _storable(slot))
        .take(maximumPicturesPerFile)
        .toList(growable: false);
    final plainTotal = _plainLength(documentBytes.length, usable);
    final chunkCount =
        (plainTotal + chunkPlaintextBytes - 1) ~/ chunkPlaintextBytes;
    final fileLength = _headerLength + plainTotal + chunkCount * _macLength;
    if (fileLength > maximumBytes) throw const BackupTooLargeException();

    final salt = Uint8List.fromList(randomBytes(_saltLength));
    final noncePrefix = Uint8List.fromList(randomBytes(_noncePrefixLength));
    final header = Uint8List(_headerLength);
    header.setRange(0, 4, _magic);
    header[4] = _containerVersion;
    header[5] = kind.code;
    header.setRange(6, 6 + _saltLength, salt);
    header.setRange(22, 22 + _noncePrefixLength, noncePrefix);
    ByteData.sublistView(header).setUint32(30, chunkPlaintextBytes);
    final key = await _deriveKey(password, salt);

    final output = Uint8List(fileLength)..setRange(0, _headerLength, header);
    final sink = _ChunkSink(
      cipher: _cipher,
      key: key,
      header: header,
      kind: kind,
      noncePrefix: noncePrefix,
      output: output,
      plainTotal: plainTotal,
    );
    await sink.add(_documentRecordHead(documentBytes.length));
    await sink.add(documentBytes);
    var savedBytes = 0;
    for (final slot in usable) {
      final bytes = await _tryLoad(slot);
      final idBytes = ascii.encode(slot.id);
      if (bytes == null || bytes.length != slot.length) {
        await sink.add(
          Uint8List.fromList(<int>[_recordSkipped, idBytes.length]),
        );
        await sink.add(idBytes);
        savedBytes += _pictureRecordLength(slot) - (2 + idBytes.length);
        continue;
      }
      await sink.add(_pictureRecordHead(slot, idBytes));
      await sink.add(bytes);
    }
    if (savedBytes > 0) {
      final pad = Uint8List(savedBytes);
      pad[0] = _recordPad;
      ByteData.sublistView(pad).setUint32(1, savedBytes - 5);
      await sink.add(pad);
    }
    await sink.add(Uint8List.fromList(<int>[_recordEnd]));
    await sink.finish();
    return output;
  }

  /// Authenticates, decrypts and parses one chunked container.
  ///
  /// Every length and count read from the file is bounded before it is used.
  /// Nothing is returned until every piece has authenticated, so a truncated,
  /// reordered or edited file yields no partial result.
  Future<ChunkedContents> decode(Uint8List bytes, String password) async {
    if (bytes.length > maximumBytes) throw const BackupTooLargeException();
    final header = _validatedHeader(bytes);
    final salt = Uint8List.sublistView(bytes, 6, 6 + _saltLength);
    final noncePrefix = Uint8List.sublistView(
      bytes,
      22,
      22 + _noncePrefixLength,
    );
    final cipherLength = bytes.length - _headerLength;
    const pieceLength = chunkPlaintextBytes + _macLength;
    final chunkCount = (cipherLength + pieceLength - 1) ~/ pieceLength;
    final lastPiece = cipherLength - (chunkCount - 1) * pieceLength;
    if (chunkCount < 1 || lastPiece <= _macLength) {
      throw const BackupFormatException();
    }
    final plainTotal = cipherLength - chunkCount * _macLength;
    final key = await _deriveKey(password, Uint8List.fromList(salt));
    final plain = Uint8List(plainTotal);
    var plainOffset = 0;
    for (var index = 0; index < chunkCount; index++) {
      final start = _headerLength + index * pieceLength;
      final isLast = index == chunkCount - 1;
      final length = isLast ? lastPiece : pieceLength;
      final box = SecretBox(
        Uint8List.sublistView(bytes, start, start + length - _macLength),
        nonce: _nonce(noncePrefix, index),
        mac: Mac(
          Uint8List.sublistView(
            bytes,
            start + length - _macLength,
            start + length,
          ),
        ),
      );
      try {
        final clear = await _cipher.decrypt(
          box,
          secretKey: key,
          aad: _aad(kind, header, index, isLast),
        );
        plain.setRange(plainOffset, plainOffset + clear.length, clear);
        plainOffset += clear.length;
      } on SecretBoxAuthenticationError {
        throw const BackupAuthenticationException();
      }
    }
    try {
      return _parse(plain);
    } on RangeError {
      throw const BackupFormatException();
    } on FormatException {
      throw const BackupFormatException();
    }
  }

  /// Checks signature, version, kind and the one chunk size this build reads.
  Uint8List _validatedHeader(Uint8List bytes) {
    if (bytes.length < _headerLength + _macLength + 1 ||
        !isChunkedContainer(bytes) ||
        bytes[4] != _containerVersion ||
        bytes[5] != kind.code ||
        ByteData.sublistView(bytes).getUint32(30) != chunkPlaintextBytes) {
      throw const BackupFormatException();
    }
    return Uint8List.fromList(bytes.sublist(0, _headerLength));
  }

  /// Reads the record stream, refusing anything outside the declared bounds.
  ChunkedContents _parse(Uint8List plain) {
    final view = ByteData.sublistView(plain);
    var offset = 0;
    Map<String, Object?>? document;
    final pictures = <PictureSlot>[];
    final seen = <String>{};
    while (true) {
      final type = plain[offset++];
      if (type == _recordEnd) break;
      switch (type) {
        case _recordDocument:
          final length = view.getUint32(offset);
          offset += 4;
          if (document != null ||
              length > maximumDocumentBytes ||
              offset + length > plain.length) {
            throw const BackupFormatException();
          }
          final decoded = jsonDecode(
            utf8.decode(Uint8List.sublistView(plain, offset, offset + length)),
          );
          if (decoded is! Map<String, Object?>) {
            throw const BackupFormatException();
          }
          document = decoded;
          offset += length;
        case _recordPicture:
          final idLength = plain[offset++];
          final id = ascii.decode(
            Uint8List.sublistView(plain, offset, offset + idLength),
          );
          offset += idLength;
          final tagLength = view.getUint16(offset);
          offset += 2;
          if (tagLength > 256) throw const BackupFormatException();
          final tag = utf8.decode(
            Uint8List.sublistView(plain, offset, offset + tagLength),
          );
          offset += tagLength;
          final length = view.getUint32(offset);
          offset += 4;
          if (length > maximumPictureBytes || offset + length > plain.length) {
            throw const BackupFormatException();
          }
          final data = Uint8List.sublistView(plain, offset, offset + length);
          offset += length;
          if (pictures.length >= maximumPicturesPerFile ||
              !isUsableIllustrationId(id) ||
              !seen.add(id)) {
            continue;
          }
          pictures.add(
            PictureSlot.memory(
              id: id,
              bytes: data,
              eTag: tag.isEmpty ? null : tag,
            ),
          );
        case _recordSkipped:
          offset += plain[offset] + 1;
        case _recordPad:
          offset += 4 + view.getUint32(offset);
        default:
          throw const BackupFormatException();
      }
      if (offset > plain.length) throw const BackupFormatException();
    }
    if (document == null || offset != plain.length) {
      throw const BackupFormatException();
    }
    return ChunkedContents(document: document, pictures: pictures);
  }

  Future<SecretKey> _deriveKey(String password, Uint8List salt) async {
    final bytes = await _derive(
      BackupKeyDerivation(password: password, salt: salt),
    );
    return SecretKey(bytes);
  }
}

/// Moves the Argon2id work off the UI thread where isolates exist.
Future<Uint8List> _computeKey(BackupKeyDerivation derivation) {
  return compute(deriveBackupKey, derivation);
}

bool _storable(PictureSlot slot) {
  return isUsableIllustrationId(slot.id) &&
      slot.length > 0 &&
      slot.length <= maximumPictureBytes &&
      (slot.eTag?.length ?? 0) <= 256;
}

int _pictureRecordLength(PictureSlot slot) {
  return 1 +
      1 +
      slot.id.length +
      2 +
      utf8.encode(slot.eTag ?? '').length +
      4 +
      slot.length;
}

Uint8List _documentRecordHead(int length) {
  final head = Uint8List(5)..[0] = _recordDocument;
  ByteData.sublistView(head).setUint32(1, length);
  return head;
}

Uint8List _pictureRecordHead(PictureSlot slot, List<int> idBytes) {
  final tag = utf8.encode(slot.eTag ?? '');
  final head = Uint8List(1 + 1 + idBytes.length + 2 + tag.length + 4);
  var offset = 0;
  head[offset++] = _recordPicture;
  head[offset++] = idBytes.length;
  head.setRange(offset, offset + idBytes.length, idBytes);
  offset += idBytes.length;
  ByteData.sublistView(head).setUint16(offset, tag.length);
  offset += 2;
  head.setRange(offset, offset + tag.length, tag);
  offset += tag.length;
  ByteData.sublistView(head).setUint32(offset, slot.length);
  return head;
}

Future<Uint8List?> _tryLoad(PictureSlot slot) async {
  try {
    return await slot.load();
  } on Object {
    return null;
  }
}

Uint8List _nonce(Uint8List prefix, int index) {
  final nonce = Uint8List(12)..setRange(0, _noncePrefixLength, prefix);
  ByteData.sublistView(nonce).setUint32(_noncePrefixLength, index);
  return nonce;
}

List<int> _aad(ChunkedFileKind kind, Uint8List header, int index, bool isLast) {
  final tail = Uint8List(5);
  ByteData.sublistView(tail).setUint32(0, index);
  tail[4] = isLast ? 1 : 0;
  return <int>[...utf8.encode(kind.associatedData), ...header, ...tail];
}

/// Fills one-megabyte pieces from a stream of byte runs and seals each one.
class _ChunkSink {
  _ChunkSink({
    required this.cipher,
    required this.key,
    required this.header,
    required this.kind,
    required this.noncePrefix,
    required this.output,
    required this.plainTotal,
  }) : _buffer = Uint8List(
         plainTotal < chunkPlaintextBytes ? plainTotal : chunkPlaintextBytes,
       );

  final AesGcm cipher;
  final SecretKey key;
  final Uint8List header;
  final ChunkedFileKind kind;
  final Uint8List noncePrefix;
  final Uint8List output;
  final int plainTotal;

  Uint8List _buffer;
  int _filled = 0;
  int _plainOffset = 0;
  int _index = 0;
  int _outputOffset = _headerLength;

  /// Appends [data], sealing every piece that fills up on the way.
  Future<void> add(List<int> data) async {
    var position = 0;
    while (position < data.length) {
      final room = _buffer.length - _filled;
      final take = data.length - position < room
          ? data.length - position
          : room;
      _buffer.setRange(_filled, _filled + take, data, position);
      _filled += take;
      position += take;
      if (_filled == _buffer.length) await _seal();
    }
  }

  /// Confirms the declared total was written exactly.
  Future<void> finish() async {
    if (_plainOffset != plainTotal || _filled != 0) {
      throw StateError('Encrypted stream length mismatch.');
    }
  }

  Future<void> _seal() async {
    final length = _filled;
    final isLast = _plainOffset + length == plainTotal;
    final box = await cipher.encrypt(
      Uint8List.sublistView(_buffer, 0, length),
      secretKey: key,
      nonce: _nonce(noncePrefix, _index),
      aad: _aad(kind, header, _index, isLast),
    );
    output.setRange(_outputOffset, _outputOffset + length, box.cipherText);
    _outputOffset += length;
    output.setRange(_outputOffset, _outputOffset + _macLength, box.mac.bytes);
    _outputOffset += _macLength;
    _plainOffset += length;
    _index++;
    _filled = 0;
    final remaining = plainTotal - _plainOffset;
    if (remaining > 0 && remaining < _buffer.length) {
      _buffer = Uint8List(remaining);
    }
  }
}

int _plainLength(int documentBytes, List<PictureSlot> pictures) {
  var total = 1 + 4 + documentBytes + 1;
  for (final slot in pictures) {
    total += _pictureRecordLength(slot);
  }
  return total;
}

/// Size of the file [ChunkedEnvelopeCodec.encode] would write, without writing.
///
/// Shown to a parent before they choose to include pictures, so it counts the
/// header, every record and every piece's authentication tag.
int estimateChunkedFileBytes(int documentBytes, List<PictureSlot> pictures) {
  final usable = pictures.where(_storable).take(maximumPicturesPerFile);
  final plain = _plainLength(documentBytes, usable.toList(growable: false));
  final chunks = (plain + chunkPlaintextBytes - 1) ~/ chunkPlaintextBytes;
  return _headerLength + plain + chunks * _macLength;
}
