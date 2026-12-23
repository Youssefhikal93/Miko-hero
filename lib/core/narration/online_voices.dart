/// Resolves the browser's list of online voices, which only a browser has.
///
/// Both platform files expose the same `listOnlineVoices()`, so the narration
/// service calls it without knowing where it runs.
library;

export 'online_voices_device.dart'
    if (dart.library.js_interop) 'online_voices_web.dart';
