import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series.dart';

/// The books of a library grouped into numbered series.
///
/// A book with no stored series is volume 1 of the series that grows from it,
/// so the first book needs nothing stored and older books keep working. Order
/// is by volume number, then by date only to settle a tie; a deleted volume
/// leaves its number unused and nothing is renumbered.
class StorySeriesIndex {
  /// Groups [books], which may belong to any number of children.
  StorySeriesIndex(Iterable<StoryBook> books) : _groups = _group(books);

  final Map<String, List<StoryBook>> _groups;

  static Map<String, List<StoryBook>> _group(Iterable<StoryBook> books) {
    final groups = <String, List<StoryBook>>{};
    for (final book in books) {
      groups.putIfAbsent(seriesIdOf(book), () => <StoryBook>[]).add(book);
    }
    for (final members in groups.values) {
      members.sort((a, b) {
        final byVolume = volumeOf(a).compareTo(volumeOf(b));
        if (byVolume != 0) return byVolume;
        final byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });
    }
    return groups;
  }

  /// The id of the series [book] belongs to.
  static String seriesIdOf(StoryBook book) =>
      book.series?.id ?? StorySeries.idFor(book.id);

  /// The volume number of [book]; 1 for a book with no stored series.
  static int volumeOf(StoryBook book) => book.series?.volume ?? 1;

  /// Every book of [book]'s series, in volume order, [book] included.
  List<StoryBook> membersOf(StoryBook book) =>
      _groups[seriesIdOf(book)] ?? <StoryBook>[book];

  /// Whether [book] is part of a series.
  ///
  /// True for a sequel even when every other volume is gone or was never on
  /// this device, so an imported book still shows its number.
  bool isInSeries(StoryBook book) =>
      book.series != null || membersOf(book).length > 1;

  /// The volume number the next book written from [book] gets.
  ///
  /// One past the highest volume of the series on the device, of [book] itself
  /// and of any [queuedVolumes] (requests still being written), so two sequels
  /// of one volume never share a number and a deleted last volume's number is
  /// not handed out again while a later book remembers it.
  int nextVolumeAfter(
    StoryBook book, {
    Iterable<int> queuedVolumes = const [],
  }) {
    return nextVolumeIn(
      seriesIdOf(book),
      atLeast: volumeOf(book),
      queuedVolumes: queuedVolumes,
    );
  }

  /// One past the highest volume of series [seriesId] known here, [atLeast]
  /// and [queuedVolumes] included, never above the highest number allowed.
  int nextVolumeIn(
    String seriesId, {
    int atLeast = 1,
    Iterable<int> queuedVolumes = const [],
  }) {
    var highest = atLeast;
    for (final member in _groups[seriesId] ?? const <StoryBook>[]) {
      final volume = volumeOf(member);
      if (volume > highest) highest = volume;
    }
    for (final volume in queuedVolumes) {
      if (volume > highest) highest = volume;
    }
    return highest >= StorySeries.maximumVolume
        ? StorySeries.maximumVolume
        : highest + 1;
  }

  /// The series position of a new volume that continues [book].
  StorySeries continuing(
    StoryBook book, {
    Iterable<int> queuedVolumes = const [],
  }) {
    return StorySeries(
      id: seriesIdOf(book),
      volume: nextVolumeAfter(book, queuedVolumes: queuedVolumes),
      previousBookId: book.id,
      recap: buildSeriesRecap(book),
    );
  }
}

/// Builds the recap of [book] from what it already holds; no AI is involved.
///
/// People come from the named supporting people and the look book's
/// companions, places from the look book, and events from the first sentence of
/// up to three pages spread over the story, the last page included.
StorySeriesRecap buildSeriesRecap(StoryBook book) {
  final content = book.content;
  final look = content.lookBook;
  final people = <String>[];
  void addPerson(String name) {
    final one = name.trim();
    final known = people.any((p) => p.toLowerCase() == one.toLowerCase());
    if (one.isNotEmpty &&
        one.length <= StorySeriesRecap.maximumPersonLength &&
        !known) {
      people.add(one);
    }
  }

  for (final person in content.request.prompt.memory.people) {
    addPerson(person.name);
  }
  for (final person in look?.people ?? const <LookPerson>[]) {
    addPerson(person.who);
  }
  final pages = content.pages;
  final picked = <int>{
    if (pages.length > 2) pages.length ~/ 3,
    if (pages.length > 3) (pages.length * 2) ~/ 3,
    if (pages.isNotEmpty) pages.length - 1,
  };
  final events = <String>[
    for (final index in picked.toList()..sort())
      ?_firstSentence(pages[index].text),
  ];
  return StorySeriesRecap(
    previousTitle: _cut(content.title, StorySeriesRecap.maximumTitleLength),
    people: people.take(StorySeriesRecap.maximumPeople).toList(growable: false),
    places: look?.places ?? const <String>[],
    events: events,
    lookBook: look?.forNextVolume,
  );
}

String _cut(String value, int most) {
  final one = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  return one.length <= most ? one : one.substring(0, most).trimRight();
}

/// The first sentence of [text], cut to an event's length, or null when blank.
String? _firstSentence(String text) {
  final one = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (one.isEmpty) return null;
  final end = RegExp(r'[.!?\u061F\u3002](?=\s|$)').firstMatch(one);
  final sentence = end == null ? one : one.substring(0, end.end);
  return _cut(sentence, StorySeriesRecap.maximumEventLength);
}
