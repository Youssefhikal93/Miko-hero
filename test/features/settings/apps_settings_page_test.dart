import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_downloads.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/core/models/child_profile.dart';

import '../../support/seeded_device.dart';

/// Settings > Apps: the right file for the right device, in every language.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Settings leads to the Apps page on the website', (tester) async {
    await _pump(tester, route: '/settings');
    final row = find.byKey(const ValueKey<String>('settings-group-apps'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(_card('android'), findsOneWidget);
    expect(_card('iphone'), findsOneWidget);
    expect(
      find.textContaining('compare the version numbers'),
      findsNothing,
      reason: 'the website always runs the newest version',
    );
  });

  testWidgets('the PC edition offers no app that would replace it', (
    tester,
  ) async {
    await _pump(tester, route: '/settings', isCloud: false);
    expect(
      find.byKey(const ValueKey<String>('settings-group-apps')),
      findsNothing,
    );
  });

  for (final (platform, first, second) in <(TargetPlatform, String, String)>[
    (TargetPlatform.android, 'android', 'iphone'),
    (TargetPlatform.iOS, 'iphone', 'android'),
    (TargetPlatform.windows, 'android', 'iphone'),
  ]) {
    testWidgets('${platform.name} sees $first first', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await _pump(tester);
        expect(
          tester.getTopLeft(_card(first)).dy,
          lessThan(tester.getTopLeft(_card(second)).dy),
        );
        final mine = platform != TargetPlatform.windows;
        expect(
          find.byKey(ValueKey<String>('apps-this-device-$first')),
          mine ? findsOneWidget : findsNothing,
        );
        expect(
          find.byKey(ValueKey<String>('apps-this-device-$second')),
          findsNothing,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('each button opens the newest release of its own app', (
    tester,
  ) async {
    final opened = <Uri>[];
    await _pump(tester, opened: opened);
    await _tapDownload(tester, 'android');
    await _tapDownload(tester, 'iphone');

    const latest =
        'https://github.com/Youssefhikal93/Miko-hero/releases/latest/download';
    expect(opened.map((link) => '$link'), <String>[
      '$latest/iam-hero.apk',
      '$latest/iam-hero.ipa',
    ]);
  });

  testWidgets('a link that cannot open is named instead', (tester) async {
    await _pump(tester, opens: false);
    await _tapDownload(tester, 'android');
    expect(find.textContaining('$androidAppLink'), findsOneWidget);
  });

  testWidgets('an app says how to find an update and its version', (
    tester,
  ) async {
    await _pump(tester, isApp: true);
    expect(find.textContaining('compare the version numbers'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('apps-version')), findsOneWidget);
  });

  for (final language in <String>['en', 'ar', 'sv', 'so']) {
    testWidgets('fits 375 px at text scale 2 in $language', (tester) async {
      await _pump(
        tester,
        locale: Locale(language),
        size: const Size(375, 800),
        scale: 2,
        isApp: true,
      );
      expect(tester.takeException(), isNull);
      expect(
        Directionality.of(tester.element(_card('android'))),
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
    });
  }
}

Finder _card(String id) => find.byKey(ValueKey<String>('apps-card-$id'));

Future<void> _tapDownload(WidgetTester tester, String id) async {
  final button = find.byKey(ValueKey<String>('apps-download-$id'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _pump(
  WidgetTester tester, {
  String route = '/settings/apps',
  bool isCloud = true,
  bool isApp = false,
  bool opens = true,
  List<Uri>? opened,
  Locale? locale,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  await seedDevice(
    profiles: <ChildProfile>[child()],
    activeProfileId: 'miko',
    locale: locale,
  );
  await tester.binding.setSurfaceSize(size);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.binding.setSurfaceSize(null);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await pumpApp(
    tester,
    route: route,
    overrides: [
      cloudEditionProvider.overrideWithValue(isCloud),
      nativeCloudProvider.overrideWithValue(isApp),
      linkOpenerProvider.overrideWithValue((link) async {
        opened?.add(link);
        return opens;
      }),
    ],
  );
}
