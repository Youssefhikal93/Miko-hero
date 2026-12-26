import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/core/backup/backup_bundle_codec.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/generation/cloud_access.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/storage/cloud_password_storage.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';
import 'package:miko_hero/features/settings/backup_controller.dart';
import 'package:miko_hero/features/settings/cloud_access_controller.dart';
import 'package:miko_hero/features/settings/parent_access_controller.dart';
import 'package:miko_hero/features/settings/settings_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_bridge_http_client.dart';
import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

const _right = 'made-up-family-password';

/// The family password of an Android or iPhone app: entered once by a parent,
/// kept on that device only, and asked for kindly when a story needs it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Settings', () {
    testWidgets('only an app has the row', (tester) async {
      await _pump(tester, _Device(isApp: false), '/settings');
      expect(_key('settings-group-cloud-password'), findsNothing);
    });

    testWidgets('the row says what this device has', (tester) async {
      await _pump(tester, _Device(), '/settings');
      expect(_key('settings-group-cloud-password'), findsOneWidget);
      expect(find.text('Not entered yet'), findsOneWidget);
    });

    testWidgets('a wrong password is explained and not kept', (tester) async {
      final device = _Device();
      await _pump(tester, device, '/settings/cloud');
      await _type(tester, 'not-the-password');

      expect(find.textContaining('was not accepted'), findsOneWidget);
      expect(device.storage.value, isNull);
    });

    testWidgets('no answer is not called a wrong password', (tester) async {
      final device = _Device(isOnline: false);
      await _pump(tester, device, '/settings/cloud');
      await _type(tester, _right);

      expect(find.textContaining('did not answer'), findsOneWidget);
      expect(device.storage.value, isNull);
    });

    testWidgets('the right one is kept, then removed again', (tester) async {
      final device = _Device();
      await _pump(tester, device, '/settings/cloud');
      await _type(tester, ' $_right ');

      expect(device.storage.value, _right);
      expect(find.text('Entered on this device'), findsOneWidget);
      expect(find.text(_right), findsNothing);
      expect(device.http.requests.map((r) => r.url.path), <String>[
        '/version.json',
      ]);

      await _tap(tester, 'cloud-password-forget');
      expect(device.storage.value, isNull);
      expect(find.text('Not entered yet'), findsOneWidget);
    });

    testWidgets('a build without an address says so', (tester) async {
      await _pump(tester, _Device(address: null), '/settings/cloud');
      expect(find.text('This app cannot make stories'), findsOneWidget);
      expect(_key('cloud-password'), findsNothing);
    });

    testWidgets('the parent PIN guards the page', (tester) async {
      final device = _Device();
      await _pump(tester, device, '/settings/cloud', isLocked: true);
      expect(_key('cloud-password').hitTestable(), findsNothing);
      expect(find.text('Parent area locked'), findsOneWidget);
    });

    for (final language in <String>['en', 'ar', 'sv', 'so']) {
      testWidgets('fits 375 px at text scale 2 in $language', (tester) async {
        for (final route in <String>['/settings/cloud', '/generation']) {
          await _pump(
            tester,
            _Device(),
            route,
            locale: Locale(language),
            size: const Size(375, 800),
            scale: 2,
          );
          expect(tester.takeException(), isNull, reason: route);
        }
        await _tap(tester, 'cloud-access-enter');
        expect(_key('cloud-access-dialog'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('on the way to a story', () {
    testWidgets('the story page asks for the password in place', (
      tester,
    ) async {
      final device = _Device();
      await _pump(tester, device, '/create');
      await _tap(tester, 'cloud-access-enter');
      await _type(tester, _right);

      expect(_key('cloud-access-dialog'), findsNothing);
      expect(_key('cloud-access-notice'), findsNothing);
      expect(device.storage.value, _right);
    });

    testWidgets('a build without an address says so before the questions', (
      tester,
    ) async {
      await _pump(tester, _Device(address: null), '/create');
      expect(find.text('This app cannot make stories'), findsOneWidget);
      expect(_key('cloud-access-enter'), findsNothing);
    });

    testWidgets('a browser sees none of it', (tester) async {
      await _pump(tester, _Device(isApp: false), '/create');
      expect(_key('cloud-access-notice'), findsNothing);
    });

    testWidgets('the password comes before the consent, then never again', (
      tester,
    ) async {
      final device = _Device();
      final consents = await _pumpConsent(tester, device);

      await tester.tap(find.text('Make'));
      await tester.pumpAndSettle();
      expect(_key('cloud-access-dialog'), findsOneWidget);
      await _type(tester, _right);
      await tester.tap(find.text('Allow for this book'));
      await tester.pumpAndSettle();
      expect(consents.single, isNotNull);

      await tester.tap(find.text('Make'));
      await tester.pumpAndSettle();
      expect(_key('cloud-access-dialog'), findsNothing);
      expect(find.text('Allow for this book'), findsOneWidget);
    });

    testWidgets('a parent who closes the question gives no consent', (
      tester,
    ) async {
      final consents = await _pumpConsent(tester, _Device());
      await tester.tap(find.text('Make'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(consents, <CloudConsent?>[null]);
    });

    testWidgets('a password changed on the server is asked for again', (
      tester,
    ) async {
      final device = _Device(saved: 'the-old-password');
      await _pumpConsent(tester, device);
      final container = ProviderScope.containerOf(
        tester.element(find.text('Make')),
      );
      await expectLater(
        _generator(container).rewritePage(
          book(profileId: 'miko').content.request,
          pages: <String>['One.', 'Two.'],
          index: 0,
          kind: CloudRewriteKind.shorter,
        ),
        throwsA(CloudFailure.signedOut),
      );

      await tester.tap(find.text('Make'));
      await tester.pumpAndSettle();
      expect(find.textContaining('was changed'), findsOneWidget);
      await _type(tester, _right);
      expect(device.storage.value, _right);
      expect(find.text('Allow for this book'), findsOneWidget);
    });
  });

  test('the generator signs in only in an app', () async {
    for (final isApp in <bool>[true, false]) {
      final container = await _container(_Device(isApp: isApp, saved: _right));
      final generator = _generator(container);
      expect(generator.login, isApp ? isNotNull : isNull);
      expect(generator.origin, isApp ? _address : Uri.base);
      // Changing the password must not replace a generator that is at work.
      if (isApp) {
        await container
            .read(cloudAccessControllerProvider.notifier)
            .enter(_right);
        expect(_generator(container), same(generator));
      }
    }
  });

  test('deleting all data deletes the password', () async {
    final device = _Device(saved: _right);
    final container = await _container(device);
    await container.read(settingsControllerProvider).clearFamilyData();

    expect(device.storage.value, isNull);
    expect(
      await container.read(cloudAccessControllerProvider.future),
      CloudAccess.missing,
    );
  });

  test('no backup and no preference ever holds the password', () async {
    final device = _Device();
    final container = await _container(device);
    await container.read(cloudAccessControllerProvider.notifier).enter(_right);
    final bytes = await container
        .read(backupControllerProvider)
        .createBackup('backup-password');
    final opened = await BackupBundleCodec(
      deriver: _fakeBackupKey,
    ).decode(bytes, 'backup-password');

    expect(device.storage.value, _right);
    expect(jsonEncode(opened.state.toJson()), isNot(contains(_right)));
    final preferences = await SharedPreferences.getInstance();
    for (final key in preferences.getKeys()) {
      expect('${preferences.get(key)}', isNot(contains(_right)), reason: key);
    }
  });
}

final _address = Uri.parse('https://books.example');

/// One phone or browser, over a family site that knows [_right].
class _Device {
  _Device({
    this.isApp = true,
    this.isOnline = true,
    String? saved,
    Object? address = 'https://books.example',
  }) : storage = InMemoryCloudPasswordStorage(value: saved),
       address = address == null ? null : Uri.parse('$address');

  final bool isApp;
  final bool isOnline;
  final Uri? address;
  final InMemoryCloudPasswordStorage storage;
  late final FakeBridgeHttpClient http = FakeBridgeHttpClient((request) async {
    if (!isOnline) throw const _Offline();
    final knows =
        request.headers['Authorization'] == cloudAuthorization(_right);
    return bridgeJsonResponse(<String, Object>{
      'version': '1.0.0',
    }, statusCode: knows ? 200 : 401);
  });

  List<dynamic> get overrides => <dynamic>[
    cloudEditionProvider.overrideWithValue(true),
    nativeCloudProvider.overrideWithValue(isApp),
    cloudAddressProvider.overrideWithValue(address),
    cloudPasswordStorageProvider.overrideWithValue(storage),
    bridgeHttpClientProvider.overrideWithValue(http),
  ];
}

class _Offline implements Exception {
  const _Offline();
}

CloudStoryGenerator _generator(ProviderContainer container) {
  return container.read(storyGeneratorProvider) as CloudStoryGenerator;
}

Finder _key(String key) => find.byKey(ValueKey<String>(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String password) async {
  await tester.enterText(_key('cloud-password'), password);
  await _tap(tester, 'cloud-password-save');
}

Future<void> _pump(
  WidgetTester tester,
  _Device device,
  String route, {
  Locale? locale,
  bool isLocked = false,
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  await seedDevice(
    profiles: <ChildProfile>[child()],
    activeProfileId: 'miko',
    locale: locale,
  );
  if (isLocked) {
    final container = ProviderContainer();
    final record = await tester.runAsync(
      () => container.read(parentSecurityServiceProvider).createRecord('2468'),
    );
    container.dispose();
    await (await LocalRepository.open()).saveParentSecurity(record!);
  }
  await tester.binding.setSurfaceSize(size);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.binding.setSurfaceSize(null);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  await tester.pumpWidget(const SizedBox());
  await pumpApp(tester, route: route, overrides: device.overrides.cast());
}

/// One button that asks for consent, the way every cloud request does.
Future<List<CloudConsent?>> _pumpConsent(
  WidgetTester tester,
  _Device device,
) async {
  final consents = <CloudConsent?>[];
  final container = await _container(device);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () async => consents.add(
                await CloudConsent.ask(context, ref, 'miko', 'Miko'),
              ),
              child: const Text('Make'),
            ),
          ),
        ),
      ),
    ),
  );
  return consents;
}

Future<ProviderContainer> _container(_Device device) async {
  await seedDevice(profiles: <ChildProfile>[child()], activeProfileId: 'miko');
  final container = ProviderContainer(
    overrides: [
      bridgeCredentialStorageProvider.overrideWithValue(
        seededBridgeCredentialStorage,
      ),
      illustrationStoreProvider.overrideWithValue(InMemoryIllustrationStore()),
      backupBundleCodecProvider.overrideWithValue(
        BackupBundleCodec(deriver: _fakeBackupKey),
      ),
      ...device.overrides.cast(),
    ],
  );
  addTearDown(container.dispose);
  await container.read(appControllerProvider.future);
  return container;
}

/// Stands in for Argon2id, which this suite is not about.
Future<Uint8List> _fakeBackupKey(BackupKeyDerivation derivation) async {
  return Uint8List.fromList(
    List<int>.generate(32, (i) => derivation.salt[i % derivation.salt.length]),
  );
}
