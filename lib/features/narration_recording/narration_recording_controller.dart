import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';

/// What a recording page tells the parent when something did not work.
enum NarrationRecordingProblem {
  /// Microphone access was refused.
  denied,

  /// No microphone is connected.
  noMicrophone,

  /// This browser cannot record.
  unsupported,

  /// The app left the screen, so an unfinished take was dropped.
  interrupted,

  /// Recording or playback failed for another reason.
  failed,

  /// A recording could not be saved on this device.
  saveFailed,
}

/// A recording finished but not yet kept, so the parent can review it.
class NarrationTake {
  /// Creates a take for one page.
  const NarrationTake({required this.pageIndex, required this.audio});

  /// Zero-based page the take was recorded for.
  final int pageIndex;

  /// The recorded audio.
  final RecordedAudio audio;
}

/// Records, reviews, keeps and deletes the parent's narration of one story.
///
/// One take at a time. The microphone is held only between [startRecording]
/// and the moment recording ends, and [dispose] and [releaseMicrophone] always
/// let go of it, however the parent leaves the page.
class NarrationRecordingController extends ChangeNotifier {
  /// Creates a controller over one story's recorder, speaker and store.
  NarrationRecordingController({
    required this.storyId,
    required this._recorder,
    required this._player,
    required this._store,
    this.maxDuration = narrationClipMaxDuration,
  });

  /// Story whose pages are being narrated.
  final String storyId;

  /// Longest single take; recording stops by itself at this length.
  final Duration maxDuration;

  final ClipRecorder _recorder;
  final ClipPlayer _player;
  final NarrationClipStore _store;

  Map<int, NarrationClip> _saved = const <int, NarrationClip>{};
  List<String> _pageTexts = const <String>[];
  int? _recordingPage;
  int? _playingPage;
  bool _playingTake = false;
  NarrationTake? _take;
  NarrationRecordingProblem? _problem;
  Timer? _limit;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  int _operation = 0;
  bool _disposed = false;

  /// Whether this browser can record at all.
  bool get isSupported => _recorder.isSupported;

  /// Page being recorded right now, or null.
  int? get recordingPage => _recordingPage;

  /// Page whose recording is playing, or null.
  int? get playingPage => _playingPage;

  /// Whether the unsaved take is the one playing.
  bool get playingTake => _playingTake;

  /// Unsaved take waiting for the parent's decision, or null.
  NarrationTake? get take => _take;

  /// Time recorded so far in the current take.
  Duration get elapsed => _elapsed;

  /// The last problem, cleared by the next action.
  NarrationRecordingProblem? get problem => _problem;

  /// Whether [pageIndex] has a kept recording, current or not.
  bool hasRecording(int pageIndex) => _saved.containsKey(pageIndex);

  /// Whether the kept recording of [pageIndex] no longer matches its text.
  bool isOutdated(int pageIndex) {
    final clip = _saved[pageIndex];
    return clip != null &&
        pageIndex < _pageTexts.length &&
        !clip.matches(_pageTexts[pageIndex]);
  }

  /// Number of pages with a kept recording that still matches.
  int get currentCount => <int>[
    for (final page in _saved.keys)
      if (!isOutdated(page)) page,
  ].length;

  /// Reads every page's kept recording from the device.
  Future<void> load(List<String> pageTexts) async {
    _pageTexts = pageTexts;
    final saved = <int, NarrationClip>{};
    for (var page = 0; page < pageTexts.length; page++) {
      try {
        final clip = await _store.read(storyId, page);
        if (clip != null) saved[page] = clip;
      } on Exception {
        _problem = NarrationRecordingProblem.failed;
      }
    }
    if (_disposed) return;
    _saved = saved;
    _notify();
  }

