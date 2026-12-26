import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/narration/ambience/ambience.dart';
import 'package:miko_hero/core/narration/ambience/ambience_platform.dart';

/// Creates a fresh background-sound player for one reader session.
///
/// A factory, so every reader owns, and must release, its own audio output.
final ambiencePlayerFactoryProvider = Provider<AmbiencePlayer Function()>((
  ref,
) {
  return createAmbiencePlayer;
});
