import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/app/iam_hero_app.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/seeded_device.dart';

void main() {
  for (final scenario in [
    (size: const Size(375, 812), scale: 1.0, locale: 'en', reduced: false),
    (size: const Size(768, 1024), scale: 1.0, locale: 'en', reduced: false),
    (size: const Size(1440, 900), scale: 1.0, locale: 'en', reduced: false),
    (size: const Size(1440, 900), scale: 2.0, locale: 'ar', reduced: true),
    (size: const Size(812, 375), scale: 2.0, locale: 'ar', reduced: true),
    (size: const Size(375, 812), scale: 2.0, locale: 'en', reduced: true),
  ]) {
    testWidgets('home fits and profile action works at ${scenario.size}, '
        '${scenario.locale}, text scale ${scenario.scale}', (tester) async {
      tester.view.physicalSize = scenario.size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scenario.scale;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: scenario.reduced);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      SharedPreferences.setMockInitialValues({'app_locale': scenario.locale});
      appRouter.go('/');

      await tester.pumpWidget(const ProviderScope(child: IamHeroApp()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final text = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      final profileAction = find.widgetWithText(
        FilledButton,
        text.setUpProfile,
      );
      await tester.ensureVisible(profileAction);
      await tester.tap(profileAction);
      await tester.pumpAndSettle();

      expect(
        appRouter.routeInformationProvider.value.uri.path,
        '/profiles/new',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('home with a family fits at ${scenario.size}, '
        '${scenario.locale}, text scale ${scenario.scale}', (tester) async {
      tester.view.physicalSize = scenario.size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scenario.scale;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: scenario.reduced);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await seedDevice(
        // Long enough that the greeting has to shrink rather than overflow.
        profiles: <ChildProfile>[child(name: 'Maximiliana Alexandra')],
        stories: <StoryBook>[
          book(id: 'story-1', profileId: 'miko'),
          book(id: 'story-2', profileId: 'miko'),
          book(
            id: 'story-3',
            profileId: 'miko',
            reviewStatus: StoryReviewStatus.draft,
          ),
        ],
        activeProfileId: 'miko',
      );
      final repository = await LocalRepository.open();
      await repository.saveLocale(Locale(scenario.locale));
      await pumpApp(tester, route: '/');
      expect(tester.takeException(), isNull);

      for (final tile in <String>[
        'home-hero-switcher',
        'home-keep-reading',
        'home-new-story',
        'home-reading-badges',
        'home-see-all',
        'home-drafts-waiting',
      ]) {
        final finder = find.byKey(ValueKey<String>(tile));
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        expect(finder, findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
