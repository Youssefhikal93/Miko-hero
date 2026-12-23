import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';

/// The people of a story who appear in one page's scene, and what the page's
/// look book still has to say.
///
/// The writer names people in scenes by their name or, without one, by role
/// ("the hero's grandmother"). Matching works on whole words, never on parts
/// of words, so "mother" never finds a "grandmother". It lives in the app so
/// the app can send a page only the photos of people that page shows.
class PageCast {
  /// Creates the result of [castForPage].
  const PageCast({
    required this.present,
    required this.lookBookLooks,
    required this.look,
  });

  /// Indexes into the chosen people, in the order they were chosen.
  final List<int> present;

  /// Clothes and hair the look book gives a present person, by index.
  final Map<int, String> lookBookLooks;

  /// The look book without the people the page's cast already covers, so a
  /// person is never described twice; null when nothing is left to say.
  final StoryLookBook? look;
}

// One list per role: the words a scene uses for one such person, then the
// words it uses for several of them. Lower case; matching ignores case.
const Map<StoryPersonRole, ({Set<String> one, Set<String> many})> _roleWords =
    <StoryPersonRole, ({Set<String> one, Set<String> many})>{
      StoryPersonRole.mother: (
        one: {'mother', 'mom', 'mum', 'mama', 'mommy', 'mummy', 'mamma'},
        many: {'mothers', 'moms', 'mums', 'mamas'},
      ),
      StoryPersonRole.father: (
        one: {'father', 'dad', 'daddy', 'papa', 'dada'},
        many: {'fathers', 'dads', 'daddies'},
      ),
      StoryPersonRole.sister: (one: {'sister', 'sis'}, many: {'sisters'}),
      StoryPersonRole.brother: (one: {'brother', 'bro'}, many: {'brothers'}),
      StoryPersonRole.grandmother: (
        one: {'grandmother', 'grandma', 'grandmom', 'granny', 'gran', 'nana'},
        many: {'grandmothers', 'grandmas', 'grannies'},
      ),
      StoryPersonRole.grandfather: (
        one: {'grandfather', 'grandpa', 'grandad', 'granddad', 'gramps'},
        many: {'grandfathers', 'grandpas', 'grandads'},
      ),
      StoryPersonRole.friend: (one: {'friend'}, many: {'friends'}),
      StoryPersonRole.other: (one: <String>{}, many: <String>{}),
    };

// Words for a group: each role named gets the plural reading.
const Map<String, List<StoryPersonRole>> _groupWords =
    <String, List<StoryPersonRole>>{
      'parents': [StoryPersonRole.mother, StoryPersonRole.father],
      'grandparents': [
        StoryPersonRole.grandmother,
        StoryPersonRole.grandfather,
      ],
      'siblings': [StoryPersonRole.sister, StoryPersonRole.brother],
    };

final RegExp _word = RegExp(r'[\p{L}\p{M}\p{N}]+', unicode: true);

List<String> _tokens(String text) => <String>[
  for (final match in _word.allMatches(text)) match.group(0)!,
];

/// A name matches when each of its words appears whole in the text. A word
/// written with a capital must appear with one too, so a person called Rose
/// is not found in "a red rose"; scripts without capitals match as they are.
bool _nameInText(String name, List<String> tokens) {
  final words = _tokens(name).where((w) => w.runes.length >= 2).toList();
  if (words.isEmpty) return false;
  final lower = <String>{for (final t in tokens) t.toLowerCase()};
  final exact = tokens.toSet();
  return words.any((word) {
    final cased = word != word.toLowerCase();
    return cased
        ? exact.contains(word) || exact.contains(word.toUpperCase())
        : lower.contains(word.toLowerCase());
  });
}

/// Which of [chosen] the [text] names, by name, role word, or role plural.
///
/// - A name found in the text is a certain match.
/// - A role word matches the one chosen person of that role.
/// - A plural role word ("sisters", "parents") matches every chosen person of
///   that role.
/// - A singular role word with several chosen people of that role and none of
///   them named is ambiguous and matches nobody: a wrong face is worse than
///   a description.
Set<int> peopleNamedIn(String text, List<StoryPerson> chosen) {
  final tokens = _tokens(text);
  final lower = <String>{for (final t in tokens) t.toLowerCase()};
  final found = <int>{
    for (var i = 0; i < chosen.length; i++)
      if (chosen[i].name.isNotEmpty && _nameInText(chosen[i].name, tokens)) i,
  };
  final plural = <StoryPersonRole>{
    for (final entry in _groupWords.entries)
      if (lower.contains(entry.key)) ...entry.value,
  };
  for (final role in StoryPersonRole.values) {
    final words = _roleWords[role]!;
    final several = plural.contains(role) || lower.any(words.many.contains);
    final single = lower.any(words.one.contains);
    if (!several && !single) continue;
    final holders = <int>[
      for (var i = 0; i < chosen.length; i++)
        if (chosen[i].role == role) i,
    ];
    if (holders.isEmpty) continue;
    if (several) {
      found.addAll(holders);
    } else if (holders.length == 1) {
      found.add(holders.single);
    }
  }
  return found;
}

/// The people of [chosen] [scene] shows, and the look book to repeat.
///
/// A look-book person whose label names one of [chosen] belongs to that
/// person (or people, for a plural label): their looks are carried over and
/// the entry is dropped from [PageCast.look], so the Worker
/// never describes the same person twice.
PageCast castForPage({
  required String scene,
  required List<StoryPerson> chosen,
  StoryLookBook? lookBook,
}) {
  if (chosen.isEmpty) {
    return PageCast(
      present: const <int>[],
      lookBookLooks: const <int, String>{},
      look: lookBook,
    );
  }
  final present = peopleNamedIn(scene, chosen);
  final looks = <int, String>{};
  final kept = <LookPerson>[];
  for (final entry in lookBook?.people ?? const <LookPerson>[]) {
    final owners = peopleNamedIn(entry.who, chosen);
    if (owners.isEmpty) {
      kept.add(entry);
    } else {
      for (final owner in owners) {
        looks.putIfAbsent(owner, () => entry.looks);
      }
    }
  }
  final book = lookBook == null
      ? null
      : StoryLookBook(
          places: lookBook.places,
          light: lookBook.light,
          props: lookBook.props,
          people: kept,
        );
  return PageCast(
    present: present.toList()..sort(),
    lookBookLooks: looks,
    look: book == null || book.isEmpty ? null : book,
  );
}
