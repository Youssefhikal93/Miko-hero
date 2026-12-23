/// The opening, problem and ending kinds a story was written with.
///
/// The Worker picks them from its bundled lists and the book keeps them, so the
/// next request for the same child can avoid repeating them. Kinds are short
/// identifiers, never prose; a book saved before plots existed has none.
class StoryPlot {
  /// Creates a plot from three kind identifiers.
  const StoryPlot({
    required this.opening,
    required this.problem,
    required this.ending,
  });

  /// How the story opened.
  final String opening;

  /// The small problem in the middle.
  final String problem;

  /// How the story closed.
  final String ending;

  /// Longest kind identifier accepted.
  static const maximumKindLength = 24;

  /// Reads a plot from [value], or null when it is absent or malformed.
  static StoryPlot? tryParse(Object? value) {
    if (value is! Map) return null;
    final opening = value['opening'];
    final problem = value['problem'];
    final ending = value['ending'];
    bool ok(Object? kind) =>
        kind is String &&
        kind.isNotEmpty &&
        kind.length <= maximumKindLength &&
        RegExp(r'^[A-Za-z]+$').hasMatch(kind);
    if (!ok(opening) || !ok(problem) || !ok(ending)) return null;
    return StoryPlot(
      opening: opening! as String,
      problem: problem! as String,
      ending: ending! as String,
    );
  }

  /// Converts the plot to local JSON.
  Map<String, Object> toJson() => <String, Object>{
    'opening': opening,
    'problem': problem,
    'ending': ending,
  };

  @override
  bool operator ==(Object other) =>
      other is StoryPlot &&
      other.opening == opening &&
      other.problem == problem &&
      other.ending == ending;

  @override
  int get hashCode => Object.hash(opening, problem, ending);
}
