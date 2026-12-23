/// Resolves the background-sound player of the current platform.
///
/// Browsers build the sound with the Web Audio API. Other platforms report it
/// as unsupported, and the reader then hides the choice.
library;

export 'ambience_unsupported.dart'
    if (dart.library.js_interop) 'ambience_web.dart'
    show createAmbiencePlayer;
