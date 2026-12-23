import 'package:miko_hero/core/models/reading_badge.dart';

/// Optional picture behind a child's Kingdom banner.
///
/// Scenery is won, never bought: each piece belongs to one reading badge and
/// opens when that badge is earned. [none] is always available, and every
/// other choice a child can make (world, colour, symbol) stays free.
enum KingdomScenery {
  /// No scenery; the banner stays as plain as it always was.
  none(null),

  /// The dinosaur's green valley, won with the first finished story.
  hills(ReadingBadge.firstStory),

  /// The castle above the clouds, won with five finished stories.
  clouds(ReadingBadge.fiveStories),

  /// The mosque with its glowing lantern, won with ten finished stories.
  lanterns(ReadingBadge.tenStories),

  /// The rocket among the stars, won with twenty-five finished stories.
  aurora(ReadingBadge.twentyFiveStories);

  /// Ties one piece of scenery to the badge that opens it.
  const KingdomScenery(this.badge);

  /// Badge that unlocks this scenery, or null when it is always available.
  final ReadingBadge? badge;

  /// Whether [finishedStories] has already won this scenery.
  bool isUnlockedWith(int finishedStories) {
    return badge?.isEarnedWith(finishedStories) ?? true;
  }

  /// Scenery won with [finishedStories], in the order it is won.
  static List<KingdomScenery> unlockedWith(int finishedStories) {
    return values
        .where((scenery) => scenery.isUnlockedWith(finishedStories))
        .toList(growable: false);
  }

  /// The one piece still to win after [finishedStories], or null when all won.
  static KingdomScenery? nextAfter(int finishedStories) {
    for (final scenery in values) {
      if (!scenery.isUnlockedWith(finishedStories)) return scenery;
    }
    return null;
  }

  /// Scenery whose badge is reached exactly at [finishedStories], if any.
  static KingdomScenery? wonAt(int finishedStories) {
    for (final scenery in values) {
      if (scenery.badge?.requiredStories == finishedStories) return scenery;
    }
    return null;
  }

  /// The scenery to draw: [chosen] while it is unlocked, otherwise [none].
  ///
  /// The stored choice is never cleared. If a deleted story takes a child back
  /// below a threshold the scenery simply rests until it is won again.
  static KingdomScenery shown(KingdomScenery chosen, int finishedStories) {
    return chosen.isUnlockedWith(finishedStories) ? chosen : none;
  }
}
