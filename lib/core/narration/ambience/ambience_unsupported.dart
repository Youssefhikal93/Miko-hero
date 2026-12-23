import 'dart:ui' show VoidCallback;

import 'package:miko_hero/core/narration/ambience/ambience.dart';

/// Creates the player of a platform that cannot make background sound.
AmbiencePlayer createAmbiencePlayer() => _UnsupportedAmbience();

class _UnsupportedAmbience implements AmbiencePlayer {
  @override
  bool get isSupported => false;

  @override
  set onInterrupted(VoidCallback? callback) {}

  @override
  void prime() {}

  @override
  void play(AmbienceSound sound) {}

  @override
  void setDucked({required bool ducked}) {}

  @override
  void stop() {}

  @override
  void dispose() {}
}
