import 'dart:typed_data';

import 'package:miko_hero/core/backup/chunked_envelope_codec.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/illustrations/picture_slot.dart';

/// Whether [bytes] begin like a PNG, JPEG or WebP picture.
///
/// Files are untrusted input: anything else is skipped instead of being handed
/// to the image cache, where the reader would try to paint it.
bool looksLikePicture(Uint8List bytes) {
  if (bytes.length < 12) return false;
  final isPng =
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47;
  final isJpeg = bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
  final isWebp =
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50;
  return isPng || isJpeg || isWebp;
}

/// Pictures that were stored, and how to put the cache back as it was.
class PictureWriteReceipt {
  PictureWriteReceipt._(this._store, this._undo, this.skipped);

  final IllustrationStore _store;
  final List<(String, CachedIllustration?)> _undo;

  /// Pictures left out because their bytes were damaged or not a picture.
  final int skipped;

  /// Number of pictures now stored.
  int get written => _undo.length;

  /// Identities of the pictures now stored.
  List<String> get ids => _undo.map((entry) => entry.$1).toList();

  /// Restores every picture this write replaced and removes the new ones.
  ///
  /// Best effort and never throws: it runs on the way out of a failure, where a
  /// second error would hide the first.
  Future<void> rollback() async {
    for (final (id, previous) in _undo.reversed) {
      try {
        if (previous == null) {
          await _store.removeForStory(<String>[id]);
        } else {
          await _store.write(id, previous.bytes, eTag: previous.eTag);
        }
      } on Exception {
        continue;
      }
    }
    _undo.clear();
  }
}

/// Reads pictures out of, and writes them into, the image cache for a file.
class PictureTransfer {
  /// Creates a transfer over one image cache.
  const PictureTransfer(this._store);

  final IllustrationStore _store;

  /// Makes a slot for each of [ids] the cache holds, reading no bytes forward.
  ///
  /// Each picture is read once to learn its size and then dropped, so planning a
  /// backup never holds the library in memory. A picture the cache cannot read
  /// is left out, never reported as a failure.
  Future<List<PictureSlot>> collect(Iterable<String> ids) async {
    final slots = <PictureSlot>[];
    for (final id in ids.toSet()) {
      if (!isUsableIllustrationId(id)) continue;
      try {
        final cached = await _store.read(id);
        if (cached == null ||
            cached.bytes.isEmpty ||
            cached.bytes.length > maximumPictureBytes) {
          continue;
        }
        slots.add(
          PictureSlot(
            id: id,
            length: cached.bytes.length,
            eTag: cached.eTag,
            load: () async => (await _store.read(id))?.bytes,
          ),
        );
      } on Exception {
        continue;
      }
    }
    return slots;
  }

  /// Stores [slots] under [renamed] identities, or their own when absent.
  ///
  /// When [keepPrevious] is true each replaced picture is remembered so
  /// [PictureWriteReceipt.rollback] can put it back. A failing store rolls the
  /// partial write back before the error propagates, so a half-written restore
  /// never leaves the cache mixed.
  Future<PictureWriteReceipt> write(
    List<PictureSlot> slots, {
    Map<String, String> renamed = const <String, String>{},
    bool keepPrevious = true,
  }) async {
    final undo = <(String, CachedIllustration?)>[];
    var skipped = 0;
    final receipt = PictureWriteReceipt._(_store, undo, 0);
    try {
      for (final slot in slots) {
        final id = renamed[slot.id] ?? slot.id;
        final bytes = await slot.load();
        if (bytes == null || !looksLikePicture(bytes)) {
          skipped++;
          continue;
        }
        CachedIllustration? previous;
        if (keepPrevious) previous = await _store.read(id);
        if (previous != null && _sameBytes(previous.bytes, bytes)) {
          continue;
        }
        undo.add((id, previous));
        await _store.write(id, bytes, eTag: slot.eTag);
      }
    } on Object {
      await receipt.rollback();
      rethrow;
    }
    return PictureWriteReceipt._(_store, undo, skipped);
  }

  bool _sameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
