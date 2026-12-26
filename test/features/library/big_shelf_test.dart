import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/library/story_library_page.dart';
import 'package:miko_hero/shared/story_card.dart';

import '../../support/seeded_device.dart';

/// Shelves past eight books: small covers, built only as they scroll in, and
/// the Not read yet / Finished filters.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('compact columns follow width and give way to large type', () {
    expect(compactShelfColumns(335, 1), 3);
    expect(compactShelfColumns(1000, 1), 5);
    expect(compactShelfColumns(335, 1.5), 2);
    expect(compactShelfColumns(1000, 1.5), 4);
    expect(compactShelfColumns(1000, 2), 3);
    expect(compactShelfColumns(335, 2), 2);
  });

  testWidgets('eight books keep the roomy shelf', (tester) async {
    await _seed(8);
    await _pump(tester);
    expect(_cards(), findsNWidgets(8));
    // The parent's family-book action sits in the header, not in the way.
    expect(
      find.byKey(const ValueKey<String>('family-book-action')),
      findsOneWidget,
    );
    expect(
      tester.widget<StoryCard>(_cards().first).variant,
      StoryCardVariant.large,
    );
  });

  testWidgets('20 books: three small covers a row on a 375 px phone', (
    tester,
  ) async {
    await _seed(20);
    await _pump(tester);

    final cards = _cards();
    expect(
      tester.widget<StoryCard>(cards.first).variant,
      StoryCardVariant.compact,
    );
    final first = tester.getRect(cards.at(0));
    final third = tester.getRect(cards.at(2));
    final fourth = tester.getRect(cards.at(3));
    expect(third.top, first.top);
    expect(fourth.top, greaterThan(first.top));
    expect(third.right, lessThanOrEqualTo(375));
    // Title, heart and menu stay on the tile at this width.
    expect(find.text('Book 00'), findsOneWidget);
    expect(find.byTooltip('More story actions').first, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text uses fewer columns without overflowing', (
    tester,
  ) async {
    await _seed(20);
    await _pump(tester, textScale: 2);
    final first = tester.getRect(_cards().at(0));
    final second = tester.getRect(_cards().at(1));
    expect(second.top, first.top);
    // Two columns, not three: each tile is close to half the width.
    expect(first.width, greaterThan(150));
    expect(tester.takeException(), isNull);
  });

  testWidgets('100 books: far-away covers are not built, and scrolling '
      'builds them', (tester) async {
    await _seed(100);
    await _pump(tester);

    expect(_cards().evaluate().length, lessThan(30));
    expect(find.text('Book 99'), findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -60000));
    await tester.pumpAndSettle();
    expect(find.text('Book 99'), findsOneWidget);
    expect(find.text('Book 00'), findsNothing);
    expect(_cards().evaluate().length, lessThan(30));
  });

  testWidgets('a small mixed shelf shows every book under its language', (
    tester,
  ) async {
    await _seed(6, arabicEvery: 3);
    await _pump(tester, textScale: 2);

    expect(find.text('English (4)'), findsOneWidget);
    expect(find.text('See all'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Arabic (2)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a big mixed shelf shows one row per language until See all', (
    tester,
  ) async {
    await _seed(100, arabicEvery: 2);
    await _pump(tester);
    expect(_cards(), findsNWidgets(6));
    expect(find.text('English (50)'), findsOneWidget);
    expect(find.text('Arabic (50)'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('shelf-language-toggle-en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
    expect(find.text('Book 07'), findsOneWidget);
    expect(_cards().evaluate().length, lessThan(30));

    await tester.tap(
      find.byKey(const ValueKey<String>('shelf-language-toggle-en')),
    );
    await tester.pumpAndSettle();
    expect(_cards(), findsNWidgets(6));
  });

  testWidgets('Not read yet and Finished split the shelf by finished ids', (
    tester,
  ) async {
    await _seed(10, finished: <String>['s-1', 's-2']);
    await _pump(tester);

    await tester.tap(
      find.byKey(const ValueKey<String>('shelf-filter-finished')),
    );
    await tester.pumpAndSettle();
    expect(_cards(), findsNWidgets(2));

    await tester.tap(
      find.byKey(const ValueKey<String>('shelf-filter-not-read')),
    );
    await tester.pumpAndSettle();
    expect(_cards(), findsNWidgets(8));
    // Filtering does not change the cover size.
    expect(
      tester.widget<StoryCard>(_cards().first).variant,
      StoryCardVariant.compact,
    );
  });
}

Finder _cards() => find.byType(StoryCard);

Future<void> _pump(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(375, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpApp(tester, route: '/library');
}

/// Seeds [count] books; every [arabicEvery]th one, from the first, is Arabic.
Future<void> _seed(
  int count, {
  List<String> finished = const <String>[],
  int? arabicEvery,
}) {
  return seedDevice(
    profiles: <ChildProfile>[child(finishedStoryIds: finished)],
    stories: <StoryBook>[
      for (var i = 0; i < count; i++)
        book(
          profileId: 'miko',
          id: 's-$i',
          title: 'Book ${i.toString().padLeft(2, '0')}',
          language: arabicEvery != null && i % arabicEvery == 0
              ? AppLanguage.arabic
              : AppLanguage.english,
          createdAt: DateTime.utc(2026, 8, 17, 12).subtract(Duration(hours: i)),
        ),
    ],
    activeProfileId: 'miko',
  );
}
