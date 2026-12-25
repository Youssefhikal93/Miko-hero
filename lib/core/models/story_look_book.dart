/// A person or companion who must look the same on every page of one story.
class LookPerson {
  /// Creates a person known by [who] (how the scenes name them) and [looks].
  const LookPerson({required this.who, required this.looks});

  /// How the scenes name this person, for example a role or a name.
  final String who;

  /// Hair, skin tone and clothes in a few words.
  final String looks;
}

/// The small look book the writer fixes once per story.
///
/// It holds what the book is about, the moment on its cover, the main places,
/// the time of day and light, a few recurring props and every companion's
/// looks. It is kept with the draft and the stored story
/// and repeated in every picture request, so a resumed book, a redrawn picture
/// and the pictures drawn later all use the same one. Bounds match
/// `cloud/scenes.mjs`; the Worker checks them again.
class StoryLookBook {
  /// Creates a look book from values that already respect the bounds.
  const StoryLookBook({
    this.subject = '',
    this.cover = '',
    this.places = const <String>[],
    this.light = '',
    this.props = const <String>[],
    this.people = const <LookPerson>[],
  });

  /// Reads a stored or received look book; null for anything unusable.
  ///
  /// A look book is never worth failing a story over, so malformed input is
  /// dropped, and single invalid items are skipped rather than the whole book.
  static StoryLookBook? tryParse(Object? json) {
    if (json is! Map) return null;
    List<String> strings(Object? value, int most, int length) => <String>[
      if (value is List)
        for (final item in value)
          if (_ok(item, length)) (item as String).trim(),
    ].take(most).toList(growable: false);
    final people = <LookPerson>[
      if (json['people'] is List)
        for (final item in json['people'] as List)
          if (item is Map && _ok(item['who'], 40) && _ok(item['looks'], 160))
            LookPerson(
              who: (item['who'] as String).trim(),
              looks: (item['looks'] as String).trim(),
            ),
    ].take(5).toList(growable: false);
    String phrase(Object? value, int length) =>
        _ok(value, length) ? (value as String).trim() : '';
    final light = phrase(json['light'], 80);
    final book = StoryLookBook(
      subject: phrase(json['subject'], 120),
      cover: phrase(json['cover'], 200),
      places: strings(json['places'], 2, 120),
      light: light,
      props: strings(json['props'], 3, 60),
      people: people,
    );
    return book.isEmpty ? null : book;
  }

  static bool _ok(Object? value, int length) =>
      value is String && value.trim().isNotEmpty && value.length <= length;

  /// What the book is about, in a few English words; empty for older books.
  final String subject;

  /// The cover's moment: the hero doing what the theme is about, in English.
  final String cover;

  /// One or two main places, as short English phrases.
  final List<String> places;

  /// Time of day and light.
  final String light;

  /// Two or three recurring objects with their colors.
  final List<String> props;

  /// Companions and supporting people with their looks.
  final List<LookPerson> people;

  /// Whether nothing is fixed.
  bool get isEmpty =>
      subject.isEmpty &&
      cover.isEmpty &&
      places.isEmpty &&
      light.isEmpty &&
      props.isEmpty &&
      people.isEmpty;

  /// The same look book holding only [people].
  StoryLookBook withPeople(List<LookPerson> people) => StoryLookBook(
    subject: subject,
    cover: cover,
    places: places,
    light: light,
    props: props,
    people: people,
  );

  /// What the next volume of a series takes along: how things look, but never
  /// what this book is about or its cover, which are its own.
  StoryLookBook? get forNextVolume {
    final book = StoryLookBook(
      places: places,
      light: light,
      props: props,
      people: people,
    );
    return book.isEmpty ? null : book;
  }

  /// Converts the look book to JSON for storage and for the Worker.
  Map<String, Object> toJson() => <String, Object>{
    if (subject.isNotEmpty) 'subject': subject,
    if (cover.isNotEmpty) 'cover': cover,
    'places': places,
    'light': light,
    'props': props,
    'people': <Map<String, String>>[
      for (final person in people) {'who': person.who, 'looks': person.looks},
    ],
  };
}
