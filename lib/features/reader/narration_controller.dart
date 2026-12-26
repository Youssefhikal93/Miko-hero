import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/narration/ambience/ambience.dart';
import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/core/narration/online_voices.dart';
import 'package:miko_hero/core/narration/sentence_splitter.dart';

/// Countdown factory injected so tests expire a sleep timer deterministically.
typedef NarrationTimerFactory =
    Timer Function(Duration delay, void Function() onExpire);

/// Whether the reader is silent, speaking, or holding a remembered position.
enum NarrationPlayback {
  /// Nothing is queued and no sentence is highlighted.
  idle,

  /// A sentence is being spoken by the device voice.
  playing,

  /// Playback stopped but the paused sentence is still remembered.
  paused,

  /// Taking turns: the voice has finished its page and the reader's turn is
  /// shown, waiting for the reader to go on. It never times out on its own.
  yourTurn,
}

/// One queued sentence together with the story page that contains it.
class NarrationCue {
  /// Creates a cue that locates a sentence inside the open book.
  const NarrationCue({
    required this.pageIndex,
    required this.sentenceIndex,
    required this.text,
    this.clip,
  });

  /// Zero-based page the sentence belongs to.
  final int pageIndex;

  /// Zero-based position of the sentence inside its page.
  final int sentenceIndex;

  /// Sentence prose handed to the device voice unchanged.
  ///
  /// For a recorded page this is the whole page, spoken by the device voice
  /// only if the recording itself cannot be played.
  final String text;

  /// The parent's recording of this page, or null for a device-voice sentence.
  ///
  /// A recorded page is one cue that plays the whole recording.
  final NarrationClip? clip;
}

/// Speaks a story one sentence at a time and owns the reader's queue position.
///
/// Splitting the page into sentences and driving the queue here — above the
/// [NarrationService] platform boundary — keeps sentence progress, pause,
/// resume, and the sleep timer identical on every platform, because only
/// speak-completion is required from the device engine. It also makes the whole
/// behavior unit-testable without a real voice.
class NarrationController extends ChangeNotifier {
  /// Creates a controller around one device speech boundary.
  ///
  /// [scheduleSleepTimer] and [clock] are injected together so a test can both
  /// fire the countdown and read the remaining time it reports. [unlockSpeech]
  /// is injected so a test can see when the browser voice is unlocked.
  NarrationController(
    this._service, {
    NarrationTimerFactory? scheduleSleepTimer,
    DateTime Function()? clock,
    this._player,
    NarrationClipStore? clips,
    this._ambience,
    this._unlockSpeech = unlockBrowserSpeech,
  }) : _clipStore = clips,
       _scheduleSleepTimer = scheduleSleepTimer ?? Timer.new,
       _clock = clock ?? DateTime.now {
    _ambience?.onInterrupted = _ambienceInterrupted;
  }

  final NarrationService _service;
  final ClipPlayer? _player;
  final NarrationClipStore? _clipStore;
  final AmbiencePlayer? _ambience;
  final void Function() _unlockSpeech;
  Map<int, NarrationClip> _pageClips = const <int, NarrationClip>{};
  String? _clipSignature;
  final NarrationTimerFactory _scheduleSleepTimer;
  final DateTime Function() _clock;

  List<NarrationCue> _cues = const <NarrationCue>[];
  NarrationPlayback _playback = NarrationPlayback.idle;
  NarrationSpeed _speed = NarrationSpeed.normal;
  NarrationScope _scope = NarrationScope.currentPage;
  NarrationSleepTimer _sleepTimer = NarrationSleepTimer.off;
  AppLanguage _language = AppLanguage.english;
  AppLanguage? _voiceLanguage;
  bool? _voiceAvailable;
  Timer? _sleepCountdown;
  DateTime? _sleepDeadline;
  int _position = 0;
  int _announcedPage = 0;
  int _generation = 0;
  bool _disposed = false;
  bool _takeTurns = false;
  bool _autoTurn = false;
  AmbienceSound _ambienceSound = AmbienceSound.off;
  bool _ambienceRunning = false;
  List<String> _pageTexts = const <String>[];
  int? _turnPage;
  bool _voiceless = false;

  /// Called with the page the queue moved to so the reader can turn the page.
  ValueChanged<int>? onPageChanged;

