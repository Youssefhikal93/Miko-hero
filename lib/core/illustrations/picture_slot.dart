import 'dart:typed_data';

/// One stored picture on its way into, or out of, an encrypted file.
///
/// The bytes are loaded on demand so a backup of a large library never has to
/// hold every picture in memory at once: [length] is known up front, which is
/// what lets the file size be shown and the output buffer sized before a single
/// picture is read for encryption.
class PictureSlot {
  /// Creates a slot whose bytes are fetched by [load] when they are needed.
  const PictureSlot({
    required this.id,
    required this.length,
    required this.load,
    this.eTag,
  });

  /// Creates a slot whose bytes are already in memory.
  PictureSlot.memory({required this.id, required Uint8List bytes, this.eTag})
    : length = bytes.length,
      load = (() async => bytes);

  /// Cache identity of the picture on the device that wrote it.
  final String id;

  /// Size in bytes the picture had when the slot was made.
  final int length;

  /// Version label stored beside the picture, absent for page pictures.
  final String? eTag;

  /// Reads the picture bytes, or null when they can no longer be read.
  final Future<Uint8List?> Function() load;
}
