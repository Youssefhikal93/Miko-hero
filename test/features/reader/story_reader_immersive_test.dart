import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';

import '../../support/seeded_device.dart';

/// Verifies hiding the reader's buttons and jumping by page picture.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: <StoryBook>[book(profileId: 'miko', pageCount: 4)],
      activeProfileId: 'miko',
    );
  });

  testWidgets('hiding the buttons keeps the way out and tapping restores', (
    tester,
  ) async {
    await pumpApp(tester, route: '/story/story-1');

    await tester.tap(find.byTooltip('Hide the buttons'));
    await tester.pumpAndSettle();
    expect(find.text('Read to me'), findsNothing);
    expect(find.byTooltip('Close'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('story-prose-tap')));
    await tester.pumpAndSettle();
    expect(find.text('Read to me'), findsOneWidget);
  });

  testWidgets('any key brings hidden buttons back and arrows turn pages', (
    tester,
  ) async {
    await pumpApp(tester, route: '/story/story-1');
    await tester.tap(find.byTooltip('Hide the buttons'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 4'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 4'), findsOneWidget);
  });

  testWidgets('the page picker jumps to the chosen page', (tester) async {
    await pumpApp(tester, route: '/story/story-1');

    await tester.tap(find.byTooltip('Choose a page'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('page-thumbnail-3')));
    await tester.pumpAndSettle();

    expect(find.text('Page 4 of 4'), findsOneWidget);
  });

  testWidgets('a screen reader can choose a page in the picker', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, route: '/story/story-1');
    await tester.tap(find.byTooltip('Choose a page'));
    await tester.pumpAndSettle();

    tester.semantics.tap(find.semantics.byLabel('Page 3 of 4'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('page-thumbnail-2')),
      findsNothing,
    );
    expect(find.text('Page 3 of 4'), findsOneWidget);
    semantics.dispose();
  });
}