  /// Called when the device has no usable voice, so the reader can explain it.
  VoidCallback? onUnavailable;

  /// Current playback lifecycle observed by the reader controls.
  NarrationPlayback get playback => _playback;

  /// Whether the device can read the open story aloud, or null while unknown.
  ///
  /// It stays unknown when the engine could not be asked at all, so the reader
  /// only withdraws narration on a definite no.
  bool? get voiceAvailable => _voiceAvailable;

  /// Whether at least one page of the open story has a current recording.
  bool get hasClips => _pageClips.isNotEmpty;

  /// Loads the open story's recordings, keeping only those that still match.
  ///
  /// A recording made for different words than the page now has is left out,
  /// so an edited page is read by the device voice instead of the old voice.
  /// Repeating the call for unchanged text costs nothing. A store that cannot
  /// be read simply means no recordings.
  Future<void> loadClips(String storyId, List<String> pageTexts) async {
    final store = _clipStore;
    if (store == null) return;
    final signature =
        '$storyId|${pageTexts.map(narrationTextFingerprint).join(',')}';
    if (signature == _clipSignature) return;
    _clipSignature = signature;
    final loaded = <int, NarrationClip>{};
    for (var page = 0; page < pageTexts.length; page++) {
      try {
        final clip = await store.read(storyId, page);
        if (clip != null && clip.matches(pageTexts[page])) loaded[page] = clip;
      } on Exception {
        // An unreadable recording is the same as none: the voice reads it.
      }
    }
    if (_disposed || signature != _clipSignature) return;
    _pageClips = loaded;
    _notify();
  }

  /// Forgets what was loaded so the next [loadClips] reads the store again.
  void invalidateClips() {
    _clipSignature = null;
  }

  /// Unlocks audio output; call synchronously from the tap that starts playback.
  ///
  /// After a recorded page the device voice first speaks long after the tap, so
  /// a book with recordings has its speech unlocked here as well.
  void primeAudio() {
    _player?.prime();
    if (hasClips) _unlockSpeech();
  }

  /// Whether narration is speaking, paused, or waiting for the reader's turn.
  bool get isActive => _playback != NarrationPlayback.idle;

  /// Whether the voice and the reader alternate pages.
  bool get takeTurns => _takeTurns;

  /// Whether the book turns by itself once a spoken page has ended.
  bool get autoTurn => _autoTurn;

  /// The chosen background sound, which is off until someone picks one.
  AmbienceSound get ambience => _ambienceSound;

  /// Whether this device can make background sound at all.
  bool get ambienceSupported => _ambience?.isSupported ?? false;

  /// Whether a background sound is playing right now.
  bool get ambienceRunning => _ambienceRunning;

  /// Whether every remaining page waits for the reader, for want of a voice.
  bool get _silentTurns => _voiceless && _position >= _cues.length;

  /// Page the reader is asked to read, or null when it is not their turn.
  int? get turnPage =>
      _playback == NarrationPlayback.yourTurn ? _turnPage : null;

  /// Sentence currently spoken or paused on, or null while nothing is queued.
  NarrationCue? get currentCue {
    if (_playback == NarrationPlayback.idle ||
        _playback == NarrationPlayback.yourTurn ||
        _position >= _cues.length) {
      return null;
    }
    return _cues[_position];
  }

  /// Reader-selected device speech pace.
  NarrationSpeed get speed => _speed;

  /// Amount of the book one play action speaks.
  NarrationScope get scope => _scope;

  /// Selected bedtime limit, which is off until a parent chooses one.
  NarrationSleepTimer get sleepTimer => _sleepTimer;

