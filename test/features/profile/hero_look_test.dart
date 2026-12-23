import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/storage/bridge_credential_storage.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/profile/face_framer.dart';
import 'package:miko_hero/features/profile/hero_look_controller.dart';
import 'package:miko_hero/features/profile/hero_look_section.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// The parent's hero check: another version, keep one, the words, the framer.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  Future<ProviderContainer> open(
    InMemoryIllustrationStore store,
    List<String> routes,
  ) async {
    final credentials = InMemoryBridgeCredentialStorage();
    final repository = await LocalRepository.open(
      bridgeCredentialStorage: credentials,
    );
    await repository.saveProfiles([child()]);
    final container = ProviderContainer(
      overrides: [
        bridgeCredentialStorageProvider.overrideWithValue(credentials),
        illustrationStoreProvider.overrideWithValue(store),
        storyGeneratorProvider.overrideWith(
          (ref) => CloudStoryGenerator(
            client: MockClient((request) async {
              routes.add(request.url.path);
              if (request.url.path == '/api/appearance') {
                return http.Response(
                  jsonEncode({'appearance': 'brown eyes'}),
                  200,
                );
              }
              return http.Response(
                jsonEncode({'image': transparentPixelPhoto}),
                200,
              );
            }),
            store: store,
            profileFor: (id) =>
                ref.read(appControllerProvider).requireValue.profileById(id)!,
            origin: Uri.parse('https://fiction.test'),
            onPicture: (_, _) {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appControllerProvider.future);
    return container;
  }

  CloudConsent consent() => CloudConsent.forTest('miko');

  test('a candidate is held by the caller until the parent keeps it', () async {
    final store = InMemoryIllustrationStore();
    final routes = <String>[];
    final container = await open(store, routes);
    final controller = container.read(heroLookControllerProvider);

    expect(await controller.kept('miko'), isNull);
    final candidate = await controller.drawAnother('miko', consent());
    expect(store.illustrationIds, isEmpty);
    expect(await controller.kept('miko'), isNull);

    await controller.keep('miko', candidate);
    expect(await controller.kept('miko'), candidate);
    expect(routes, ['/api/hero']);
  });

  test('one consent covers one request only', () async {
    final container = await open(InMemoryIllustrationStore(), <String>[]);
    final controller = container.read(heroLookControllerProvider);
    final once = consent();
    await controller.drawAnother('miko', once);
    await expectLater(
      controller.drawAnother('miko', once),
      throwsA(CloudFailure.cancelled),
    );
    await expectLater(
      controller.describe('miko', CloudConsent.forTest('someone-else')),
      throwsA(CloudFailure.cancelled),
    );
  });

  test('new words are saved with the child and drop the kept hero', () async {
    final store = InMemoryIllustrationStore();
    final container = await open(store, <String>[]);
    final controller = container.read(heroLookControllerProvider);
    await controller.keep(
      'miko',
      await controller.drawAnother('miko', consent()),
    );
    expect(await controller.describe('miko', consent()), 'brown eyes');

    await controller.saveWords('miko', '  brown eyes, long plaits ');

    final saved = container
        .read(appControllerProvider)
        .requireValue
        .profileById('miko')!;
    expect(saved.appearance, 'brown eyes, long plaits');
    expect(await controller.kept('miko'), isNull);
    await expectLater(
      controller.saveWords('miko', 'x' * 241),
      throwsFormatException,
    );
  });

  testWidgets('the hero check is closed until opened and fits 375 px at 2x', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = (await tester.runAsync(
      () => open(InMemoryIllustrationStore(), <String>[]),
    ))!;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              child: HeroLookSection(profileId: 'miko'),
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const ValueKey<String>('hero-look-draw')), findsNothing);
    await tester.tap(find.byKey(const ValueKey<String>('hero-look-open')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('hero-look-draw')), findsOne);
    expect(find.byKey(const ValueKey<String>('hero-look-words')), findsOne);
  });

  testWidgets('the framer gives tips and returns a frame inside the photo', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    FaceFrame? chosen;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                chosen = await showFaceFramer(context, transparentPixelPhoto),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('Only one person in the photo.'), findsOne);
    expect(find.text('No hat or sunglasses.'), findsOne);

    await tester.tap(find.byKey(const ValueKey<String>('face-framer-use')));
    await tester.pumpAndSettle();

    expect(chosen, isNotNull);
    expect(chosen!.isValid, isTrue);
  });

  test(
    'a stored profile keeps its frame and words, and old ones still load',
    () {
      final profile = child().withHeroLook(
        frame: const FaceFrame(x: 0.1, y: 0.2, size: 0.6),
        appearance: ' freckles ',
      );
      final again = ChildProfile.fromJson(
        jsonDecode(jsonEncode(profile.toJson())) as Map<String, Object?>,
      );
      expect(again.faceFrame, const FaceFrame(x: 0.1, y: 0.2, size: 0.6));
      expect(again.appearance, 'freckles');
      expect(again.withGender(ChildGender.boy).appearance, 'freckles');
      expect(again.withGender(ChildGender.boy).faceFrame, isNotNull);

      final old = child().toJson();
      expect(old.containsKey('faceFrame'), isFalse);
      expect(old.containsKey('appearance'), isFalse);
      final loaded = ChildProfile.fromJson(old.cast<String, Object?>());
      expect(loaded.faceFrame, isNull);
      expect(loaded.appearance, '');

      final damaged = {
        ...old,
        'faceFrame': {'x': 9},
        'appearance': 5,
      };
      final tolerant = ChildProfile.fromJson(damaged.cast<String, Object?>());
      expect(tolerant.faceFrame, isNull);
      expect(tolerant.appearance, '');
    },
  );
}
