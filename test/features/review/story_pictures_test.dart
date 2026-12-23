import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/bridge_credential_storage.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/review/story_pictures_controller.dart';
import 'package:miko_hero/features/review/story_pictures_sheet.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// Another version of one picture, and drawing the pictures a book lacks.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  final oldBytes = Uint8List.fromList(<int>[1, 2, 3]);

  CloudConsent consent() => CloudConsent.forTest('miko');

  testWidgets('the sheet fits a narrow screen at double text size', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fixture = await tester.runAsync(
      () =>
          _Fixture.open(store: InMemoryIllustrationStore(), holding: <int>[0]),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: fixture!.container,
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
          home: const Scaffold(body: StoryPicturesSheet(storyId: 'story-1')),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey<String>('pictures-draw-missing')),
      findsOne,
    );
    expect(find.byKey(const ValueKey<String>('pictures-cover')), findsOne);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('pictures-another-3')),
      200,
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('pictures-another-3')), findsOne);
  });

  group('the cover', () {
    test(
      'a candidate leaves the current cover alone until it is kept',
      () async {
        final fixture = await _Fixture.open(
          store: InMemoryIllustrationStore(),
          holding: <int>[0, 1, 2],
        );
        await fixture.store.write('cloud-t-cover', oldBytes);

        final candidate = await fixture.controller.drawCover(
          fixture.story,
          consent(),
        );

        expect(candidate, isNot(oldBytes));
        expect(fixture.server.pictureCalls, ['s0']);
        expect((await fixture.store.read('cloud-t-cover'))!.bytes, oldBytes);

        await fixture.controller.keepCover(fixture.story, candidate);

        expect((await fixture.store.read('cloud-t-cover'))!.bytes, candidate);
        for (final index in [0, 1, 2]) {
          expect(
            (await fixture.store.read(fixture.key(index)))!.bytes,
            oldBytes,
          );
        }
      },
    );

    test('an older book gets a cover under its own key', () async {
      final fixture = await _Fixture.open(
        store: InMemoryIllustrationStore(),
        holding: <int>[0, 1, 2],
      );
      final json = fixture.story.toJson();
      (json['content']! as Map<String, Object?>).remove('coverId');
      final older = StoryBook.fromJson(json);
      expect(older.content.coverId, isNull);

      final candidate = await fixture.controller.drawCover(older, consent());
      await fixture.controller.keepCover(older, candidate);

      final saved = fixture.container
          .read(appControllerProvider)
          .requireValue
          .storyById('story-1')!;
      expect(saved.content.coverId, 'story-1-cover');
      expect((await fixture.store.read('story-1-cover'))!.bytes, candidate);
      expect(
        BridgeStoryProvenance.illustrationIdsOf(saved).last,
        'story-1-cover',
      );
      expect(saved.content.pages.length, 3);
    });

    test('full storage keeps the current cover', () async {
      final store = _FullStore();
      final fixture = await _Fixture.open(store: store, holding: <int>[0]);
      await store.write('cloud-t-cover', oldBytes);
      final candidate = await fixture.controller.drawCover(
        fixture.story,
        consent(),
      );
      store.full = true;

      await expectLater(
        fixture.controller.keepCover(fixture.story, candidate),
        throwsA(CloudFailure.storage),
      );

      expect((await store.read('cloud-t-cover'))!.bytes, oldBytes);
    });

    test('a refused cover changes nothing and says so', () async {
      final fixture = await _Fixture.open(
        store: InMemoryIllustrationStore(),
        holding: <int>[0, 1, 2],
      );
      fixture.server.status = 502;

      await expectLater(
        fixture.controller.drawCover(fixture.story, consent()),
        throwsA(CloudFailure.unavailable),
      );
      expect(fixture.store.holds('cloud-t-cover'), isFalse);
    });
  });

  test('a candidate leaves the current picture and storage alone', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
    );
    Set<String> pictures() => fixture.store.illustrationIds
        .where((id) => id.startsWith('cloud-'))
        .toSet();
    final before = pictures();

    final candidate = await fixture.controller.drawAnother(
      fixture.story,
      1,
      consent(),
    );

    expect(candidate, isNot(oldBytes));
    expect(fixture.server.pictureCalls, ['s1']);
    expect(pictures(), before);
    expect((await fixture.store.read(fixture.key(1)))!.bytes, oldBytes);
  });

  test(
    'a saved person\'s photo goes only where the consent names them',
    () async {
      const nana = FamilyMember(
        id: 'person-nana',
        name: 'Nana',
        role: FamilyMemberRole.grandmother,
        photoBase64: transparentPixelPhoto,
      );
      const memory = StoryMemory(
        people: [
          StoryPerson(
            role: StoryPersonRole.grandmother,
            name: 'Nana',
            memberId: 'person-nana',
          ),
        ],
      );
      final fixture = await _Fixture.open(
        store: InMemoryIllustrationStore(),
        holding: <int>[0, 1, 2],
        memory: memory,
        members: const <FamilyMember>[nana],
        pageOne: 'HERO and Nana bake',
      );
      final story = fixture.story;
      int faces() =>
          (fixture.server.pictureBodies.last['references']! as List).length;

      await fixture.controller.drawAnother(
        story,
        1,
        CloudConsent.forTest('miko'),
      );
      expect(faces(), 2, reason: 'no consent for her photo: words only');

      await fixture.controller.drawAnother(
        story,
        1,
        CloudConsent.forTest('miko', photoPeople: {'person-nana'}),
      );
      expect(faces(), 3, reason: 'her face joins the hero\'s two');
      expect(
        jsonEncode(fixture.server.pictureBodies),
        isNot(contains('person-nana')),
      );
    },
  );

  test('keeping replaces only that page and clears its flag', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
      flagged: 1,
    );
    final candidate = await fixture.controller.drawAnother(
      fixture.story,
      1,
      consent(),
    );

    await fixture.controller.keep(fixture.story, 1, candidate);

    expect((await fixture.store.read(fixture.key(1)))!.bytes, candidate);
    expect((await fixture.store.read(fixture.key(0)))!.bytes, oldBytes);
    expect((await fixture.store.read(fixture.key(2)))!.bytes, oldBytes);
    expect(fixture.story.content.pages.map((p) => p.pictureMayNotFit), <bool>[
      false,
      true,
      false,
    ]);
    final saved = fixture.container
        .read(appControllerProvider)
        .requireValue
        .storyById('story-1')!;
    expect(saved.content.pages.map((p) => p.pictureMayNotFit), <bool>[
      false,
      false,
      false,
    ]);
    expect(
      saved.content.pages.map((p) => p.sceneDescription),
      fixture.story.content.pages.map((p) => p.sceneDescription),
    );
    expect(
      fixture.store.illustrationIds.where((id) => id.startsWith('cloud-')),
      hasLength(3),
    );
  });

  test('keeping works on an approved book too', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
      status: StoryReviewStatus.approved,
    );
    final candidate = await fixture.controller.drawAnother(
      fixture.story,
      0,
      consent(),
    );
    await fixture.controller.keep(fixture.story, 0, candidate);
    expect((await fixture.store.read(fixture.key(0)))!.bytes, candidate);
  });

  test('a restored version still resolves to the same picture', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
    );
    final edited = fixture.story.withEditedText(
      title: 'New',
      pageTexts: <String>['a', 'b', 'c'],
      now: DateTime.utc(2026, 9, 1),
    );
    final restored = edited.withRestoredRevision(
      0,
      now: DateTime.utc(2026, 9, 2),
    );
    expect(
      restored.content.pages.map((p) => p.sceneDescription),
      fixture.story.content.pages.map((p) => p.sceneDescription),
    );
  });

  test('a used-up allowance changes nothing and says so', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
    );
    fixture.server.status = 429;

    await expectLater(
      fixture.controller.drawAnother(fixture.story, 1, consent()),
      throwsA(CloudFailure.quota),
    );

    expect(fixture.server.pictureCalls, ['s1']);
    expect((await fixture.store.read(fixture.key(1)))!.bytes, oldBytes);
  });

  test(
    'an interrupted request is retried, then reported, nothing kept',
    () async {
      final fixture = await _Fixture.open(
        store: InMemoryIllustrationStore(),
        holding: <int>[0, 1, 2],
      );
      fixture.server.status = 502;

      await expectLater(
        fixture.controller.drawAnother(fixture.story, 1, consent()),
        throwsA(CloudFailure.unavailable),
      );

      expect(fixture.server.pictureCalls, hasLength(cloudPictureAttempts));
      expect((await fixture.store.read(fixture.key(1)))!.bytes, oldBytes);
    },
  );

  test('cancelling drops a late picture and keeps the old one', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
    );
    final gate = Completer<void>();
    fixture.server.hold = gate;

    final running = fixture.controller.drawAnother(fixture.story, 1, consent());
    final outcome = expectLater(running, throwsA(CloudFailure.cancelled));
    await fixture.server.holding.future;
    await fixture.controller.cancel();
    gate.complete();
    await outcome;

    expect((await fixture.store.read(fixture.key(1)))!.bytes, oldBytes);
    expect(fixture.store.illustrationIds.length, 4); // 3 pictures + hero
  });

  test('full storage keeps the current picture and the flag', () async {
    final store = _FullStore();
    final fixture = await _Fixture.open(
      store: store,
      holding: <int>[0, 1, 2],
      flagged: 1,
    );
    final candidate = await fixture.controller.drawAnother(
      fixture.story,
      1,
      consent(),
    );
    store.full = true;

    await expectLater(
      fixture.controller.keep(fixture.story, 1, candidate),
      throwsA(CloudFailure.storage),
    );

    expect((await store.read(fixture.key(1)))!.bytes, oldBytes);
    final saved = fixture.container
        .read(appControllerProvider)
        .requireValue
        .storyById('story-1')!;
    expect(saved.content.pages[1].pictureMayNotFit, isTrue);
  });

  test('one consent covers one request only', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 1, 2],
    );
    final once = consent();
    await fixture.controller.drawAnother(fixture.story, 0, once);
    fixture.server.pictureCalls.clear();

    await expectLater(
      fixture.controller.drawAnother(fixture.story, 0, once),
      throwsA(CloudFailure.cancelled),
    );
    expect(fixture.server.pictureCalls, isEmpty);
  });

  test('missing pictures are drawn once each and nothing else', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[0, 2],
    );
    expect(await fixture.controller.missingPages(fixture.story), [1]);

    final drawn = await fixture.controller.drawMissing(
      fixture.story,
      consent(),
    );

    expect(drawn, 1);
    expect(fixture.server.pictureCalls, ['s1']);
    expect(await fixture.controller.missingPages(fixture.story), isEmpty);
    expect((await fixture.store.read(fixture.key(0)))!.bytes, oldBytes);
  });

  test('an allowance that runs out keeps the pictures already drawn', () async {
    final fixture = await _Fixture.open(
      store: InMemoryIllustrationStore(),
      holding: <int>[],
    );
    fixture.server.quotaAfter = 1;

    await expectLater(
      fixture.controller.drawMissing(fixture.story, consent()),
      throwsA(CloudFailure.quota),
    );

    expect(await fixture.controller.missingPages(fixture.story), [1, 2]);
  });
}

