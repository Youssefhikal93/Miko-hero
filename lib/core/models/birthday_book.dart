/// The extra choices that turn one story request into a birthday book.
///
/// A parent picks the age being celebrated, up to [maximumHighlights] moments
/// from the child's year, and an optional dedication. Only [age] and
/// [highlights] ever reach the Worker (see [toWorkerJson]); the dedication
/// stays on the device and prefills the PDF dedication page. No birth date is
/// held here: the age is a plain number the parent confirmed.
///
/// Build one with [BirthdayBook.cleaned] so the bounds always hold. It belongs
/// to the request and so to its saved book: a retry sends the same details,
/// and a different child never starts from them.
class BirthdayBook {
  /// Creates a birthday book from values that already respect the bounds.
  const BirthdayBook({
    required this.age,
    this.highlights = const <String>[],
    this.dedication = '',
  });

  /// Clamps the age and trims, cuts and limits every text.
  ///
  /// Blank highlights are dropped, text beyond a limit is cut by whole
  /// characters and only the first [maximumHighlights] are kept.
  factory BirthdayBook.cleaned({
    required int age,
    Iterable<String> highlights = const <String>[],
    String dedication = '',
  }) {
    return BirthdayBook(
      age: age.clamp(minimumAge, maximumAge),
      highlights: List<String>.unmodifiable(
        highlights
            .map((h) => _line(h, maximumHighlightLength))
            .where((h) => h.isNotEmpty)
            .take(maximumHighlights),
      ),
      dedication: _dedication(dedication),
    );
  }

  /// Restores stored JSON; a book saved before birthday books has none.
  static BirthdayBook? fromJson(Object? json) {
    if (json == null) return null;
    if (json is! Map<String, Object?>) {
      throw const FormatException('Malformed birthday book.');
    }
    final age = json['age'];
    final highlights = json['highlights'] ?? const <Object?>[];
    final dedication = json['dedication'] ?? '';
    if (age is! int ||
        highlights is! List ||
        highlights.any((h) => h is! String) ||
        dedication is! String) {
      throw const FormatException('Malformed birthday book.');
    }
    return BirthdayBook.cleaned(
      age: age,
      highlights: highlights.cast<String>(),
      dedication: dedication,
    );
  }

  /// Youngest age that can be celebrated.
  static const int minimumAge = 1;

  /// Oldest age that can be celebrated; matches the Worker.
  static const int maximumAge = 17;

  /// Most highlights of the year.
  static const int maximumHighlights = 5;

  /// Most characters in one highlight.
  static const int maximumHighlightLength = 80;

  /// Most characters in the dedication; matches the PDF dedication page.
  static const int maximumDedicationLength = 240;

  /// The age being celebrated.
  final int age;

  /// Moments from the child's year, in the order told.
  final List<String> highlights;

  /// Personal message kept with the book; empty when none.
  final String dedication;

  /// Converts to JSON for storage with the request.
  Map<String, Object> toJson() => <String, Object>{
    'age': age,
    if (highlights.isNotEmpty) 'highlights': highlights,
    if (dedication.isNotEmpty) 'dedication': dedication,
  };

  /// The only part the Worker is told: the age and the highlights.
  Map<String, Object> toWorkerJson() => <String, Object>{
    'age': age,
    if (highlights.isNotEmpty) 'highlights': highlights,
  };

  /// This book with [value] as the age, bounds re-applied.
  BirthdayBook withAge(int value) => BirthdayBook.cleaned(
    age: value,
    highlights: highlights,
    dedication: dedication,
  );

  /// This book with [value] as the highlights, bounds re-applied.
  BirthdayBook withHighlights(Iterable<String> value) =>
      BirthdayBook.cleaned(age: age, highlights: value, dedication: dedication);

  /// This book with [value] as the dedication, bounds re-applied.
  BirthdayBook withDedication(String value) =>
      BirthdayBook.cleaned(age: age, highlights: highlights, dedication: value);

  @override
  bool operator ==(Object other) =>
      other is BirthdayBook &&
      other.age == age &&
      other.dedication == dedication &&
      _same(other.highlights);

  @override
  int get hashCode => Object.hash(age, dedication, Object.hashAll(highlights));

  bool _same(List<String> other) {
    if (other.length != highlights.length) return false;
    for (var i = 0; i < other.length; i++) {
      if (other[i] != highlights[i]) return false;
    }
    return true;
  }

  static String _cut(String value, int most) =>
      String.fromCharCodes(value.runes.take(most)).trimRight();

  static String _line(String value, int most) => _cut(
    value
        .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim(),
    most,
  );

  static String _dedication(String value) => _cut(
    value
        .replaceAll(RegExp(r'[\u0000-\u0009\u000B-\u001F\u007F]'), '')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\s*\n\s*(\n\s*)+'), '\n')
        .trim(),
    maximumDedicationLength,
  );
}
