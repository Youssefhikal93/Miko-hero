import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// The lesson words a printed book shows, in the book's own language.
///
/// A parent picks a value such as "Patience" in the language of the app, which
/// need not be the language of the book.

/// The value the book is about: one of the suggested values is translated by
/// [text], anything a parent typed is printed as it is.
String pdfMoral(StoryBook story, AppLocalizations text) {
  final moral = story.content.request.moral.trim();
  final wanted = moral.toLowerCase();
  final printed = _suggested(text);
  for (final locale in AppLocalizations.supportedLocales) {
    final known = _suggested(lookupAppLocalizations(locale));
    final index = known.indexWhere((value) => value.toLowerCase() == wanted);
    if (index >= 0) return printed[index];
  }
  return moral;
}

/// What the last sheet says under its heading: what the hero found out and the
/// question to talk about, or the value alone for a book without them.
String pdfClosingWords(StoryBook story, AppLocalizations text) {
  final lesson = story.content.lesson;
  if (lesson == null || lesson.isEmpty) return pdfMoral(story, text);
  return <String>[
    if (lesson.text.isNotEmpty) lesson.text else pdfMoral(story, text),
    if (lesson.question.isNotEmpty) lesson.question,
  ].join('\n\n');
}

List<String> _suggested(AppLocalizations t) => <String>[
  t.kindLesson,
  t.shareLesson,
  t.braveLesson,
  t.patientLesson,
  t.gratefulLesson,
];
