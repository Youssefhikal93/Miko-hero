import 'package:miko_hero/core/models/story_look_book.dart';

/// What the next volume of a series is told about the earlier one.
///
/// It is built on the device from the earlier book, shown to the parent, who
/// can switch parts off or edit them, and only then sent. Every list is short
/// and every text is bounded; the bounds match `cloud/series.mjs`, which checks
/// them again. The child's name is replaced by `HERO` when it is sent.
class StorySeriesRecap {
  /// Creates a recap from values that already respect the bounds.
  const StorySeriesRecap({
    this.previousTitle = '',
    this.people = const <String>[],
    this.places = const <String>[],
    this.events = const <String>[],
    this.lookBook,
  });

  /// Reads a stored recap; null for anything unusable.
  ///
  /// Never worth failing a book over, so single bad items are skipped.
  static StorySeriesRecap? tryParse(Object? json) {
    if (json is! Map) return null;
    List<String> strings(Object? value, int most, int length) => <String>[
      if (value is List)
        for (final item in value)
          if (_ok(item, length)) (item as String).trim(),
    ].take(most).toList(growable: false);
    final title = json['previousTitle'];
    return StorySeriesRecap(
      previousTitle: _ok(title, maximumTitleLength)
          ? (title as String).trim()
          : '',
      people: strings(json['people'], maximumPeople, maximumPersonLength),
      places: strings(json['places'], maximumPlaces, maximumPlaceLength),
      events: strings(json['events'], maximumEvents, maximumEventLength),
      lookBook: StoryLookBook.tryParse(json['look']),
    );
  }

  static bool _ok(Object? value, int length) =>
      value is String && value.trim().isNotEmpty && value.length <= length;

  /// Most characters in the earlier title.
  static const int maximumTitleLength = 80;

  /// Most people carried over.
  static const int maximumPeople = 6;

  /// Most characters in one person.
  static const int maximumPersonLength = 60;

  /// Most places carried over.
  static const int maximumPlaces = 3;

  /// Most characters in one place.
  static const int maximumPlaceLength = 120;

  /// Most events carried over.
  static const int maximumEvents = 3;

  /// Most characters in one event.
  static const int maximumEventLength = 160;

  /// Title of the earlier book.
  final String previousTitle;

  /// Companions and supporting people who return.
  final List<String> people;

  /// Places that return, as short English phrases.
  final List<String> places;

  /// A few things that happened, in words.
  final List<String> events;

  /// The earlier book's look book; its entries win in the new volume.
  final StoryLookBook? lookBook;

  /// Whether nothing is carried over.
  bool get isEmpty =>
      previousTitle.isEmpty &&
      people.isEmpty &&
      places.isEmpty &&
      events.isEmpty &&
      (lookBook?.isEmpty ?? true);

  /// This recap with the parent's choices applied.
  ///
  /// A list left as `null` is unchanged; the look book follows the people and
  /// places the parent kept, so a place switched off is not carried forward.
  StorySeriesRecap copyWith({
    String? previousTitle,
    List<String>? people,
    List<String>? places,
    List<String>? events,
  }) {
    final keptPeople = _bounded(
      people ?? this.people,
      maximumPeople,
      maximumPersonLength,
    );
    final keptPlaces = _bounded(
      places ?? this.places,
      maximumPlaces,
      maximumPlaceLength,
    );
    bool kept(List<String> list, String item) =>
        list.any((one) => one.toLowerCase() == item.toLowerCase());
    final look = lookBook;
    return StorySeriesRecap(
      previousTitle: previousTitle ?? this.previousTitle,
      people: keptPeople,
      places: keptPlaces,
      events: _bounded(
        events ?? this.events,
        maximumEvents,
        maximumEventLength,
      ),
      lookBook: look == null
          ? null
          : StoryLookBook(
              places: <String>[
                for (final place in look.places)
                  if (kept(keptPlaces, place)) place,
              ],
              light: look.light,
              props: look.props,
              people: <LookPerson>[
                for (final person in look.people)
                  if (kept(keptPeople, person.who)) person,
              ],
            ),
    );
  }

  static List<String> _bounded(List<String> items, int most, int length) {
    return List<String>.unmodifiable(
      <String>[
        for (final item in items)
          if (item.trim().isNotEmpty)
            item.trim().length <= length
                ? item.trim()
                : item.trim().substring(0, length).trimRight(),
      ].take(most),
    );
  }

  /// Converts the recap to JSON for storage.
  Map<String, Object> toJson() => <String, Object>{
    'previousTitle': previousTitle,
    'people': people,
    'places': places,
    'events': events,
    'look': ?lookBook?.toJson(),
  };
}

/// Where one book stands in a numbered series.
///
/// Stored with the request and so with the book; a book written before series
/// existed, and the first book of every series, has none. Order is by
/// [volume], never by date, and numbers are never renumbered when a volume is
/// deleted.
class StorySeries {
  /// Creates the series position of one volume.
  const StorySeries({
    required this.id,
    required this.volume,
    this.previousBookId,
    this.recap,
  });

  /// Reads a stored series; null when absent or malformed.
  static StorySeries? tryParse(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final volume = json['volume'];
    final previous = json['previousBookId'];
    if (id is! String ||
        id.isEmpty ||
        id.length > maximumIdLength ||
        volume is! int ||
        volume < 1 ||
        volume > maximumVolume) {
      return null;
    }
    return StorySeries(
      id: id,
      volume: volume,
      previousBookId: previous is String && previous.isNotEmpty
          ? previous
          : null,
      recap: StorySeriesRecap.tryParse(json['recap']),
    );
  }

  /// Most characters in a series id.
  static const int maximumIdLength = 120;

  /// Highest volume number.
  static const int maximumVolume = 99;

  /// The id of the series that grows from the book [bookId].
  static String idFor(String bookId) => 'series-$bookId';

  /// Stable id shared by every volume.
  final String id;

  /// One-based volume number; the first book is volume 1.
  final int volume;

  /// The book this volume continues; it may have been deleted since.
  final String? previousBookId;

  /// What the writer is told about the earlier volume.
  final StorySeriesRecap? recap;

  /// The same position under another volume number.
  StorySeries withVolume(int number) => StorySeries(
    id: id,
    volume: number,
    previousBookId: previousBookId,
    recap: recap,
  );

  /// The same position with the parent's edited [recap].
  StorySeries withRecap(StorySeriesRecap? edited) => StorySeries(
    id: id,
    volume: volume,
    previousBookId: previousBookId,
    recap: edited,
  );

  /// Converts the position to JSON for storage.
  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    'volume': volume,
    'previousBookId': ?previousBookId,
    'recap': ?recap?.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is StorySeries &&
      other.id == id &&
      other.volume == volume &&
      other.previousBookId == previousBookId;

  @override
  int get hashCode => Object.hash(id, volume, previousBookId);
}
