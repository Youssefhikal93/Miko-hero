import 'dart:async';
import 'dart:typed_data';

import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';

/// Recording store that keeps clips in memory for one test.
class InMemoryNarrationClipStore implements NarrationClipStore {
  final Map<String, NarrationClip> _clips = <String, NarrationClip>{};

  /// When true every write fails, as a full disk would.
  bool failWrites = false;

  /// Keys currently held, as `story_page`, for assertions.
  Iterable<String> get keys => _clips.keys;

  @override
  Future<NarrationClip?> read(String storyId, int pageIndex) async {
    requireNarrationKey(storyId, pageIndex);
    return _clips['${storyId}_$pageIndex'];
  }

  @override
  Future<void> write(String storyId, int pageIndex, NarrationClip clip) async {
    requireNarrationKey(storyId, pageIndex);
    if (failWrites) throw const NarrationClipStoreException();
    _clips['${storyId}_$pageIndex'] = clip;
  }

  @override
  Future<void> remove(String storyId, int pageIndex) async {
    _clips.remove('${storyId}_$pageIndex');
  }

  @override
  Future<void> removeForStory(String storyId) async {
    _clips.removeWhere((key, _) => key.startsWith('${storyId}_'));
  }

  @override
  Future<void> clear() async => _clips.clear();
}

/// Builds a clip whose fingerprint belongs to [pageText].
NarrationClip clipFor(String pageText) {
  return NarrationClip(
    bytes: Uint8List.fromList(<int>[1, 2, 3]),
    mimeType: 'audio/mp4',
    textFingerprint: narrationTextFingerprint(pageText),
  );
}

/// Scripted microphone: counts how often it was asked for and released.
class FakeClipRecorder implements ClipRecorder {
  /// Failure to throw from [start], or null to succeed.
  ClipRecordingFailure? failure;

  /// Holds [start] open, like a permission prompt nobody has answered.
  Completer<void>? prompt;

  /// Whether the microphone is currently open.
  bool open = false;

  /// Times the microphone was opened.
  int opened = 0;

  /// Times [cancel] ran.
  int cancelled = 0;

  @override
  bool get isSupported => true;

  @override
  Future<void> start() async {
    final failure = this.failure;
    if (failure != null) throw ClipRecordingException(failure);
    final waiting = prompt;
    if (waiting != null) {
      await waiting.future;
      if (cancelled > 0) throw const ClipRecordingCancelled();
    }
    open = true;
    opened++;
  }

  @override
  Future<RecordedAudio> stop() async {
    open = false;
    return RecordedAudio(
      bytes: Uint8List.fromList(<int>[9, 9]),
      mimeType: 'audio/mp4',
    );
  }

  @override
  void cancel() {
    cancelled++;
    open = false;
  }
}

/// Player that records what it was given and can be held open.
class FakeClipPlayer implements ClipPlayer {
  /// Clips handed to [play], in order.
  final played = <NarrationClip>[];

  /// Times [prime] ran.
  int primed = 0;

  /// Times [stop] ran.
  int stopped = 0;

  /// Whether [play] throws, as an undecodable clip would.
  bool failing = false;

  /// Whether [dispose] ran.
  bool disposed = false;

  Completer<void>? _playing;

  @override
  void prime() => primed++;

  @override
  Future<void> play(NarrationClip clip) {
    if (failing) throw const ClipPlaybackException();
    played.add(clip);
    final playing = Completer<void>();
    _playing = playing;
    return playing.future;
  }

  /// Ends the clip the way the browser reports it.
  void finish() {
    _playing?.complete();
    _playing = null;
  }

  @override
  Future<void> stop() async {
    stopped++;
    finish();
  }

  @override
  void dispose() => disposed = true;
}
