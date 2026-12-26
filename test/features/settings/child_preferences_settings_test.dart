import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_reading_settings.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/settings/story_preferences_card.dart';

import '../../support/seeded_device.dart';

/// Story preferences and reading comfort are parent choices, made in Settings
/// for one child at a time, and My Kingdom no longer carries them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await seedDevice(
      profiles: <ChildProfile>[
        child(),
        child(id: 'abbas', name: 'Abbas', gender: ChildGender.boy),
      ],
      activeProfileId: 'miko',
    );
  });

  testWidgets('My Kingdom holds only what a child chooses', (tester) async {
    await _pump(tester, '/kingdom');

    expect(find.byType(StoryPreferencesCard), findsNothing);
    expect(find.text('Story preferences and safety'), findsNothing);
    expect(find.text('Reading comfort'), findsNothing);
    expect(find.text('Edit story preferences'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Safety edits the chosen child and offers the other child', (
    tester,
  ) async {
    await _pump(tester, '/settings/safety');

    expect(find.byType(StoryPreferencesCard), findsOneWidget);
    expect(find.text('Story preferences and safety'), findsOneWidget);
    expect(
      tester
          .widget<StoryPreferencesCard>(find.byType(StoryPreferencesCard))
          .profile
          .id,
      'miko',
      reason: 'it starts on the child who is active in the app',
    );

    await tester.tap(find.byKey(const ValueKey<String>('safety-child-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('safety-child-abbas')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<StoryPreferencesCard>(find.byType(StoryPreferencesCard))
          .profile
          .id,
      'abbas',
    );
  });

  testWidgets('Reading saves the text size of the chosen child only', (
    tester,
  ) async {
    await _pump(tester, '/settings/reading');
    expect(find.text('Reading comfort'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('reading-child-picker')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('reading-child-abbas')));
    await tester.pumpAndSettle();
    final chip = find.byKey(
      const ValueKey<String>('reader-text-size-abbas-large'),
    );
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    final stored = await (await LocalRepository.open()).readState();
    expect(
      stored.profileById('abbas')!.readingSettings.textSize,
      ReaderTextSize.large,
    );
    expect(
      stored.profileById('miko')!.readingSettings.textSize,
      ReaderTextSize.medium,
    );
  });

  testWidgets('one child is shown directly, without a picker', (tester) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      activeProfileId: 'miko',
    );
    await _pump(tester, '/settings/reading');

    expect(
      find.byKey(const ValueKey<String>('reading-child-picker')),
      findsNothing,
    );
    expect(find.text('Reading comfort'), findsOneWidget);
  });

  testWidgets('both pages fit 375 px at text scale 2', (tester) async {
    for (final route in <String>['/settings/safety', '/settings/reading']) {
      await _pump(tester, route, size: const Size(375, 800), scale: 2);
      expect(tester.takeException(), isNull, reason: route);
    }
  });
}

/// Opens [route] over a device whose cloud edition flag is off.
Future<void> _pump(
  WidgetTester tester,
  String route, {
  Size size = const Size(1280, 900),
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(size);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.binding.setSurfaceSize(null);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await pumpApp(
    tester,
    route: route,
    overrides: [cloudEditionProvider.overrideWithValue(false)],
  );
}
