import 'dart:ui' show VoidCallback;

/// The quiet background sounds a reader can choose, at most three plus off.
enum AmbienceSound {
  /// No background sound.
  off,

  /// Soft filtered noise, like rain on a window.
  rain,

  /// Slowly rising and falling filtered noise, like the sea.
  waves,

  /// A slow, gentle hum of a few held notes.
  soft;

  /// Whether this choice makes any sound.
  bool get isSound => this != AmbienceSound.off;
}

/// Speaker boundary for one background sound, made on the device itself.
///
/// Nothing is downloaded or stored: a browser builds the sound from noise and
/// tones, so there are no audio files to license.
abstract interface class AmbiencePlayer {
  /// Whether this platform can make background sound at all.
  bool get isSupported;

  /// Called when the platform stopped the sound by itself, for example when
  /// the tab was hidden. The sound does not restart until the next tap.
  set onInterrupted(VoidCallback? callback);

  /// Unlocks audio output. Call synchronously from a tap, before any `await`.
  void prime();

  /// Starts [sound] very quietly, replacing any sound that is playing.
  void play(AmbienceSound sound);

  /// Lowers the sound while a voice speaks, and restores it afterwards.
  void setDucked({required bool ducked});

  /// Stops the sound at once; harmless when nothing plays.
  void stop();

  /// Releases the audio output for good.
  void dispose();
}
