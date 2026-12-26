import 'package:miko_hero/core/narration/narration_voice.dart';

/// Names no voices, because outside a browser each voice describes itself.
Set<VoiceKey> listOnlineVoices() => const <VoiceKey>{};

/// Does nothing, because outside a browser the plugin's own stop is enough.
void cancelBrowserSpeech() {}

/// Does nothing, because only a browser ties speech to a tap.
void unlockBrowserSpeech() {}
