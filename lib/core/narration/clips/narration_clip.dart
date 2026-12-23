import 'dart:typed_data';

/// Shape a story identity must have to be used as a recording key.
///
/// Story identities are generated digits or uuids. Refusing everything else at
/// this boundary means no platform store ever has to sanitize a file name or an
/// object-store key itself, and `_` can safely separate story from page.
final narrationStoryIdPattern = RegExp(r'^[A-Za-z0-9-]{1,64}$');

/// Longest recording kept for one page, which also bounds its size on disk.
const narrationClipMaxDuration = Duration(seconds: 90);

/// Whether [storyId] is usable as a recording key on every platform.
bool isUsableNarrationStoryId(String storyId) {
  return narrationStoryIdPattern.hasMatch(storyId);
}

/// Requires a usable story identity and page before they reach storage.
void requireNarrationKey(String storyId, int pageIndex) {
  if (!isUsableNarrationStoryId(storyId) || pageIndex < 0 || pageIndex > 999) {
    throw const NarrationClipStoreException();
  }
}

/// Fingerprint of one page's prose, saved next to the recording of that page.
///
/// A recording is only played while the page still has the words that were read
/// aloud. Editing a page changes the fingerprint, so the old voice is left
/// silent instead of reading text the page no longer has. Whitespace is
/// normalised first so a trailing space is not an edit.
String narrationTextFingerprint(String text) {
  final normalized = text.trim().replaceAll(RegExp(r'\s+'), ' ');
  var first = 0x811c9dc5;
  var second = 0x01000193;
  for (final unit in normalized.codeUnits) {
    first = ((first ^ unit) * 0x01000193) & 0xffffffff;
    second = ((second ^ unit) * 0x85ebca6b + 0x27d4eb2f) & 0xffffffff;
  }
  String hex(int value) => value.toRadixString(16).padLeft(8, '0');
  return '${hex(first)}${hex(second)}-${normalized.length}';
}

/// Whether [mimeType] is a plain audio type safe to store and hand back.
bool isUsableClipMimeType(String mimeType) {
  return RegExp(
        r'^audio/[A-Za-z0-9.+-]+(;[ A-Za-z0-9=.,+-]*)?$',
      ).hasMatch(mimeType) &&
      mimeType.length <= 80;
}

/// One parent's recording of one story page, kept only on this device.
class NarrationClip {
  /// Creates a clip from encoded audio and the page text it was read from.
  const NarrationClip({
    required this.bytes,
    required this.mimeType,
    required this.textFingerprint,
  });

  /// Encoded audio exactly as the browser recorder produced it.
  ///
  /// Chrome and Firefox produce WebM or Ogg; Safari on iPhone produces MP4.
  /// The bytes are never converted, so each browser plays what it recorded.
  final Uint8List bytes;

  /// Audio type of [bytes], for example `audio/webm` or `audio/mp4`.
  final String mimeType;

  /// [narrationTextFingerprint] of the page text this clip was read from.
  final String textFingerprint;

  /// Whether this clip still belongs to [pageText].
  bool matches(String pageText) {
    return textFingerprint == narrationTextFingerprint(pageText);
  }
}

/// Reports that the platform recording store could not be read or written.
class NarrationClipStoreException implements Exception {
  /// Creates a stable store failure.
  const NarrationClipStoreException();

  /// Keeps diagnostics free of any story identity, path, or audio.
  @override
  String toString() => 'The narration recording store is not usable.';
}

/// Per-page recordings kept outside the story library and outside every export.
///
/// Audio is far too large for the preference store the library lives in, and it
/// is deliberately not part of a story: PDFs, shared story files and backups
/// never read this store.
abstract class NarrationClipStore {
  /// Reads one page's recording, or null when this device has none.
  Future<NarrationClip?> read(String storyId, int pageIndex);

  /// Replaces one page's recording.
  Future<void> write(String storyId, int pageIndex, NarrationClip clip);

  /// Drops one page's recording.
  Future<void> remove(String storyId, int pageIndex);

  /// Drops every recording of one story.
  Future<void> removeForStory(String storyId);

  /// Drops every recording on this device.
  Future<void> clear();
}