/// Store that can be told it has no room left.
class _FullStore extends InMemoryIllustrationStore {
  bool full = false;

  @override
  Future<void> write(String id, Uint8List bytes, {String? eTag}) async {
    if (full) throw const IllustrationStoreException();
    await super.write(id, bytes, eTag: eTag);
  }
}

class _Server {
  final List<String> pictureCalls = <String>[];
  final List<Map<String, Object?>> pictureBodies = <Map<String, Object?>>[];
  int status = 200;
  int? quotaAfter;
  Completer<void>? hold;
  final holding = Completer<void>();
  int _next = 10;

  Future<http.Response> handle(http.Request request) async {
    final payload = jsonDecode(request.body) as Map<String, Object?>;
    if (request.url.path == '/api/hero') {
      final references = (payload['references'] as List)
          .cast<Map<String, Object?>>();
      return http.Response(
        jsonEncode({'image': references.first['image']}),
        200,
      );
    }
    pictureCalls.add(payload['scene']! as String);
    pictureBodies.add(payload);
    if (hold != null) {
      if (!holding.isCompleted) holding.complete();
      await hold!.future;
    }
    if (quotaAfter != null && pictureCalls.length > quotaAfter!) {
      return http.Response('', 429);
    }
    if (status != 200) return http.Response('', status);
    return http.Response(
      jsonEncode({
        'image': base64Encode(<int>[_next++, 9]),
      }),
      200,
    );
  }
}