  /// Time left before the sleep timer stops narration, or null when inactive.
  Duration? get remainingSleep {
    final deadline = _sleepDeadline;
    if (deadline == null) return null;
    final remaining = deadline.difference(_clock());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Sentence to highlight on [pageIndex], or null when that page is silent.
  int? highlightedSentence(int pageIndex) {
    final cue = currentCue;
    if (cue == null || cue.clip != null) return null;
    return cue.pageIndex == pageIndex ? cue.sentenceIndex : null;
  }

  /// Asks the device once whether it has a voice for the story's [language].
  ///
  /// Safe to repeat on every build: the same language is not asked for twice.
  Future<void> checkVoice(AppLanguage language) async {
    if (_voiceLanguage == language) return;
    _voiceAvailable = null;
    await _hasVoice(language);
  }

  /// Speaks the selected scope from [pageIndex], one sentence at a time.
  ///
  /// Any earlier queue is dropped first. A device without a voice for
  /// [language] still plays the recorded pages up to the first one without a
  /// recording. A page with nothing to play leaves narration idle, and a
  /// missing voice additionally reports through [onUnavailable].
  Future<void> start({
    required List<String> pageTexts,
    required int pageIndex,
    required AppLanguage language,
  }) async {
    await stop();
    final cues = _buildQueue(pageTexts, pageIndex);
    if (cues.isEmpty) return;
    final token = _generation;
    final needsVoice = cues.any((cue) => cue.clip == null);
    final hasVoice = !needsVoice || await _hasVoice(language);
    if (token != _generation) return;
    final playable = hasVoice
        ? cues
        : cues.takeWhile((cue) => cue.clip != null).toList(growable: false);
    // Taking turns with nothing to play is a reading aid without sound: every
    // page waits for the reader instead of the device failing.
    if (playable.isEmpty && !_takeTurns) {
      onUnavailable?.call();
      return;
    }
    _language = language;
    _pageTexts = pageTexts;
    _cues = playable;
    _voiceless = !hasVoice;
    _position = 0;
    _announcedPage = pageIndex;
    _playback = NarrationPlayback.playing;
    _startSleepCountdown();
    _resumeAmbience();
    if (playable.isEmpty) {
      _enterTurn(pageIndex, turn: false);
      return;
    }
    _notify();
    await _speakQueue();
  }

  /// Hands the page to the reader and waits, however long that takes.
  ///
  /// The wait never speaks, never skips ahead and never times out. Only the
  /// reader going on, leaving the page, stopping, or a bedtime limit ends it.
  void _enterTurn(int page, {bool turn = true}) {
    _generation++;
    _turnPage = page;
    _playback = NarrationPlayback.yourTurn;
    _duck(ducked: false);
    if (turn && page != _announcedPage) {
      _announcedPage = page;
      onPageChanged?.call(page);
    }
    _notify();
  }

  /// Ends the reader's turn and lets the voice read its next page.
  ///
  /// With no voice, or no page left for it, the next page is offered to the
  /// reader again, or reading simply ends on the last page.
  Future<void> continueTurn() async {
    final page = _turnPage;
    if (_playback != NarrationPlayback.yourTurn || page == null) return;
    _generation++;
    _turnPage = null;
    if (_silentTurns) {
      if (page + 1 >= _pageTexts.length) {
        await stop();
        return;
      }
      _playback = NarrationPlayback.playing;
      _enterTurn(page + 1);
      return;
    }
    if (_position >= _cues.length) {
      await stop();
      return;
    }
    _playback = NarrationPlayback.playing;
    _notify();
    await _speakQueue();
  }

  /// Stops the current utterance while remembering the sentence it reached.
  ///
  /// Deliberately independent of platform pause support: resuming re-speaks the
  /// paused sentence from its beginning.
  Future<void> pause() async {
    if (_playback != NarrationPlayback.playing) return;
    _generation++;
    _playback = NarrationPlayback.paused;
    _notify();
    await _silence();
  }

  /// Continues the queue by speaking the paused sentence again from its start.
  Future<void> resume() async {
    if (_playback != NarrationPlayback.paused) return;
    _generation++;
    _playback = NarrationPlayback.playing;
    _notify();
    await _speakQueue();
  }

  /// Ends narration, clears the queue and highlight, and resets the countdown.
  Future<void> stop() async {
    _generation++;
    final wasActive = isActive;
    _cues = const <NarrationCue>[];
    _position = 0;
    _turnPage = null;
    _voiceless = false;
    _playback = NarrationPlayback.idle;
    // A bedtime limit keeps counting for a background sound that still plays.
    if (!_ambienceRunning) _cancelSleepCountdown();
    if (wasActive) _notify();
    await _silence();
  }

  /// Ends narration when the reader shows a page the queue did not ask for.
  ///
  /// A page turn the queue itself requested is kept, so rest-of-story narration
  /// continues across pages instead of silencing itself.
  ///
  /// While it is the reader's turn, turning to the page the voice would read
  /// next means "go on", and any other page ends the reading.
  Future<void> handlePageChange(int pageIndex) async {
    if (_playback == NarrationPlayback.yourTurn) {
      final turn = _turnPage;
      if (turn == pageIndex) return;
      if (_silentTurns) {
        if (turn != null && pageIndex == turn + 1) {
          _turnPage = pageIndex;
          _announcedPage = pageIndex;
          _notify();
          return;
        }
      } else if (_position < _cues.length &&
          _cues[_position].pageIndex == pageIndex) {
        unawaited(continueTurn());
        return;
      }
      await stop();
      return;
    }
    if (currentCue?.pageIndex == pageIndex) return;
    await stop();
  }

  /// Applies whether the voice and the reader alternate pages.
  void setTakeTurns({required bool value}) {
    if (_takeTurns == value) return;
    _takeTurns = value;
    _notify();
  }

  /// Applies whether the book turns by itself after a spoken page.
  void setAutoTurn({required bool value}) {
    if (_autoTurn == value) return;
    _autoTurn = value;
    _notify();
  }

  /// Chooses the background sound; call it from the tap that chose it.
  ///
  /// Off stops it. Any other choice starts it at once, very quietly, on a
  /// device that supports it, and it then follows the bedtime limit.
  void setAmbience(AmbienceSound sound) {
    _ambienceSound = sound;
    final player = _ambience;
    if (player == null || !player.isSupported || !sound.isSound) {
      _haltAmbience();
      _notify();
      return;
    }
    player.play(sound);
    _ambienceRunning = true;
    if (_sleepTimer.isActive && _sleepCountdown == null) {
      _startSleepCountdown();
    }
    _notify();
  }

  /// Stops the background sound for a moment that must be quiet.
  ///
  /// The choice is remembered, so the next reading starts it again.
  void suspendAmbience() {
    _haltAmbience();
    _ambienceInterrupted();
  }

  /// Applies a new device pace, which the next spoken sentence already uses.
  void setSpeed(NarrationSpeed selectedSpeed) {
    if (_speed == selectedSpeed) return;
    _speed = selectedSpeed;
    _notify();
  }

  /// Applies a new spoken scope, which the next play action queues.
  void setScope(NarrationScope selectedScope) {
    if (_scope == selectedScope) return;
    _scope = selectedScope;
    _notify();
  }

  /// Applies a bedtime limit and restarts the countdown when already speaking.
  void setSleepTimer(NarrationSleepTimer selectedTimer) {
    if (_sleepTimer == selectedTimer) return;
    _sleepTimer = selectedTimer;
    if (isActive || _ambienceRunning) {
      _startSleepCountdown();
    } else {
      _cancelSleepCountdown();
    }
    _notify();
  }

  @override
  /// Silences the device and drops the countdown before listeners disappear.
  void dispose() {
    _disposed = true;
    _generation++;
    _cancelSleepCountdown();
    unawaited(_silence());
    _player?.dispose();
    _ambience?.dispose();
    super.dispose();
  }

  /// Speaks queued sentences until the queue ends or the position is replaced.
  Future<void> _speakQueue() async {
    final token = _generation;
    while (_position < _cues.length) {
      final cue = _cues[_position];
      _announce(cue);
      _duck(ducked: true);
      try {
        await _speakCue(cue, token);
      } on Exception {
        if (token != _generation) return;
        await stop();
        onUnavailable?.call();
        return;
      }
      if (token != _generation) return;
      _position++;
      final nextPage = _position < _cues.length
          ? _cues[_position].pageIndex
          : null;
      if (nextPage == cue.pageIndex) continue;
      if (_takeTurns) {
        // The voice has read its page: the next one is the reader's.
        if (cue.pageIndex + 1 < _pageTexts.length) {
          _enterTurn(cue.pageIndex + 1);
          return;
        }
      } else if (_autoTurn && nextPage == null) {
        // One spoken page was asked for: the book turns, then stays quiet.
        final turn = cue.pageIndex + 1;
        await stop();
        if (turn < _pageTexts.length) onPageChanged?.call(turn);
        return;
      }
    }
    await stop();
  }

  /// Plays a page's recording, or speaks a sentence with the device voice.
  ///
  /// A recording that cannot be played falls back to the device voice reading
  /// the same page, so a broken clip never leaves the child in silence.
  Future<void> _speakCue(NarrationCue cue, int token) async {
    final clip = cue.clip;
    final player = _player;
    if (clip != null && player != null) {
      try {
        await player.play(clip);
        return;
      } on Exception {
        if (token != _generation) return;
        if (!await _hasVoice(_language)) rethrow;
      }
    }
    if (token != _generation) return;
    await _service.speak(
      NarrationRequest(text: cue.text, language: _language, speed: _speed),
    );
  }

  /// Silences both the device voice and any playing recording.
  Future<void> _silence() async {
    _duck(ducked: false);
    await _player?.stop();
    await _service.stop();
  }

  /// Publishes the active sentence and asks the reader to follow a page turn.
  void _announce(NarrationCue cue) {
    if (cue.pageIndex != _announcedPage) {
      _announcedPage = cue.pageIndex;
      onPageChanged?.call(cue.pageIndex);
    }
    _notify();
  }

  /// Builds the sentence queue for the selected scope in reading order.
  List<NarrationCue> _buildQueue(List<String> pageTexts, int pageIndex) {
    if (pageIndex < 0 || pageIndex >= pageTexts.length) {
      return const <NarrationCue>[];
    }
    // Taking turns always carries on through the book, a page for the voice
    // and then a page for the reader, until the reader stops it.
    final lastPage = _scope == NarrationScope.currentPage && !_takeTurns
        ? pageIndex
        : pageTexts.length - 1;
    final cues = <NarrationCue>[];
    for (var page = pageIndex; page <= lastPage; page += _takeTurns ? 2 : 1) {
      final clip = _pageClips[page];
      if (clip != null && clip.matches(pageTexts[page])) {
        cues.add(
          NarrationCue(
            pageIndex: page,
            sentenceIndex: 0,
            text: pageTexts[page],
            clip: clip,
          ),
        );
        continue;
      }
      final sentences = splitIntoSentences(pageTexts[page]);
      for (var index = 0; index < sentences.length; index++) {
        cues.add(
          NarrationCue(
            pageIndex: page,
            sentenceIndex: index,
            text: sentences[index],
          ),
        );
      }
    }
    return List<NarrationCue>.unmodifiable(cues);
  }

  /// Looks for a voice and publishes the answer as [voiceAvailable].
  ///
  /// A failing check cannot start narration, but it proves nothing about the
  /// device, so it leaves the published answer unknown.
  Future<bool> _hasVoice(AppLanguage language) async {
    _voiceLanguage = language;
    bool? available;
    try {
      available = await _service.supports(language);
    } on Exception {
      available = null;
    }
    if (_voiceLanguage == language && _voiceAvailable != available) {
      _voiceAvailable = available;
      _notify();
    }
    return available ?? false;
  }

  /// Restarts the bedtime countdown from now, or clears it when off.
  void _startSleepCountdown() {
    _cancelSleepCountdown();
    final duration = _sleepTimer.duration;
    if (duration == null) return;
    _sleepDeadline = _clock().add(duration);
    _sleepCountdown = _scheduleSleepTimer(duration, _expireSleepCountdown);
  }

  /// Drops any pending countdown so a stopped story never stops itself later.
  void _cancelSleepCountdown() {
    _sleepCountdown?.cancel();
    _sleepCountdown = null;
    _sleepDeadline = null;
  }

  /// Ends narration and any background sound at the bedtime limit.
  void _expireSleepCountdown() {
    _haltAmbience();
    unawaited(stop());
    _cancelSleepCountdown();
  }

  /// Lowers the background sound under a voice, or restores it.
  void _duck({required bool ducked}) {
    if (_ambienceRunning) _ambience?.setDucked(ducked: ducked);
  }

  /// Stops the background sound but remembers which one was chosen.
  void _haltAmbience() {
    _ambience?.stop();
    _ambienceRunning = false;
  }

  /// Starts the chosen sound again when a reading begins from a tap.
  void _resumeAmbience() {
    final player = _ambience;
    if (_ambienceRunning ||
        !_ambienceSound.isSound ||
        player == null ||
        !player.isSupported) {
      return;
    }
    player.play(_ambienceSound);
    _ambienceRunning = true;
  }

  /// Notes that the platform stopped the sound, such as a hidden tab.
  void _ambienceInterrupted() {
    _ambienceRunning = false;
    if (!isActive) _cancelSleepCountdown();
    _notify();
  }

  /// Notifies listeners only while the reader session is still mounted.
  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }
}
