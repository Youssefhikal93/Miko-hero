import 'dart:async';
import 'dart:js_interop';

import 'package:miko_hero/core/narration/clips/narration_clip.dart';
import 'package:web/web.dart' as web;

/// Browser database this device keeps parent recordings in.
const narrationClipDatabaseName = 'miko_hero_narration';

/// Object store holding one record per story page.
const narrationClipObjectStoreName = 'clips';

/// Creates the IndexedDB-backed recording store used on web.
NarrationClipStore createNarrationClipStore() => IndexedDbNarrationClipStore();

/// Keeps recordings in IndexedDB, which stores audio bytes as bytes.
class IndexedDbNarrationClipStore implements NarrationClipStore {
  Future<web.IDBDatabase>? _database;

  @override
  /// Reads one page's recording, or null when this browser has none.
  Future<NarrationClip?> read(String storyId, int pageIndex) async {
    requireNarrationKey(storyId, pageIndex);
    final stored = await _run(
      'readonly',
      (store) => store.get(_key(storyId, pageIndex).toJS),
    );
    if (stored == null || !stored.isA<JSObject>()) return null;
    final record = stored as _StoredClip;
    final bytes = record.bytes;
    final mime = record.mimeType?.toDart;
    final fingerprint = record.fingerprint?.toDart;
    if (bytes == null ||
        mime == null ||
        fingerprint == null ||
        !isUsableClipMimeType(mime)) {
      return null;
    }
    return NarrationClip(
      bytes: bytes.toDart,
      mimeType: mime,
      textFingerprint: fingerprint,
    );
  }

  @override
  /// Replaces one page's recording.
  Future<void> write(String storyId, int pageIndex, NarrationClip clip) async {
    requireNarrationKey(storyId, pageIndex);
    await _run(
      'readwrite',
      (store) => store.put(
        _StoredClip(
          bytes: clip.bytes.toJS,
          mimeType: clip.mimeType.toJS,
          fingerprint: clip.textFingerprint.toJS,
        ),
        _key(storyId, pageIndex).toJS,
      ),
    );
  }

  @override
  /// Drops one page's recording.
  Future<void> remove(String storyId, int pageIndex) async {
    requireNarrationKey(storyId, pageIndex);
    await _run(
      'readwrite',
      (store) => store.delete(_key(storyId, pageIndex).toJS),
    );
  }

  @override
  /// Drops every recording of one story.
  Future<void> removeForStory(String storyId) async {
    if (!isUsableNarrationStoryId(storyId)) return;
    final range = web.IDBKeyRange.bound(
      '${storyId}_'.toJS,
      '${storyId}_\uffff'.toJS,
    );
    await _run('readwrite', (store) => store.delete(range));
  }

  @override
  /// Drops every recording in this browser.
  Future<void> clear() async {
    await _run('readwrite', (store) => store.clear());
  }

  String _key(String storyId, int pageIndex) => '${storyId}_$pageIndex';

  /// Runs one request in its own transaction and waits until it is on disk.
  ///
  /// A request succeeds before its transaction commits, so a full device is
  /// only known at the commit. A browser may also drop the connection, for
  /// example while an iPhone app is away, so a failure opens a new one and tries
  /// once more. What the browser throws is not an [Exception], hence `Object`.
  Future<JSAny?> _run(
    String mode,
    web.IDBRequest Function(web.IDBObjectStore store) ask,
  ) async {
    for (var retried = false; ; retried = true) {
      try {
        final database = await (_database ??= _open());
        final transaction = database.transaction(
          narrationClipObjectStoreName.toJS,
          mode,
        );
        return await _committed(
          transaction,
          ask(transaction.objectStore(narrationClipObjectStoreName)),
        );
      } on Object {
        _database = null;
        if (retried) throw const NarrationClipStoreException();
      }
    }
  }

  /// Awaits the commit of [transaction] and returns what [request] answered.
  Future<JSAny?> _committed(
    web.IDBTransaction transaction,
    web.IDBRequest request,
  ) {
    final completer = Completer<JSAny?>();
    final failed = ((web.Event event) {
      if (!completer.isCompleted) {
        completer.completeError(const NarrationClipStoreException());
      }
    }).toJS;
    transaction
      ..oncomplete = ((web.Event event) {
        if (!completer.isCompleted) completer.complete(request.result);
      }).toJS
      ..onerror = failed
      ..onabort = failed;
    return completer.future;
  }

  Future<web.IDBDatabase> _open() {
    final request = web.window.indexedDB.open(narrationClipDatabaseName, 1);
    request.onupgradeneeded = ((web.Event event) {
      final database = request.result as web.IDBDatabase;
      if (!database.objectStoreNames.contains(narrationClipObjectStoreName)) {
        database.createObjectStore(narrationClipObjectStoreName);
      }
    }).toJS;
    return _completed(request).then((result) {
      if (result == null || !result.isA<web.IDBDatabase>()) {
        throw const NarrationClipStoreException();
      }
      return result as web.IDBDatabase;
    });
  }

  Future<JSAny?> _completed(web.IDBRequest request) {
    final completer = Completer<JSAny?>();
    request.onsuccess = ((web.Event event) {
      if (!completer.isCompleted) completer.complete(request.result);
    }).toJS;
    request.onerror = ((web.Event event) {
      if (!completer.isCompleted) {
        completer.completeError(const NarrationClipStoreException());
      }
    }).toJS;
    return completer.future;
  }
}

/// One stored record: encoded audio, its type and the page-text fingerprint.
extension type _StoredClip._(JSObject _) implements JSObject {
  external factory _StoredClip({
    JSUint8Array bytes,
    JSString mimeType,
    JSString fingerprint,
  });

  external JSUint8Array? get bytes;
  external JSString? get mimeType;
  external JSString? get fingerprint;
}