class _Fixture {
  _Fixture(this.container, this.store, this.server, this.story);

  final ProviderContainer container;
  final InMemoryIllustrationStore store;
  final _Server server;
  final StoryBook story;

  StoryPicturesController get controller =>
      container.read(storyPicturesControllerProvider);

  String key(int index) => 'cloud-t-$index';

  /// A three-page cloud book whose pages in [holding] already have pictures.
  static Future<_Fixture> open({
    required InMemoryIllustrationStore store,
    required List<int> holding,
    int? flagged,
    StoryReviewStatus status = StoryReviewStatus.draft,
    StoryMemory memory = StoryMemory.none,
    List<FamilyMember> members = const <FamilyMember>[],
    String pageOne = 's1',
  }) async {
    final server = _Server();
    final draft = CloudBookDraft(
      id: 'cloud-t',
      createdAt: DateTime.utc(2026, 9, 1),
      title: 'HERO sings',
      pages: <CloudDraftPage>[
        for (var i = 0; i < 3; i++)
          CloudDraftPage(text: 'Page $i', scene: i == 1 ? pageOne : 's$i'),
      ],
    );
    var story = draft
        .toBook(
          StoryRequest(
            hero: const StoryHero(
              profileId: 'miko',
              name: 'Miko',
              gender: ChildGender.girl,
            ),
            prompt: StoryPrompt(
              theme: 'a lantern festival',
              moral: 'sharing',
              preferences: const ChildStoryPreferences(),
              memory: memory,
            ),
            presentation: const StoryPresentation(
              language: AppLanguage.english,
              length: StoryLength.short,
              style: IllustrationStyle.pictureBook,
            ),
          ),
          'Miko',
        )
        .withId('story-1')
        .withReviewStatus(status);
    if (flagged != null) {
      story = story.withEditedText(
        title: story.content.title,
        pageTexts: <String>[
          for (final (i, p) in story.content.pages.indexed)
            i == flagged ? '${p.text} more' : p.text,
        ],
        now: DateTime.utc(2026, 9, 2),
      );
    }
    for (final index in holding) {
      await store.write('cloud-t-$index', Uint8List.fromList(<int>[1, 2, 3]));
    }
    final credentials = InMemoryBridgeCredentialStorage();
    final repository = await LocalRepository.open(
      bridgeCredentialStorage: credentials,
    );
    await repository.saveProfiles([child()]);
    await repository.saveStories([story]);
    if (members.isNotEmpty) await repository.saveFamilyMembers(members);
    late ProviderContainer container;
    container = ProviderContainer(
      overrides: [
        bridgeCredentialStorageProvider.overrideWithValue(credentials),
        illustrationStoreProvider.overrideWithValue(store),
        storyGeneratorProvider.overrideWith(
          (ref) => CloudStoryGenerator(
            client: MockClient(server.handle),
            store: store,
            profileFor: (_) => child(),
            origin: Uri.parse('https://fiction.test'),
            onPicture: (_, _) {},
            retryDelay: Duration.zero,
            companionOf: (childId, id) => findStoryCompanion(
              childId: childId,
              companionId: id,
              members: container
                  .read(appControllerProvider)
                  .value!
                  .familyMembers,
              profiles: <ChildProfile>[child()],
            ),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appControllerProvider.future);
    return _Fixture(container, store, server, story);
  }
}
