import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_revision.dart';

import '../../support/seeded_device.dart';

/// The draft's edit history as pure model behaviour.
void main() {
  final first = DateTime.utc(2026, 9, 1, 8);
  final second = DateTime.utc(2026, 9, 1, 9);

  StoryBook draft() => book(
    profileId: 'miko',
    reviewStatus: StoryReviewStatus.draft,
    pages: <StoryPage>[storyPage(1, 'One.'), storyPage(2, 'Two.')],
  );

  test('an edit keeps the old version and flags only changed pages', () {
    final edited = draft().withEditedText(
      title: 'The star garden',
      pageTexts: <String>['One.', 'Two, changed.'],
      now: first,
    );

    expect(edited.content.title, 'The star garden');
    expect(edited.reviewStatus, StoryReviewStatus.draft);
    expect(edited.content.pages.map((page) => page.pictureMayNotFit), <bool>[
      false,
      true,
    ]);
    expect(edited.revisions, hasLength(1));
    expect(edited.revisions.single.title, 'The moon garden');
    expect(edited.revisions.single.pages.last.text, 'Two.');
    expect(edited.content.pages.last.sceneDescription, 'a glowing garden');
  });

  test('saving nothing new adds no version', () {
    final same = draft();
    final result = same.withEditedText(
      title: ' The moon garden ',
      pageTexts: <String>['One.', ' Two. '],
      now: first,
    );
    expect(identical(result, same), isTrue);
  });

  test('empty, long, or miscounted input is refused before any change', () {
    for (final bad in <List<String>>[
      <String>['One.', '  '],
      <String>['One.'],
      <String>['One.', 'x' * (maximumStoryPageTextLength + 1)],
    ]) {
      expect(
        () => draft().withEditedText(title: 'T', pageTexts: bad, now: first),
        throwsFormatException,
      );
    }
    expect(
      () => draft().withEditedText(
        title: '',
        pageTexts: <String>['a', 'b'],
        now: first,
      ),
      throwsFormatException,
    );
  });

  test('restoring brings back words and flags, and can be undone', () {
    final edited = draft().withEditedText(
      title: 'New',
      pageTexts: <String>['One!', 'Two!'],
      now: first,
    );
    final restored = edited.withRestoredRevision(0, now: second);

    expect(restored.content.title, 'The moon garden');
    expect(restored.content.pages.map((page) => page.text), <String>[
      'One.',
      'Two.',
    ]);
    expect(restored.content.pages.any((page) => page.pictureMayNotFit), false);
    expect(restored.revisions.first.title, 'New');
    final undone = restored.withRestoredRevision(0, now: second);
    expect(undone.content.title, 'New');
  });

  test('only the newest ten versions are kept', () {
    var story = draft();
    for (var edit = 0; edit < 14; edit++) {
      story = story.withEditedText(
        title: 'Title $edit',
        pageTexts: <String>['One $edit', 'Two $edit'],
        now: first,
      );
    }
    expect(story.revisions, hasLength(maximumStoryRevisions));
    expect(story.revisions.first.title, 'Title 12');
  });

  test('approval drops the earlier versions but keeps the chosen words', () {
    final restored = draft()
        .withEditedText(
          title: 'New',
          pageTexts: <String>['One!', 'Two!'],
          now: first,
        )
        .withRestoredRevision(0, now: second);
    final approved = restored.withReviewStatus(StoryReviewStatus.approved);

    expect(approved.revisions, isEmpty);
    expect(approved.content.title, 'The moon garden');
    expect(approved.toJson().containsKey('revisions'), isFalse);
  });

  test('history and flags survive storage, and old books still load', () {
    final edited = draft().withEditedText(
      title: 'New',
      pageTexts: <String>['One!', 'Two.'],
      now: first,
    );
    final decoded = StoryBook.fromJson(
      Map<String, Object?>.from(edited.toJson()),
    );
    expect(decoded.revisions.single.pages.first.text, 'One.');
    expect(decoded.content.pages.first.pictureMayNotFit, isTrue);

    final legacy = Map<String, Object?>.from(draft().toJson());
    expect(StoryBook.fromJson(legacy).revisions, isEmpty);
  });

  test('a lesson can be corrected alone, cleared, and brought back', () {
    const lesson = StoryLesson(text: 'Waiting helps.', question: 'When?');
    const better = StoryLesson(text: 'Waiting together helps.');
    StoryBook edit(StoryBook story, StoryLesson? lesson) =>
        story.withEditedText(
          title: story.content.title,
          pageTexts: <String>[for (final p in story.content.pages) p.text],
          lesson: lesson,
          now: first,
        );
    final start = edit(draft(), lesson);
    expect(start.content.lesson, lesson);
    // Words changed elsewhere, or nothing changed, leave it alone.
    expect(identical(edit(start, null), start), isTrue);
    expect(identical(edit(start, lesson), start), isTrue);
    expect(identical(edit(draft(), const StoryLesson()), draft()), isFalse);
    expect(edit(draft(), const StoryLesson()).revisions, isEmpty);

    final changed = edit(start, better);
    expect(changed.content.lesson, better);
    expect(changed.content.pages.any((p) => p.pictureMayNotFit), isFalse);
    final cleared = edit(changed, const StoryLesson());
    expect(cleared.content.lesson, isNull);
    expect(cleared.toJson()['content'], isNot(contains('lesson')));

    final stored = StoryBook.fromJson(
      Map<String, Object?>.from(cleared.toJson()),
    );
    expect(stored.viewingRevision(0).content.lesson, better);
    final restored = stored.withRestoredRevision(1, now: second);
    expect(restored.content.lesson, lesson);
    expect(restored.withRestoredRevision(0, now: second).content.lesson, null);
    expect(
      () => StoryLesson.typed(text: 'x' * 241, question: ''),
      throwsFormatException,
    );
  });

  test('a preview of an earlier version leaves the draft a draft', () {
    final edited = draft().withEditedText(
      title: 'New',
      pageTexts: <String>['One!', 'Two!'],
      now: first,
    );
    final shown = edited.viewingRevision(0);
    expect(shown.content.title, 'The moon garden');
    expect(shown.reviewStatus, StoryReviewStatus.draft);
    expect(edited.content.title, 'New');
  });
}
