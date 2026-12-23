import 'dart:js_interop';

import 'package:miko_hero/core/narration/narration_voice.dart';
import 'package:web/web.dart' as web;

/// Names the voices this browser speaks through an online service.
///
/// The speech plugin drops the browser's `localService` flag from its voice
/// list, so it is read here from the browser itself.
Set<VoiceKey> listOnlineVoices() {
  return <VoiceKey>{
    for (final voice in web.window.speechSynthesis.getVoices().toDart)
      if (!voice.localService) (name: voice.name, locale: voice.lang),
  };
}

/// Silences the browser even when a sentence was asked for but not yet begun.
///
/// The speech plugin only cancels once the browser reports a started sentence,
/// so a stop just before that would let the whole sentence be read. A silent
/// browser is left alone, so ordinary sentences follow each other untouched.
void cancelBrowserSpeech() {
  final speech = web.window.speechSynthesis;
  if (speech.speaking || speech.pending) speech.cancel();
}

bool _speechUnlocked = false;

/// Speaks one silent blank; call it synchronously from a tap.
///
/// iPhone Safari ignores speech until a tap has spoken once, and says nothing
/// about it. Once is enough for as long as the app stays open, and the call
/// itself is what counts: cancelling the blank right after does no harm.
void unlockBrowserSpeech() {
  final speech = web.window.speechSynthesis;
  if (_speechUnlocked || speech.speaking || speech.pending) return;
  _speechUnlocked = true;
  speech.speak(web.SpeechSynthesisUtterance(' ')..volume = 0);
}
