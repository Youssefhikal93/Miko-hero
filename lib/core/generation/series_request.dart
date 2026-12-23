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
  String nameless(String value) => names.fold(
    value,
    (text, name) => text.replaceAll(
      RegExp(RegExp.escape(name), caseSensitive: false),
      'HERO',
    ),
  );
  Object? anonymous(Object? value) => switch (value) {
    String() => nameless(value),
    List() => value.map(anonymous).toList(growable: false),
    Map() => <String, Object?>{
      for (final entry in value.entries)
        entry.key as String: anonymous(entry.value),
    },
    _ => value,
  };
  final recap = series.recap?.toJson() ?? const <String, Object>{};
  return <String, Object>{
    'series': <String, Object?>{
      for (final entry in recap.entries) entry.key: anonymous(entry.value),
      'volume': series.volume,
    }.cast<String, Object>(),
  };
}
