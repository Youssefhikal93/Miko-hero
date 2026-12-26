import 'dart:typed_data';

import 'package:miko_hero/core/narration/clips/narration_clip.dart';

/// Why a recording could not be started.
enum ClipRecordingFailure {
  /// The parent or the browser refused microphone access.
  denied,

  /// This device has no microphone to record from.
  noMicrophone,

  /// This browser or platform cannot record audio at all.
  unsupported,

  /// The recorder failed for any other reason.
  failed,
}

/// Reports a recording that did not start, without any device detail.
class ClipRecordingException implements Exception {
  /// Creates the failure with its reason.
  const ClipRecordingException(this.failure);

  /// What went wrong, for a calm explanation to the parent.
  final ClipRecordingFailure failure;

  @override
  String toString() => 'Recording failed: ${failure.name}.';
}

/// Reports a clip that could not be played, without any device detail.
class ClipPlaybackException implements Exception {
  /// Creates the playback failure.
  const ClipPlaybackException();

  @override
  String toString() => 'The recording could not be played.';
}

/// Raised inside [ClipRecorder.start] when the recorder was cancelled before
/// the microphone answered, so the caller knows to stay silent.
class ClipRecordingCancelled implements Exception {
  /// Creates the cancellation marker.
  const ClipRecordingCancelled();
}

/// Encoded audio just recorded, before the parent decides to keep it.
class RecordedAudio {
  /// Creates a take from its bytes and audio type.
  const RecordedAudio({required this.bytes, required this.mimeType});

  /// Encoded audio in whatever format this browser records.
  final Uint8List bytes;

  /// Audio type of [bytes].
  final String mimeType;
}

/// Microphone boundary: records one take at a time and always lets go of it.
abstract interface class ClipRecorder {
  /// Whether this platform can record audio at all.
  bool get isSupported;

  /// Asks for the microphone, only now, and begins recording.
  Future<void> start();

  /// Ends the take, releases the microphone and returns what was recorded.
  Future<RecordedAudio> stop();

  /// Releases the microphone at once and discards any take in progress.
  ///
  /// Safe to call at any time, including while [start] is still waiting for
  /// the parent to answer the permission prompt.
  void cancel();
}

/// Speaker boundary for one clip at a time.
abstract interface class ClipPlayer {
  /// Unlocks audio output. Call synchronously from a tap, before any `await`.
  ///
  /// iPhone Safari only starts sound that was requested by a tap; later clips
  /// in the same session may then play from the same unlocked output.
  void prime();

  /// Plays [clip] and completes when it ends, is stopped or fails.
  ///
  /// Throws an [Exception] when the audio cannot be decoded or played.
  Future<void> play(NarrationClip clip);

  /// Stops any playing clip and lets go of its memory.
  Future<void> stop();

  /// Releases the output for good.
  void dispose();
}
