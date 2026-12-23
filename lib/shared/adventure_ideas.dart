import 'dart:math' as math;

import 'package:miko_hero/l10n/app_localizations.dart';

/// One adventure sentence and the world artwork it belongs to.
typedef AdventureIdea = ({String text, int? world});

/// Every adventure idea the story form can offer, and the world each belongs to.
///
/// The one table. The six world tiles come first, in the order of the
/// adventure atlas (Ramadan, space, ocean, dinosaurs, castle, dreams), so a
/// preset's position here is its world number. The surprises follow; each is
/// tagged with a world when one fits and with none when none does (a garden,
/// a bakery, a kite), so cover artwork can ask [worldOf] about any theme
/// without keeping a second list.
abstract final class AdventureIdeas {
  /// Number of world tiles in the adventure atlas.
  static const int worldCount = 6;

  /// Number of bundled surprise ideas.
  static const int surpriseCount = 24;

  /// How many of the most recent surprises are kept out of the next draw.
  static const int recentMemory = 8;

  /// World number of each surprise, in the order of the `surpriseIdeaNN` texts.
  static const List<int?> _surpriseWorlds = <int?>[
    1, 1, 1, // tiny star, comet picnic, dancing robot
    2, 2, 2, // lighthouse turtle, seahorse race, message in a bottle
    4, 3, 3, // baby dragon, giant egg, painting dinosaur
    4, 4, 4, // dark-shy knight, seasons castle, mountain cloud
    5, 5, 5, // bedtime lantern, pillow boat, rainbow slide
    null, null, null, null, null, null, null, null, null,
  ];

  /// Preferences key of the surprises this device showed lately.
  static const String recentKey = 'surprise_recent_v1';

  /// Set only by tests, so a surprise draws the same surprise every run.
  static math.Random? randomOverride;

  /// The six world tiles' sentences, in world order.
  static List<String> presets(AppLocalizations t) => <String>[
    t.ramadanIdea,
    t.spaceIdea,
    t.oceanIdea,
    t.dinoIdea,
    t.castleIdea,
    t.dreamIdea,
  ];

  /// The bundled surprise sentences in [t]'s language, with their worlds.
  static List<AdventureIdea> surprises(AppLocalizations t) {
    final texts = <String>[
      t.surpriseIdea01,
      t.surpriseIdea02,
      t.surpriseIdea03,
      t.surpriseIdea04,
      t.surpriseIdea05,
      t.surpriseIdea06,
      t.surpriseIdea07,
      t.surpriseIdea08,
      t.surpriseIdea09,
      t.surpriseIdea10,
      t.surpriseIdea11,
      t.surpriseIdea12,
      t.surpriseIdea13,
      t.surpriseIdea14,
      t.surpriseIdea15,
      t.surpriseIdea16,
      t.surpriseIdea17,
      t.surpriseIdea18,
      t.surpriseIdea19,
      t.surpriseIdea20,
      t.surpriseIdea21,
      t.surpriseIdea22,
      t.surpriseIdea23,
      t.surpriseIdea24,
    ];
    return <AdventureIdea>[
      for (final (i, text) in texts.indexed)
        (text: text, world: _surpriseWorlds[i]),
    ];
  }

  static List<List<AdventureIdea>>? _everyLanguage;

  /// The world number of [theme], in any shipped language, or null.
  ///
  /// Null means a theme the family typed, or a surprise that fits no world.
  /// Presets and surprises answer alike, so cover artwork needs only this.
  static int? worldOf(String theme) {
    final wanted = theme.trim();
    if (wanted.isEmpty) return null;
    final all = _everyLanguage ??= <List<AdventureIdea>>[
      for (final locale in AppLocalizations.supportedLocales)
        _allIn(lookupAppLocalizations(locale)),
    ];
    for (final language in all) {
      for (final idea in language) {
        if (idea.text == wanted) return idea.world;
      }
    }
    return null;
  }

  static List<AdventureIdea> _allIn(AppLocalizations t) => <AdventureIdea>[
    for (final (i, text) in presets(t).indexed) (text: text, world: i),
    ...surprises(t),
  ];

  /// Picks the next surprise from [pool] without repeating a recent one.
  ///
  /// [recent] holds the texts shown lately, newest last; [current] is what the
  /// form shows right now and is never chosen again. If the filters would leave
  /// nothing, the oldest memory is released first. [random] makes the choice
  /// reproducible: a seeded generator always draws the same idea.
  static String pick(
    List<String> pool, {
    required List<String> recent,
    required String current,
    required math.Random random,
  }) {
    assert(pool.isNotEmpty);
    final blocked = <String>{...recent.reversed.take(recentMemory), current};
    var fresh = pool.where((t) => !blocked.contains(t)).toList();
    if (fresh.isEmpty) fresh = pool.where((t) => t != current).toList();
    if (fresh.isEmpty) return pool.first;
    return fresh[random.nextInt(fresh.length)];
  }

  /// The new memory after showing [shown]: newest last, bounded.
  static List<String> remember(List<String> recent, String shown) {
    final next = <String>[...recent.where((t) => t != shown), shown];
    return next.length <= recentMemory
        ? next
        : next.sublist(next.length - recentMemory);
  }
}
