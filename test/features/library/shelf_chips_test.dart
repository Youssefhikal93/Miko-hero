import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/shared/accent_choice_chip.dart';

import '../../support/seeded_device.dart';

/// Verifies that the shelf's chips and its title search are really wired up.
///
/// Everything runs through the real library UI over real preference storage,
/// with only the platform image cache and the pairing store replaced. What
/// each chip and each search *decides* is asserted without a widget in
/// `shelf_view_test.dart`; these tests prove the taps reach that decision and
/// that its answer reaches the mosaic.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the shelf opens on the first child and names where it lives', (
    tester,
  ) async {
    await _storeFamily();
    await pumpApp(tester, route: '/library');

    expect(find.text('The shelf'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Stored only on this device'),
      200,
    );
    expect(find.text('Stored only on this device'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('The moon garden'), -200);
    expect(find.text('The moon garden'), findsOneWidget);
    expect(find.text('The lantern path'), findsOneWidget);
    expect(find.text('Two kites over the harbour'), findsNothing);
  });

  testWidgets('the child pill opens a list that swaps the shelf', (
    tester,
  ) async {
    await _storeFamily();
    await pumpApp(tester, route: '/library');

    expect(find.text('Miko hero'), findsOneWidget);
    expect(find.text('Abbas hero'), findsNothing);
    await _chooseChild(tester, 'abbas');

    expect(find.text('Two kites over the harbour'), findsOneWidget);
    expect(find.text('The moon garden'), findsNothing);
    expect(find.text('The lantern path'), findsNothing);

    await _chooseChild(tester, 'miko');

    expect(find.text('The moon garden'), findsOneWidget);
    expect(find.text('Two kites over the harbour'), findsNothing);
  });

  testWidgets('an only child gets a pill with nothing to open', (tester) async {
    await seedDevice(profiles: <ChildProfile>[child()]);
    await pumpApp(tester, route: '/library');

    expect(find.text('Miko hero'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('shelf-child-picker')),
      findsNothing,
    );
  });

  testWidgets('a filter chip narrows the shelf and All brings it back', (
    tester,
  ) async {
    await _storeFamily();
    await pumpApp(tester, route: '/library');

    expect(find.text('All 2'), findsOneWidget);
    await tester.tap(_chip('Bedtime'));
    await tester.pumpAndSettle();

    expect(find.text('The moon garden'), findsOneWidget);
    expect(find.text('The lantern path'), findsNothing);

    await tester.tap(_chip('All 2'));
    await tester.pumpAndSettle();

    expect(find.text('The lantern path'), findsOneWidget);
  });

  testWidgets('the search field narrows the shelf and its All count', (
    tester,
  ) async {
    await _storeFamily();
    await pumpApp(tester, route: '/library');

    final toggle = find.byKey(const ValueKey<String>('shelf-search-toggle'));
    expect(find.byKey(const ValueKey<String>('shelf-search')), findsNothing);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('shelf-search')),
      'lantern',
    );
    await tester.pumpAndSettle();

    expect(find.text('The lantern path'), findsOneWidget);
    expect(find.text('The moon garden'), findsNothing);
    expect(find.text('All 1'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('shelf-search')),
      'nothing here',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No title on this shelf matches that search.'),
      findsOneWidget,
    );

    // Closing the search brings every book back rather than hiding a filter.
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.text('All 2'), findsOneWidget);
    expect(find.text('The moon garden'), findsOneWidget);
  });
}

/// Opens the child pill and picks the profile [id] from its list.
Future<void> _chooseChild(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(const ValueKey<String>('shelf-child-picker')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey<String>('shelf-child-$id')));
  await tester.pumpAndSettle();
}

/// Finds the filter chip that says [label], the way a parent picks one.
Finder _chip(String label) {
  return find.widgetWithText(AccentChoiceChip, label);
}

/// Stores two children whose shelves must stay apart.
///
/// Every book carries the same prose, so the title search has something it
/// must deliberately refuse to match on.
Future<void> _storeFamily() {
  return seedDevice(
    profiles: <ChildProfile>[
      child(),
      child(id: 'abbas', name: 'Abbas', gender: ChildGender.boy),
    ],
    stories: <StoryBook>[
      _story(
        id: 'story-1',
        profileId: 'miko',
        title: 'The moon garden',
        collections: const <String>['Bedtime'],
      ),
      _story(
        id: 'story-2',
        profileId: 'miko',
        title: 'The lantern path',
        isFavorite: true,
      ),
      _story(
        id: 'story-3',
        profileId: 'abbas',
        title: 'Two kites over the harbour',
      ),
    ],
    activeProfileId: 'miko',
  );
}

/// Builds one stored approved book owned by [profileId].
StoryBook _story({
  required String id,
  required String profileId,
  required String title,
  bool isFavorite = false,
  List<String> collections = const <String>[],
}) {
  return book(
    id: id,
    profileId: profileId,
    title: title,
    heroName: 'Hero',
    isFavorite: isFavorite,
    collections: collections,
    pages: <StoryPage>[storyPage(1, 'The garden glowed.')],
  );
}
