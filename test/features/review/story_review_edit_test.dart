import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/library_store.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/features/reader/reader_spread.dart';

import '../../support/seeded_device.dart';

/// Editing, previewing, and restoring a draft through the real review screens.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const titleField = ValueKey<String>('review-edit-title');
  const pageOneField = ValueKey<String>('review-edit-page-1');
  const edit = ValueKey<String>('review-edit');
  const save = ValueKey<String>('review-save-edit');

  testWidgets('saving an edit shows the words, flags the page, keeps it a '
      'draft', (tester) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');

    await _edit(tester, title: 'The star garden', page: 'Miko woke early.');

    expect(find.text('Miko woke early.'), findsOneWidget);
    expect(find.byKey(const ValueKey('pictures-may-not-fit')), findsOneWidget);
    final state = _state(tester);
    expect(state.draftStories.single.content.title, 'The star garden');
    expect(state.approvedStories.map((story) => story.id), <String>['shelf']);
    expect(state.draftStories.single.revisions, hasLength(1));
  });

  testWidgets(
    'the lesson is shown, corrected, and reaches the last page only',
    (tester) async {
      await _seed(
        lesson: const StoryLesson(text: 'Mika wait.', question: 'When?'),
      );
      await pumpApp(tester, route: '/review/story-1');
      expect(find.text('Mika wait.'), findsOneWidget);

      await _tap(tester, find.byKey(edit));
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('review-edit-lesson'));
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Waiting helps.');
      await _tap(tester, find.byKey(save));
      await tester.pumpAndSettle();

      final draft = _state(tester).draftStories.single;
      expect(
        draft.content.lesson,
        const StoryLesson(text: 'Waiting helps.', question: 'When?'),
      );
      expect(find.byKey(const ValueKey('pictures-may-not-fit')), findsNothing);

      // Let the "saved" message leave the page buttons first.
      await tester.pump(const Duration(seconds: 5));
      appRouter.go('/review/story-1/preview');
      await tester.pumpAndSettle();
      expect(find.text('Waiting helps.'), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('preview-next')));
      await tester.pumpAndSettle();
      expect(find.text('Waiting helps.'), findsOneWidget);
    },
  );

  testWidgets('an empty field is refused and writes nothing', (tester) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');

    await _tap(tester, find.byKey(edit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(titleField), '   ');
    // No settling in between: a focused field scrolls itself back into view.
    await tester.ensureVisible(find.byKey(save));
    await tester.tap(find.byKey(save));
    await tester.pumpAndSettle();

    expect(find.byKey(titleField), findsOneWidget);
    expect(find.text('This cannot be empty.'), findsOneWidget);
    expect(_state(tester).draftStories.single.revisions, isEmpty);
  });

  testWidgets('discarding drops what was typed', (tester) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');

    await _tap(tester, find.byKey(edit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(pageOneField), 'Something else.');
    final discard = find.byKey(const ValueKey('review-discard-edit'));
    await tester.ensureVisible(discard);
    await tester.tap(discard);
    await tester.pumpAndSettle();

    expect(find.byKey(pageOneField), findsNothing);
    expect(find.text('Miko woke up.'), findsOneWidget);
  });

  testWidgets('a refused write keeps the fields open and the draft as it '
      'was', (tester) async {
    await _seed();
    await pumpApp(
      tester,
      route: '/review/story-1',
      overrides: <Override>[
        libraryStoreProvider.overrideWith((ref) async => _RefusingStore()),
      ],
    );

    await _edit(tester, title: 'Lost', page: 'Lost words.', settle: false);

    expect(find.byKey(titleField), findsOneWidget);
    expect(_state(tester).draftStories.single.content.title, 'The moon garden');
    expect(_state(tester).draftStories.single.revisions, isEmpty);
  });

  testWidgets('restoring an earlier version brings back words and clears the '
      'flag', (tester) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');
    await _edit(tester, title: 'The star garden', page: 'Miko woke early.');

    await _tap(tester, find.byKey(const ValueKey('review-versions')));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('review-restore-0')));
    await tester.pumpAndSettle();

    final draft = _state(tester).draftStories.single;
    expect(draft.content.title, 'The moon garden');
    expect(draft.content.pages.first.text, 'Miko woke up.');
    expect(find.byKey(const ValueKey('pictures-may-not-fit')), findsNothing);
    expect(draft.revisions.first.title, 'The star garden');
  });

  testWidgets('edits and history are still there after a restart', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');
    await _edit(tester, title: 'The star garden', page: 'Miko woke early.');

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, route: '/review/story-1');

    expect(find.text('Miko woke early.'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('review-versions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('review-version-0')), findsOneWidget);
  });

  testWidgets('approving after a restore approves the version showing', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');
    await _edit(tester, title: 'The star garden', page: 'Miko woke early.');
    await _tap(tester, find.byKey(const ValueKey('review-versions')));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('review-restore-0')));
    await tester.pumpAndSettle();

    await _tap(tester, find.byIcon(Icons.verified_rounded));
    await tester.pumpAndSettle();

    final state = _state(tester);
    final approved = state.approvedStories.firstWhere(
      (story) => story.id == 'story-1',
    );
    expect(approved.content.title, 'The moon garden');
    expect(approved.content.pages.first.text, 'Miko woke up.');
    expect(approved.revisions, isEmpty);
    expect(state.draftStories, isEmpty);
  });

  testWidgets('the preview draws the reader spread and counts as nothing', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1/preview');

    expect(find.byType(ReaderSpread), findsOneWidget);
    expect(find.byKey(const ValueKey('preview-banner')), findsOneWidget);
    expect(find.text('Miko woke up.'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('preview-next')));
    await tester.pumpAndSettle();
    expect(find.text('The garden glowed.'), findsOneWidget);

    final profile = _state(tester).profileById('miko')!;
    expect(profile.bookmarks, isEmpty);
    expect(profile.finishedStoryIds, isEmpty);
    expect(
      _state(tester).draftStories.single.reviewStatus,
      StoryReviewStatus.draft,
    );
  });

  testWidgets('an earlier version previews without becoming current', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/review/story-1');
    await _edit(tester, title: 'The star garden', page: 'Miko woke early.');

    appRouter.go('/review/story-1/preview?revision=0');
    await tester.pumpAndSettle();

    expect(find.text('Miko woke up.'), findsWidgets);
    expect(_state(tester).draftStories.single.content.title, 'The star garden');
  });

  testWidgets('an approved story is not previewable from the review route', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/review/shelf/preview');

    expect(find.byType(ReaderSpread), findsNothing);
  });

  testWidgets('Arabic fields are written right to left', (tester) async {
    await _seed(language: AppLanguage.arabic);
    await pumpApp(tester, route: '/review/story-1');

    await _tap(tester, find.byKey(edit));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(pageOneField),
        matching: find.byType(TextField),
      ),
    );
    expect(field.textDirection, TextDirection.rtl);
  });

  testWidgets('works at 375 px wide and text scale 2', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _seed();
    await pumpApp(tester, route: '/review/story-1');

    await _tap(tester, find.byKey(edit));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

/// A device holding one draft of the child's and one approved book.
Future<void> _seed({
  AppLanguage language = AppLanguage.english,
  StoryLesson? lesson,
}) {
  final prose = language == AppLanguage.arabic
      ? 'استيقظت ميكو.'
      : 'Miko woke up.';
  return seedDevice(
    profiles: <ChildProfile>[child()],
    stories: <StoryBook>[
      book(
        profileId: 'miko',
        language: language,
        reviewStatus: StoryReviewStatus.draft,
        lesson: lesson,
        pages: <StoryPage>[
          storyPage(1, prose),
          storyPage(2, 'The garden glowed.', scene: 'singing stars'),
        ],
      ),
      book(
        profileId: 'miko',
        id: 'shelf',
        title: 'Already approved',
        createdAt: DateTime.utc(2026, 7, 1),
      ),
    ],
    activeProfileId: 'miko',
  );
}

/// Opens the fields, types a new title and first page, and saves.
Future<void> _edit(
  WidgetTester tester, {
  required String title,
  required String page,
  bool settle = true,
}) async {
  await _tap(tester, find.byKey(const ValueKey('review-edit')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('review-edit-title')),
    title,
  );
  await tester.enterText(
    find.byKey(const ValueKey('review-edit-page-1')),
    page,
  );
  final save = find.byKey(const ValueKey('review-save-edit'));
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pumpAndSettle();
}

/// Scrolls [target] into view, then taps it and settles.
Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// The snapshot the running app currently holds.
AppState _state(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  );
  return container.read(appControllerProvider).requireValue;
}

/// A store that refuses every write, as a full disk would.
class _RefusingStore implements LibraryStore {
  @override
  Future<void> saveStories(List<StoryBook> stories) =>
      throw Exception('The device refused the write.');

  @override
  Future<void> saveLocale(Locale locale) async {}

  @override
  Future<void> saveProfiles(profiles) async {}

  @override
  Future<void> saveFamilyMembers(members) async {}

  @override
  Future<void> saveActiveProfileId(String profileId) async {}

  @override
  Future<void> saveUnreadStoryLimit(int limit) async {}

  @override
  Future<void> replaceState(AppState restoredState) async {}

  @override
  Future<void> clearAll() async {}
}
