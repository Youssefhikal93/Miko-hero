/// What a child takes from one book, in the story's own language.
///
/// The prose never states the lesson, so the reader shows these few words
/// after it. The Worker writes them, a parent can correct or clear them while
/// the book is a draft, and a book without them simply shows nothing. The
/// bounds are wider than those in `cloud/lesson.mjs`, because the hero's name
/// takes the place of the shorter `HERO` afterwards.
class StoryLesson {
  /// Creates a lesson from values that already respect the bounds.
  const StoryLesson({this.text = '', this.question = ''});

  /// A lesson from what a parent typed; [isEmpty] when both fields are blank.
  ///
  /// Throws a [FormatException] for a text over its bound.
  factory StoryLesson.typed({required String text, required String question}) {
    final lesson = StoryLesson(text: text.trim(), question: question.trim());
    if (lesson.text.length > maximumTextLength ||
        lesson.question.length > maximumQuestionLength) {
      throw const FormatException('Malformed story lesson.');
    }
    return lesson;
  }

  /// Reads a stored or received lesson; null for anything unusable.
  ///
  /// Never worth failing a book over, so a bad part is left out on its own.
  static StoryLesson? tryParse(Object? json) {
    if (json is! Map) return null;
    String part(Object? value, int most) =>
        value is String && value.trim().length <= most ? value.trim() : '';
    final lesson = StoryLesson(
      text: part(json['text'], maximumTextLength),
      question: part(json['question'], maximumQuestionLength),
    );
    return lesson.isEmpty ? null : lesson;
  }

  /// Most characters in the lesson.
  static const int maximumTextLength = 320;

  /// Most characters in the question.
  static const int maximumQuestionLength = 280;

  /// One warm sentence about what the hero found out; may be empty.
  final String text;

  /// One question for the family to talk about; may be empty.
  final String question;

  /// Whether there is nothing to show.
  bool get isEmpty => text.isEmpty && question.isEmpty;

  /// The same words with [change] applied to each part.
  StoryLesson map(String Function(String) change) =>
      StoryLesson(text: change(text), question: change(question));

  /// Converts the lesson to JSON for storage.
  Map<String, Object> toJson() => <String, Object>{
    if (text.isNotEmpty) 'text': text,
    if (question.isNotEmpty) 'question': question,
  };

  @override
  bool operator ==(Object other) =>
      other is StoryLesson && other.text == text && other.question == question;

  @override
  int get hashCode => Object.hash(text, question);
}
