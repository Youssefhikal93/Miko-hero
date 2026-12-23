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
