/// Resolves what the speech plugin leaves out in a browser: which voices are
/// online, a cancel that always works, and unlocking speech from a tap.
///
/// Both platform files expose the same functions, so narration calls them
/// without knowing where it runs.
library;

export 'online_voices_device.dart'
    if (dart.library.js_interop) 'online_voices_web.dart';
