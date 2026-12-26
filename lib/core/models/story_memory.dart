/// Who can come along in a story, and how they relate to the hero.
///
/// The names are stored and sent, and match `roles` in `cloud/memory.mjs`.
enum StoryPersonRole {
  /// The hero's mother.
  mother,

  /// The hero's father.
  father,

  /// The hero's sister.
  sister,

  /// The hero's brother.
  brother,

  /// The hero's grandmother.
  grandmother,

  /// The hero's grandfather.
  grandfather,

  /// A friend of the hero.
  friend,

  /// Somebody else close to the hero, such as a saved person with no closer
  /// role or a sibling whose gender is not set.
  other,
}

/// Longest id of a saved person a story keeps.
const maximumStoryPersonIdLength = 80;

/// A supporting person who comes along.
///
/// Stored as `{role, name?, memberId?}`. The optional [memberId] names the
/// saved person (or sibling profile) on this device, so a later picture can
/// use their photo. It is local: [toRequestJson] leaves it out, so it is never
/// sent to the Worker, and story files drop it too. Readers ignore keys they
/// do not know and drop a malformed id instead of failing the request.
class StoryPerson {
  /// Creates a person with their [role] and, optionally, the [name] to use
  /// and the [memberId] of the saved person this is.
  const StoryPerson({required this.role, this.name = '', this.memberId});

  /// Restores a stored person.
  factory StoryPerson.fromJson(Map<String, Object?> json) {
    final name = json['name'] ?? '';
    final role = StoryPersonRole.values.asNameMap()[json['role']];
    if (name is! String || role == null) {
      throw const FormatException('Malformed story person.');
    }
    final id = json['memberId'];
    return StoryPerson(
      name: name,
      role: role,
      memberId:
          id is String &&
              id.isNotEmpty &&
              id.length <= maximumStoryPersonIdLength
          ? id
          : null,
    );
  }

  /// Name the story uses, as the parent typed it; empty when none was given.
  final String name;

  /// How this person relates to the hero.
  final StoryPersonRole role;

  /// Id of the saved person on this device, or null for a person described
  /// in words only. Never sent and never written to a story file.
  final String? memberId;

  /// Converts the person to JSON for storage on this device.
  Map<String, Object> toJson() => {
    if (name.isNotEmpty) 'name': name,
    'role': role.name,
    'memberId': ?memberId,
  };

  /// The person as the Worker receives them: no local id, and [looks] (what a
  /// parent wrote about them) when there are some.
  Map<String, Object> toRequestJson({String looks = ''}) => {
    if (name.isNotEmpty) 'name': name,
    'role': role.name,
    if (looks.isNotEmpty) 'looks': looks,
  };

  /// This person without the local id.
  StoryPerson withoutLocalId() => StoryPerson(role: role, name: name);

  @override
  bool operator ==(Object other) =>
      other is StoryPerson &&
      other.name == name &&
      other.role == role &&
      other.memberId == memberId;

  @override
  int get hashCode => Object.hash(name, role, memberId);
}

/// Real details a parent may add to one story for one child.
///
/// Everything is optional and bounded; [none] changes nothing in a request.
/// Build one with [StoryMemory.cleaned] so the bounds always hold. It belongs
/// to the request, and so to its saved story: a retry sends the same details,
/// and a different child never starts from them.
class StoryMemory {
  /// Creates a memory from values that already respect the bounds.
  const StoryMemory({
    this.event = '',
    this.object = '',
    this.people = const <StoryPerson>[],
  });

  /// Trims, collapses white space and enforces every bound.
  ///
  /// Text beyond a limit is cut and only the first
  /// [maximumPeople] are kept.
  factory StoryMemory.cleaned({
    String event = '',
    String object = '',
    Iterable<StoryPerson> people = const <StoryPerson>[],
  }) {
    return StoryMemory(
      event: _clean(event, maximumEventLength),
      object: _clean(object, maximumObjectLength),
      people: List<StoryPerson>.unmodifiable(
        people
            .map(
              (p) => StoryPerson(
                name: _clean(p.name, maximumNameLength),
                role: p.role,
                memberId: p.memberId,
              ),
            )
            .take(maximumPeople),
      ),
    );
  }

