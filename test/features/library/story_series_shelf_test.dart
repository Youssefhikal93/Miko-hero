import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series.dart';
import 'package:miko_hero/shared/app_icons.dart';

import '../../support/seeded_device.dart';

/// A shelf of two volumes of one story and one book that stands alone.
Future<void> _seed() {
  final first = book(
    profileId: 'miko',
    id: 'story-a',
    title: 'The lantern',
    createdAt: DateTime.utc(2026, 1),
  );
  final withLook = StoryBook(
    id: first.id,
    createdAt: first.createdAt,
    content: StoryContent(
      title: first.content.title,
      request: first.content.request,
      pages: first.content.pages,
      lookBook: const StoryLookBook(
        places: <String>['a hilltop village'],
        people: <LookPerson>[
          LookPerson(who: 'Mira the fox', looks: 'orange fur'),
        ],
      ),
    ),
  );
  return seedDevice(
    profiles: <ChildProfile>[child()],
    stories: <StoryBook>[
      book(
        profileId: 'miko',
        id: 'story-c',
        title: 'Alone',
        createdAt: DateTime.utc(2026, 4),
      ),
      book(
        profileId: 'miko',
        id: 'story-b',
        title: 'The kite',
        createdAt: DateTime.utc(2026, 3),
        series: const StorySeries(
          id: 'series-story-a',
          volume: 2,
          previousBookId: 'story-a',
        ),
      ),
      withLook,
    ],
    activeProfileId: 'miko',
    unreadStoryLimit: 0,
  );
}

Future<void> _openOverflowOf(WidgetTester tester, String title) async {
  final tile = find.ancestor(
    of: find.text(title),
    matching: find.byType(InkWell),
  );
  final overflow = find.descendant(
    of: find.ancestor(of: tile.first, matching: find.byType(Material)).first,
    matching: find.byIcon(AppIcons.moreActions),
  );
  await tester.ensureVisible(overflow.first);
  await tester.pumpAndSettle();
  await tester.tap(overflow.first);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a series shows its book numbers and only those', (tester) async {
    await _seed();
    await pumpApp(tester, route: '/library');

    expect(find.text('Book 1'), findsOneWidget);
    expect(find.text('Book 2'), findsOneWidget);
    expect(find.text('Book 3'), findsNothing);
  });

  testWidgets('"More of this story" lists the volumes in order and opens one', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/library');

    await _openOverflowOf(tester, 'The kite');
    await tester.tap(find.text('More of this story'));
    await tester.pumpAndSettle();

    expect(find.text('2 books in this story'), findsOneWidget);
    final first = tester.getTopLeft(
      find.byKey(const ValueKey<String>('series-book-story-a')),
    );
    final second = tester.getTopLeft(
      find.byKey(const ValueKey<String>('series-book-story-b')),
    );
    expect(first.dy, lessThan(second.dy));
    await tester.tap(find.byKey(const ValueKey<String>('series-book-story-a')));
    await tester.pumpAndSettle();
    expect(find.text('The lantern'), findsWidgets);
  });

  testWidgets('a book that stands alone has no series entry', (tester) async {
    await _seed();
    await pumpApp(tester, route: '/library');

    await _openOverflowOf(tester, 'Alone');
    expect(find.text('More of this story'), findsNothing);
    expect(find.text('Continue this story'), findsOneWidget);
  });

  testWidgets('continuing opens the form with a preview the parent can edit', (
    tester,
  ) async {
    await _seed();
    await pumpApp(tester, route: '/library');

    await _openOverflowOf(tester, 'The lantern');
    await tester.tap(find.text('Continue this story'));
    await tester.pumpAndSettle();

    // Volume 3, because volume 2 is already on the shelf.
    expect(find.textContaining('Book 3 after'), findsOneWidget);
    expect(find.text('Mira the fox'), findsOneWidget);
    expect(find.text('a hilltop village'), findsOneWidget);
    final person = find.byKey(const ValueKey<String>('series-person-0'));
    expect(tester.widget<CheckboxListTile>(person).value, isTrue);
    await tester.ensureVisible(person);
    await tester.tap(person);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(person).value, isFalse);
    await tester.tap(person);
    await tester.pumpAndSettle();
    expect(tester.widget<CheckboxListTile>(person).value, isTrue);
  });
}
