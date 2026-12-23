/// Single entry point that resolves the recording store of the current platform.
///
/// Web keeps recordings in IndexedDB; every other platform keeps them as files
/// under the application support directory. Callers import only this library.
library;

export 'narration_clip_store_web.dart'
    if (dart.library.io) 'narration_clip_store_io.dart'
    show createNarrationClipStore;
