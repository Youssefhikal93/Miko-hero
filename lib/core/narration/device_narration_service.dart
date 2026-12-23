import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/core/narration/narration_voice.dart';
import 'package:miko_hero/core/narration/online_voices.dart';

/// Uses the free speech engine already installed on the current device.
///
/// The voice is always chosen here and handed to the engine by name. Left to
/// itself a browser keeps the previous voice when it cannot match a locale,
/// which would read one language with another language's voice.
class DeviceNarrationService implements NarrationService {
  /// Creates a service around the platform plugin used by the application.
  ///
  /// [inBrowser], [onlineVoices] and [cancelSpeech] are injected so a test can
  /// stand in for a browser without running in one.
  DeviceNarrationService(
    this._speechEngine, {
    this._inBrowser = kIsWeb,
    this._onlineVoices = listOnlineVoices,
    this._cancelSpeech = cancelBrowserSpeech,
  }) {
    _speechEngine.setErrorHandler(_reportFailure);
  }

  /// Pause between two looks at a voice list that is still loading.
  static const _voiceInterval = Duration(milliseconds: 100);

  /// Looks taken after the first one, which bounds the wait to two seconds.
  static const _voiceRetries = 20;

  final FlutterTts _speechEngine;
  final bool _inBrowser;
  final Set<VoiceKey> Function() _onlineVoices;
  final void Function() _cancelSpeech;

  /// Voices found so far; null means the engine chooses by language alone.
  ///
  /// Only languages that can be spoken are kept, so a voice installed or loaded
  /// later is found the next time a book opens.
  final _voices = <AppLanguage, NarrationVoice?>{};

  /// Completes when the current utterance is silenced or fails.
  Completer<void>? _utterance;

  @override
  /// Looks for a voice of [language], waiting out a list that loads late.
  ///
  /// Browsers answer with an empty list, or only their built-in voices, until
  /// loading finishes, so a missing language is asked for again before the
  /// device is said to have none.
  Future<bool> supports(AppLanguage language) async {
    _voices.remove(language);
    for (var retries = _voiceRetries; ; retries--) {
      final listed = await _speechEngine.getVoices;
      final voices = NarrationVoice.readAll(listed, online: _onlineVoices());
      final voice = NarrationVoice.bestFor(language, voices);
      if (voice != null) {
        _voices[language] = voice;
        return true;
      }
      // Some Android engines cannot list voices and only answer by language.
      if (listed == null || (retries == 0 && voices.isEmpty)) {
        final available = await _speechEngine.isLanguageAvailable(
          language.code,
        );
        if (available != true) return false;
        _voices[language] = null;
        return true;
      }
      if (retries == 0) return false;
      await Future<void>.delayed(_voiceInterval);
    }
  }

  @override
  /// Selects the voice before every utterance so pages never use a stale one.
  Future<void> speak(NarrationRequest request) async {
    await stop();
    final utterance = _utterance = Completer<void>();
    // A failure reported before anyone waits for it must not go unhandled.
    utterance.future.ignore();
    await _selectVoice(request.language);
    await _speechEngine.setSpeechRate(_rateFor(request.speed));
    await _speechEngine.awaitSpeakCompletion(true);
    // Silenced or failed while the engine was still being set up.
    if (utterance.isCompleted) return utterance.future;
    // A browser never completes an utterance that failed; it only reports it.
    await Future.any<void>(<Future<void>>[
      _speechEngine.speak(request.text),
      utterance.future,
    ]);
  }

  @override
  /// Cancels the platform's speech, including a sentence about to begin.
  Future<void> stop() async {
    final utterance = _utterance;
    _utterance = null;
    if (utterance != null && !utterance.isCompleted) utterance.complete();
    _cancelSpeech();
    await _speechEngine.stop();
  }

  /// Turns a reading speed into the rate this platform's engine expects.
  ///
  /// The plugin's scale puts natural speech at 0.5 on Android and iOS, but it
  /// hands a browser the number unchanged, where natural speech is 1.
  double _rateFor(NarrationSpeed speed) {
    final rate = switch (speed) {
      NarrationSpeed.slow => 0.35,
      NarrationSpeed.normal => 0.5,
      NarrationSpeed.fast => 0.65,
    };
    return _inBrowser ? rate * 2 : rate;
  }

  /// Hands the engine a voice of [language], or fails without speaking.
  ///
  /// The language goes first: iOS forgets the voice when it changes, and a
  /// browser only learns the utterance's language from it.
  Future<void> _selectVoice(AppLanguage language) async {
    if (!_voices.containsKey(language) && !await supports(language)) {
      throw NarrationVoiceException(language);
    }
    final voice = _voices[language];
    if (voice != null) {
      await _speechEngine.setLanguage(voice.locale);
      final selected = await _speechEngine.setVoice(voice.description);
      if (selected != 0) return;
    } else {
      for (final locale in <String>[language.speechLocale, language.code]) {
        if (await _speechEngine.setLanguage(locale) != 0) return;
      }
    }
    _voices.remove(language);
    throw NarrationVoiceException(language);
  }

  /// Fails the current utterance, unless the report is only of a cancellation.
  void _reportFailure(dynamic message) {
    if (message == 'interrupted' || message == 'canceled') return;
    final utterance = _utterance;
    if (utterance == null || utterance.isCompleted) return;
    utterance.completeError(NarrationSpeechException('$message'));
  }
}

/// The device has no voice left for a language it was asked to speak.
class NarrationVoiceException implements Exception {
  /// Creates a failure for one story language.
  const NarrationVoiceException(this.language);

  /// Language nothing on the device can speak.
  final AppLanguage language;

  @override
  String toString() => 'No device voice speaks ${language.code}.';
}

/// The device's speech engine gave up in the middle of an utterance.
class NarrationSpeechException implements Exception {
  /// Creates a failure from the engine's own report.
  const NarrationSpeechException(this.reason);

  /// What the engine reported.
  final String reason;

  @override
  String toString() => 'Speech failed: $reason';
}
