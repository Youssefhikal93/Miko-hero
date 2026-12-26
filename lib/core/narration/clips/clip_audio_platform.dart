/// Resolves the recorder and player of the current platform.
///
/// Browsers record and play through MediaRecorder and an audio element. Other
/// platforms have no recorder yet and report that plainly, so a story there
/// keeps its device voice.
library;

export 'clip_audio_unsupported.dart'
    if (dart.library.js_interop) 'clip_audio_web.dart'
    show createClipPlayer, createClipRecorder;
