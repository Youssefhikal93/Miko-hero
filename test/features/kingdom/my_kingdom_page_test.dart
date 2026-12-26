import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/kingdom/kingdom_decorations.dart';
import 'package:miko_hero/features/kingdom/kingdom_style_card.dart';
import 'package:miko_hero/shared/icon_3d.dart';

import '../../support/seeded_device.dart';

/// Verifies that each child keeps their own look, and that a theme is the
/// whole app's rather than one page's.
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

  testWidgets('choosing a theme repaints the app and brings its accent', (
    tester,
  ) async {
    await pumpApp(tester, route: '/kingdom');

    expect(_surfaces(tester).night, AppTheme.night);

    await _choose(tester, 'backdrop-ocean');
    expect(find.text('Kingdom style saved for Miko'), findsOneWidget);
    expect(_selected(tester, 'backdrop-ocean'), isTrue);
    expect(_surfaces(tester).night, AppSurfaces.ocean.night);
    expect(_theme(tester).scaffoldBackgroundColor, AppSurfaces.ocean.night);
    expect(_theme(tester).colorScheme.primary, AppSurfaces.ocean.accent);

    final stored = await (await LocalRepository.open()).readState();
    final miko = stored.profileById('miko')!;
    expect(miko.kingdomTheme.backdrop, KingdomBackdrop.ocean);
    expect(miko.themeColorValue, AppSurfaces.ocean.accent.toARGB32());
  });

  testWidgets('choosing a symbol saves it and draws it beside the hero', (
    tester,
  ) async {
    await pumpApp(tester, route: '/kingdom');

    await _choose(tester, 'symbol-rocket');

    expect(_selected(tester, 'symbol-rocket'), isTrue);
    expect(_selected(tester, 'symbol-star'), isFalse);
    // Once in the picker and once on the hero's banner.
    expect(_drawn(tester, kingdomSymbolIcon(KingdomSymbol.rocket)), 2);
  });

  testWidgets('a theme still to win says what it takes and is not applied', (
    tester,
  ) async {
    await pumpApp(tester, route: '/kingdom');

    expect(find.text('3 more stories'), findsOneWidget);
    await _choose(tester, 'backdrop-snow');

    expect(find.text('Read 3 more stories to win Snow'), findsOneWidget);
    expect(_selected(tester, 'backdrop-snow'), isFalse);
    final stored = await (await LocalRepository.open()).readState();
    expect(
      stored.profileById('miko')!.kingdomTheme.backdrop,
      KingdomBackdrop.nightSky,
    );
  });

  testWidgets('a won theme can be chosen and is never taken away', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[
        child()
            .withFinishedStory('one')
            .withFinishedStory('two')
            .withFinishedStory('three'),
        // Already uses a prize, though fewer stories are left on the device.
        child(
          id: 'abbas',
          name: 'Abbas',
          gender: ChildGender.boy,
        ).withKingdomTheme(
          const KingdomTheme(backdrop: KingdomBackdrop.jungle),
        ),
      ],
      activeProfileId: 'miko',
    );
    await pumpApp(tester, route: '/kingdom');

    await _choose(tester, 'backdrop-snow');
    expect(_selected(tester, 'backdrop-snow'), isTrue);
    expect(_surfaces(tester).night, AppSurfaces.snow.night);

    await _switchHero(tester, 'abbas');
    expect(_selected(tester, 'backdrop-jungle'), isTrue);
    expect(_surfaces(tester).night, AppSurfaces.jungle.night);
  });

  testWidgets('the castle and photo frame are no longer offered', (
    tester,
  ) async {
    await pumpApp(tester, route: '/kingdom');

    for (final style in CastleStyle.values) {
      expect(
        find.byKey(ValueKey<String>('castle-${style.name}')),
        findsNothing,
      );
    }
    for (final frame in AvatarFrameStyle.values) {
      expect(find.byKey(ValueKey<String>('frame-${frame.name}')), findsNothing);
    }
  });

  testWidgets('a second hero keeps a look of their own', (tester) async {
    await pumpApp(tester, route: '/kingdom');

    await _choose(tester, 'backdrop-meadow');
    await _choose(tester, 'symbol-football');

    await _switchHero(tester, 'abbas');
    expect(_selected(tester, 'backdrop-nightSky'), isTrue);
    expect(_selected(tester, 'symbol-star'), isTrue);
    expect(_surfaces(tester).night, AppTheme.night);

    await _choose(tester, 'backdrop-sunset');
    expect(find.text('Kingdom style saved for Abbas'), findsOneWidget);

    await _switchHero(tester, 'miko');
    expect(_selected(tester, 'backdrop-meadow'), isTrue);
    expect(_selected(tester, 'symbol-football'), isTrue);
    expect(_surfaces(tester).night, AppSurfaces.meadow.night);
  });
}

/// Selects one choice and waits for its persisted rebuild.
Future<void> _choose(WidgetTester tester, String choiceKey) async {
  final choice = find.byKey(ValueKey<String>(choiceKey));
  await tester.ensureVisible(choice);
  await tester.pumpAndSettle();
  await tester.tap(choice, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Activates another hero from the kingdom profile switcher.
Future<void> _switchHero(WidgetTester tester, String profileId) async {
  final chooser = find.byKey(ValueKey<String>('kingdom-profile-$profileId'));
  await tester.ensureVisible(chooser);
  await tester.pumpAndSettle();
  await tester.tap(chooser, warnIfMissed: false);
  await tester.pumpAndSettle();
}

/// Reports whether one choice currently shows as the saved one.
bool _selected(WidgetTester tester, String choiceKey) {
  return tester
      .widget<KingdomChoice>(find.byKey(ValueKey<String>(choiceKey)))
      .selected;
}

/// The theme the page is really drawn in.
ThemeData _theme(WidgetTester tester) {
  return Theme.of(tester.element(find.byType(KingdomStyleCard)));
}

/// The surfaces the active child's theme resolved to.
AppSurfaces _surfaces(WidgetTester tester) {
  return AppSurfaces.of(tester.element(find.byType(KingdomStyleCard)));
}

/// How many times one 3D picture is on screen.
int _drawn(WidgetTester tester, AppIcon3D icon) {
  return tester
      .widgetList<Icon3D>(find.byType(Icon3D))
      .where((widget) => widget.icon == icon)
      .length;
}
