import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/icon_3d.dart';

/// The calm little card under the last words of a book: what the hero found
/// out, and one question to talk about.
///
/// It scrolls with the prose, so it never covers a word, and it is there every
/// time the book is read. Its headings are in the story's language like the
/// words they introduce, whatever language the app itself is in.
class ReaderLessonCard extends StatelessWidget {
  /// Creates the card for a [lesson] that is not empty.
  const ReaderLessonCard({
    required this.lesson,
    required this.language,
    required this.style,
    required this.bedtime,
    super.key,
  });

  /// The words to show; an empty part is left out.
  final StoryLesson lesson;

  /// Language the book is written in.
  final AppLanguage language;

  /// The child's own prose style, so size and font follow their choice.
  final TextStyle style;

  /// Whether the session's bedtime palette is on.
  final bool bedtime;

  @override
  Widget build(BuildContext context) {
    final text = lookupAppLocalizations(language.locale);
    final theme = Theme.of(context);
    final tint = bedtime ? AppTheme.bedtimeProse : theme.colorScheme.primary;
    final heading = theme.textTheme.titleSmall?.copyWith(
      color: bedtime ? AppTheme.bedtimeProse : null,
      fontWeight: FontWeight.w800,
    );
    Widget part(AppIcon3D icon, String title, String words) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon3D(icon, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Semantics(header: true, child: Text(title, style: heading)),
              const SizedBox(height: 2),
              Text(words, style: style),
            ],
          ),
        ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 14,
          children: <Widget>[
            if (lesson.text.isNotEmpty)
              part(AppIcon3D.lessonKind, text.readerLessonTitle, lesson.text),
            if (lesson.question.isNotEmpty)
              part(
                AppIcon3D.sparkles,
                text.readerLessonQuestion,
                lesson.question,
              ),
          ],
        ),
      ),
    );
  }
}
