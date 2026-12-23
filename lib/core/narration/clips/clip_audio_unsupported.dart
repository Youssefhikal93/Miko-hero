import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';

/// Creates the recorder of a platform that cannot record.
ClipRecorder createClipRecorder() => _UnsupportedRecorder();

/// Creates the player of a platform that cannot play recordings.
ClipPlayer createClipPlayer() => _UnsupportedPlayer();

class _UnsupportedRecorder implements ClipRecorder {
  @override
  bool get isSupported => false;

  @override
  Future<void> start() {
    throw const ClipRecordingException(ClipRecordingFailure.unsupported);
  }

  @override
  Future<RecordedAudio> stop() {
    throw const ClipRecordingException(ClipRecordingFailure.unsupported);
  }

  @override
  void cancel() {}
}

class _UnsupportedPlayer implements ClipPlayer {
  @override
  void prime() {}

  @override
  Future<void> play(NarrationClip clip) {
    throw const ClipPlaybackException();
  }

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}
