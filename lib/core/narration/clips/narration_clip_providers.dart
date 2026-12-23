import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/core/narration/clips/clip_audio_platform.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_store_platform.dart';

/// Where this device keeps its parents' recordings.
final narrationClipStoreProvider = Provider<NarrationClipStore>((ref) {
  return createNarrationClipStore();
});

/// Creates a fresh microphone recorder for one recording page.
///
/// A factory rather than a shared object, so every page owns, and must release,
/// its own microphone.
final clipRecorderFactoryProvider = Provider<ClipRecorder Function()>((ref) {
  return createClipRecorder;
});

/// Creates a fresh clip player for one reader or recording page.
final clipPlayerFactoryProvider = Provider<ClipPlayer Function()>((ref) {
  return createClipPlayer;
});