  /// Restores stored JSON; a request saved before memories existed has none.
  factory StoryMemory.fromJson(Object? json) {
    if (json == null) return none;
    if (json is! Map<String, Object?>) {
      throw const FormatException('Malformed story memory.');
    }
    final event = json['event'] ?? '';
    final object = json['object'] ?? '';
    final people = json['people'] ?? const <Object?>[];
    if (event is! String || object is! String || people is! List) {
      throw const FormatException('Malformed story memory.');
    }
    return StoryMemory.cleaned(
      event: event,
      object: object,
      people: [
        for (final person in people)
          if (person is Map<String, Object?>)
            StoryPerson.fromJson(person)
          else
            throw const FormatException('Malformed story person.'),
      ],
    );
  }

  /// No details at all.
  static const StoryMemory none = StoryMemory();

  /// Most characters in the event.
  static const int maximumEventLength = 120;

  /// Most characters in the favourite object.
  static const int maximumObjectLength = 60;

  /// Most characters in a person's name.
  static const int maximumNameLength = 30;

  /// Most supporting people.
  static const int maximumPeople = 4;

  /// A real event, such as a first school day; empty when none.
  final String event;

  /// A favourite object; empty when none.
  final String object;

  /// Supporting people with their roles, in the order told.
  final List<StoryPerson> people;

  /// Whether nothing was added, so the request stays as it always was.
  bool get isEmpty => event.isEmpty && object.isEmpty && people.isEmpty;

  /// Converts to JSON for storage on this device, leaving out what is blank.
  Map<String, Object> toJson() => {
    if (event.isNotEmpty) 'event': event,
    if (object.isNotEmpty) 'object': object,
    if (people.isNotEmpty) 'people': [for (final p in people) p.toJson()],
  };

  /// Converts to the JSON the Worker receives: no local ids at all.
  ///
  /// [looks] maps the id of a saved person to the words a parent wrote about
  /// what they look like; they ride along so the writer uses them.
  Map<String, Object> toRequestJson({Map<String, String> looks = const {}}) => {
    if (event.isNotEmpty) 'event': event,
    if (object.isNotEmpty) 'object': object,
    if (people.isNotEmpty)
      'people': [
        for (final p in people) p.toRequestJson(looks: looks[p.memberId] ?? ''),
      ],
  };

  /// This memory with every local id removed, for a file that leaves the device.
  StoryMemory withoutLocalIds() => StoryMemory(
    event: event,
    object: object,
    people: [for (final p in people) p.withoutLocalId()],
  );

  /// This memory with [event] replaced and the bounds re-applied.
  StoryMemory withEvent(String value) =>
      StoryMemory.cleaned(event: value, object: object, people: people);

  /// This memory with [object] replaced and the bounds re-applied.
  StoryMemory withObject(String value) =>
      StoryMemory.cleaned(event: event, object: value, people: people);

  /// This memory with the people replaced and the bounds re-applied.
  StoryMemory withPeople(Iterable<StoryPerson> value) =>
      StoryMemory.cleaned(event: event, object: object, people: value);

  @override
  bool operator ==(Object other) =>
      other is StoryMemory &&
      other.event == event &&
      other.object == object &&
      _samePeople(other.people);

  @override
  int get hashCode => Object.hash(event, object, Object.hashAll(people));

  bool _samePeople(List<StoryPerson> other) {
    if (other.length != people.length) return false;
    for (var i = 0; i < people.length; i++) {
      if (other[i] != people[i]) return false;
    }
    return true;
  }

  static String _clean(String value, int most) {
    final trimmed = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    // Cut by whole characters, so an emoji is never split in two.
    return String.fromCharCodes(trimmed.runes.take(most)).trimRight();
  }
}
