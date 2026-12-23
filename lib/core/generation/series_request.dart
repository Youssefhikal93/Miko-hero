import 'package:miko_hero/core/models/story_series.dart';

/// The `series` part of a story request for the Worker, or nothing at all.
///
/// Built from the recap the parent confirmed. The child's name, in every
/// spelling in [heroNames], goes out as `HERO` in the earlier title, the
/// events and the look book, exactly as earlier-book summaries do. Empty for a
/// book that is not a sequel, so a plain request is unchanged.
Map<String, Object> seriesRequestJson(
  StorySeries? series,
  Iterable<String> heroNames,
) {
  if (series == null || series.volume < 2) return const <String, Object>{};
  final names = heroNames
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .toList(growable: false);
  // As typed anywhere, and in any case as a whole word: "Ali" leaves "alien".
  String nameless(String value) => names.fold(
    value,
    (text, name) => text
        .replaceAll(name, 'HERO')
        .replaceAll(
          RegExp(
            '(?<!\\p{L})${RegExp.escape(name)}(?!\\p{L})',
            caseSensitive: false,
            unicode: true,
          ),
          'HERO',
        ),
  );
  // HERO can be longer than the name it replaces, and the Worker refuses text
  // over a limit, so every text is cut after the replacement.
  String text(String value, int most) {
    final one = nameless(
      value,
    ).replaceAll(RegExp(r'[\s\u0000-\u001F\u007F-\u009F]+'), ' ').trim();
    return one.length <= most ? one : one.substring(0, most).trimRight();
  }

  List<String> texts(List<String> values, int most) =>
      values.map((value) => text(value, most)).toList(growable: false);
  Object? anonymous(Object? value) => switch (value) {
    String() => nameless(value),
    List() => value.map(anonymous).toList(growable: false),
    Map() => <String, Object?>{
      for (final entry in value.entries)
        entry.key as String: anonymous(entry.value),
    },
    _ => value,
  };
  final recap = series.recap;
  final look = recap?.lookBook;
  return <String, Object>{
    'series': <String, Object>{
      'volume': series.volume,
      if (recap != null) ...<String, Object>{
        'previousTitle': text(
          recap.previousTitle,
          StorySeriesRecap.maximumTitleLength,
        ),
        'people': texts(recap.people, StorySeriesRecap.maximumPersonLength),
        'places': texts(recap.places, StorySeriesRecap.maximumPlaceLength),
        'events': texts(recap.events, StorySeriesRecap.maximumEventLength),
        if (look != null) 'look': anonymous(look.toJson())!,
      },
    },
  };
}