  /// Asks for the microphone and starts recording [pageIndex].
  Future<void> startRecording(int pageIndex) async {
    if (_recordingPage != null) return;
    await _stopPlayback();
    _problem = null;
    _take = null;
    final operation = ++_operation;
    _recordingPage = pageIndex;
    _elapsed = Duration.zero;
    _notify();
    try {
      await _recorder.start();
    } on ClipRecordingCancelled {
      return;
    } on ClipRecordingException catch (error) {
      if (operation != _operation) return;
      _recordingPage = null;
      _problem = switch (error.failure) {
        ClipRecordingFailure.denied => NarrationRecordingProblem.denied,
        ClipRecordingFailure.noMicrophone =>
          NarrationRecordingProblem.noMicrophone,
        ClipRecordingFailure.unsupported =>
          NarrationRecordingProblem.unsupported,
        ClipRecordingFailure.failed => NarrationRecordingProblem.failed,
      };
      _notify();
      return;
    }
    if (operation != _operation || _disposed) {
      _recorder.cancel();
      return;
    }
    _limit = Timer(maxDuration, () => unawaited(stopRecording()));
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      _notify();
    });
  }

  /// Ends the take and holds it for review; the microphone is released.
  Future<void> stopRecording() async {
    final page = _recordingPage;
    if (page == null) return;
    final operation = ++_operation;
    _cancelTimers();
    _recordingPage = null;
    try {
      final audio = await _recorder.stop();
      if (operation != _operation || _disposed) return;
      _take = NarrationTake(pageIndex: page, audio: audio);
    } on ClipRecordingCancelled {
      // Let go while the browser was still finishing the take.
      if (_recordingPage != null) return;
      _problem = NarrationRecordingProblem.interrupted;
    } on ClipRecordingException {
      _problem = NarrationRecordingProblem.failed;
    }
    _notify();
  }

  /// Lets go of the microphone and discards a take still being recorded.
  ///
  /// Used when the app leaves the screen, and says so if a take was lost.
  void releaseMicrophone() {
    _operation++;
    _cancelTimers();
    _recorder.cancel();
    if (_recordingPage != null) {
      _recordingPage = null;
      _problem = NarrationRecordingProblem.interrupted;
      _notify();
    }
  }

  /// Saves the reviewed take as the page's recording, replacing any older one.
  Future<void> keepTake() async {
    final take = _take;
    if (take == null) return;
    await _stopPlayback();
    final text = take.pageIndex < _pageTexts.length
        ? _pageTexts[take.pageIndex]
        : '';
    final clip = NarrationClip(
      bytes: take.audio.bytes,
      mimeType: take.audio.mimeType,
      textFingerprint: narrationTextFingerprint(text),
    );
    try {
      await _store.write(storyId, take.pageIndex, clip);
    } on Exception {
      _problem = NarrationRecordingProblem.saveFailed;
      _notify();
      return;
    }
    if (_disposed) return;
    _saved = <int, NarrationClip>{..._saved, take.pageIndex: clip};
    _take = null;
    _notify();
  }

  /// Throws the unsaved take away so the page can be recorded again.
  Future<void> discardTake() async {
    await _stopPlayback();
    _take = null;
    _notify();
  }

  /// Deletes a page's kept recording from this device.
  Future<void> delete(int pageIndex) async {
    await _stopPlayback();
    try {
      await _store.remove(storyId, pageIndex);
    } on Exception {
      _problem = NarrationRecordingProblem.saveFailed;
      _notify();
      return;
    }
    if (_disposed) return;
    _saved = <int, NarrationClip>{..._saved}..remove(pageIndex);
    _notify();
  }

  /// Plays the unsaved take, or stops it when already playing.
  Future<void> toggleTake() async {
    final take = _take;
    if (take == null) return;
    if (_playingTake) return _stopPlayback();
    await _play(
      take.pageIndex,
      NarrationClip(
        bytes: take.audio.bytes,
        mimeType: take.audio.mimeType,
        textFingerprint: '',
      ),
      isTake: true,
    );
  }

  /// Plays a page's kept recording, or stops it when already playing.
  Future<void> toggleSaved(int pageIndex) async {
    final clip = _saved[pageIndex];
    if (clip == null) return;
    if (_playingPage == pageIndex && !_playingTake) return _stopPlayback();
    await _play(pageIndex, clip, isTake: false);
  }

  /// Plays one clip; call from a tap so iPhone Safari allows the sound.
  Future<void> _play(
    int page,
    NarrationClip clip, {
    required bool isTake,
  }) async {
    _player.prime();
    await _stopPlayback();
    _problem = null;
    final operation = ++_operation;
    _playingPage = page;
    _playingTake = isTake;
    _notify();
    try {
      await _player.play(clip);
    } on Exception {
      if (operation == _operation) _problem = NarrationRecordingProblem.failed;
    }
    if (operation != _operation || _disposed) return;
    _playingPage = null;
    _playingTake = false;
    _notify();
  }

  Future<void> _stopPlayback() async {
    if (_playingPage == null) return;
    _operation++;
    _playingPage = null;
    _playingTake = false;
    await _player.stop();
    _notify();
  }

  void _cancelTimers() {
    _limit?.cancel();
    _ticker?.cancel();
    _limit = null;
    _ticker = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  /// Releases the microphone and the speaker before the page goes away.
  void dispose() {
    _disposed = true;
    _operation++;
    _cancelTimers();
    _recorder.cancel();
    _player.dispose();
    super.dispose();
  }
}
