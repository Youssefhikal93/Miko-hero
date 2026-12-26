import 'package:miko_hero/core/models/app_language.dart';

/// Safe device speech speeds offered by the story reader.
enum NarrationSpeed {
  /// Slower speech for younger readers.
  slow,

  /// Balanced default speech pace.
  normal,

  /// Faster speech for confident readers.
  fast,
}

/// Amount of story text spoken by one play action.
enum NarrationScope {
  /// Speaks only the visible story page.
  currentPage,

  /// Speaks from the visible page through the end of the book.
  remainingStory,
}

/// Bounded bedtime limits after which narration stops on its own.
enum NarrationSleepTimer {
  /// Narration keeps going until the story or the listener ends it.
  off(null),

  /// Stops narration five minutes after playback started.
  fiveMinutes(Duration(minutes: 5)),

  /// Stops narration ten minutes after playback started.
  tenMinutes(Duration(minutes: 10)),

  /// Stops narration twenty minutes after playback started.
  twentyMinutes(Duration(minutes: 20));

  /// Associates the choice with the countdown it starts, or null when off.
  const NarrationSleepTimer(this.duration);

  /// Time narration may still run, or null when no limit is selected.
  final Duration? duration;

  /// Whether this choice actually limits how long narration continues.
  bool get isActive => duration != null;
}

/// One validated speech command passed to the platform boundary.
class NarrationRequest {
  /// Creates an immutable command from reader-owned choices.
  const NarrationRequest({
    required this.text,
    required this.language,
    required this.speed,
  });

  /// Story prose handed to the device's own speech engine.
  final String text;

  /// Story language the voice must speak, in any of its regions.
  final AppLanguage language;

  /// Reader-selected platform speech pace.
  final NarrationSpeed speed;
}
