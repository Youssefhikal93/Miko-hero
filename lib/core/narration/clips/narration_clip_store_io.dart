import 'dart:convert';
import 'dart:io';

import 'package:miko_hero/core/narration/clips/narration_clip.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Folder inside the application support directory holding recordings.
const narrationClipDirectoryName = 'narration_clips';

/// Creates the file-backed recording store used on every non-web platform.
NarrationClipStore createNarrationClipStore() => FileNarrationClipStore();

/// Keeps recordings as files in application support, never in a shared folder.
///
/// Each page has an audio file and a small JSON sidecar with its type and text
/// fingerprint. Writes go through a temporary file and a rename, so an
/// interrupted save cannot leave half a recording behind.
class FileNarrationClipStore implements NarrationClipStore {
  /// Creates a store rooted in the platform's application support directory.
  FileNarrationClipStore({
    this.resolveSupportDirectory = getApplicationSupportDirectory,
  });

  /// Resolves the platform folder the store lives in; replaced by tests.
  final Future<Directory> Function() resolveSupportDirectory;

  @override
  /// Reads one page's recording, or null when this device has none.
  Future<NarrationClip?> read(String storyId, int pageIndex) async {
    requireNarrationKey(storyId, pageIndex);
    try {
      final base = await _base(storyId, pageIndex);
      final audio = File('$base.audio');
      final meta = File('$base.json');
      if (!audio.existsSync() || !meta.existsSync()) return null;
      final decoded = jsonDecode(await meta.readAsString());
      if (decoded is! Map) return null;
      final mime = decoded['mimeType'];
      final fingerprint = decoded['fingerprint'];
      if (mime is! String || fingerprint is! String) return null;
      if (!isUsableClipMimeType(mime)) return null;
      return NarrationClip(
        bytes: await audio.readAsBytes(),
        mimeType: mime,
        textFingerprint: fingerprint,
      );
    } on FileSystemException {
      throw const NarrationClipStoreException();
    } on FormatException {
      return null;
    }
  }

  @override
  /// Replaces one page's recording.
  Future<void> write(String storyId, int pageIndex, NarrationClip clip) async {
    requireNarrationKey(storyId, pageIndex);
    try {
      final base = await _base(storyId, pageIndex);
      await _replace(
        '$base.audio',
        (file) => file.writeAsBytes(clip.bytes, flush: true),
      );
      await _replace(
        '$base.json',
        (file) => file.writeAsString(
          jsonEncode(<String, String>{
            'mimeType': clip.mimeType,
            'fingerprint': clip.textFingerprint,
          }),
          flush: true,
        ),
      );
    } on FileSystemException {
      throw const NarrationClipStoreException();
    }
  }

  @override
  /// Drops one page's recording.
  Future<void> remove(String storyId, int pageIndex) async {
    requireNarrationKey(storyId, pageIndex);
    try {
      final base = await _base(storyId, pageIndex);
      for (final path in <String>['$base.audio', '$base.json']) {
        final file = File(path);
        if (file.existsSync()) await file.delete();
      }
    } on FileSystemException {
      throw const NarrationClipStoreException();
    }
  }

  @override
  /// Drops every recording of one story.
  Future<void> removeForStory(String storyId) async {
    if (!isUsableNarrationStoryId(storyId)) return;
    try {
      final directory = await _directory();
      for (final entity in directory.listSync()) {
        if (entity is File &&
            p.basename(entity.path).startsWith('${storyId}_')) {
          await entity.delete();
        }
      }
    } on FileSystemException {
      throw const NarrationClipStoreException();
    }
  }

  @override
  /// Drops every recording on this device.
  Future<void> clear() async {
    try {
      final support = await resolveSupportDirectory();
      final directory = Directory(
        p.join(support.path, narrationClipDirectoryName),
      );
      if (directory.existsSync()) await directory.delete(recursive: true);
    } on FileSystemException {
      throw const NarrationClipStoreException();
    }
  }

  Future<void> _replace(String path, Future<void> Function(File) write) async {
    final pending = File('$path.writing');
    await write(pending);
    await pending.rename(path);
  }

  Future<String> _base(String storyId, int pageIndex) async {
    final directory = await _directory();
    return p.join(directory.path, '${storyId}_$pageIndex');
  }

  Future<Directory> _directory() async {
    final support = await resolveSupportDirectory();
    return Directory(
      p.join(support.path, narrationClipDirectoryName),
    ).create(recursive: true);
  }
}
