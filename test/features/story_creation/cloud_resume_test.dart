import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/core/storage/bridge_credential_storage.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// Keeps finished pages when a cloud book stops, and finishes it later.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('one picture fails', () {
    for (final (label, failing) in [('first', 0), ('middle', 3), ('last', 5)]) {
      test(
        'on the $label page the others are kept and resume draws only it',
        () async {
          final server = _Server()..failScene = 's$failing';
          final store = InMemoryIllustrationStore();
          final generator = server.generator(store);
          CloudBookDraft? saved;

          await expectLater(
            generator.resume(_request(), onDraft: (d) async => saved = d),
            throwsA(CloudFailure.unavailable),
          );

          expect(server.storyCalls, 1);
          expect(server.pictureCalls['s$failing'], cloudPictureAttempts);
          final key = saved!.pictureKey;
          for (var i = 0; i < 6; i++) {
            expect(
              store.holds(key(i)),
              i < failing,
              reason: 'page $i after a failure on page $failing',
            );
          }

          server
            ..failScene = null
            ..pictureCalls.clear();
          final book = await generator.resume(
            _request(),
            draft: saved,
            onDraft: (_) async => fail('The story must not be saved again.'),
          );

          expect(server.storyCalls, 1);
          expect(server.pictureCalls.keys, [
            for (var i = failing; i < 6; i++) 's$i',
          ]);
          expect(book.content.pages, hasLength(6));
          expect(book.content.title, 'Miko sings');
          expect([
            for (var i = 0; i < 6; i++) store.holds(key(i)),
          ], everyElement(isTrue));
        },
      );
    }
  });

  test('a picture that works on a later attempt is kept', () async {
    final server = _Server()..failOnce = 's2';
    final store = InMemoryIllustrationStore();

    final book = await server.generator(store).generate(_request());

    expect(server.pictureCalls['s2'], 2);
    expect(BridgeIds.of(book).every(store.holds), isTrue);
  });

  test('a used-up allowance stops at once and keeps finished pages', () async {
    final server = _Server()..quotaScene = 's2';
    final store = InMemoryIllustrationStore();

    await expectLater(
      server.generator(store).generate(_request()),
      throwsA(CloudFailure.quota),
    );

    expect(server.pictureCalls['s2'], 1);
    expect(server.pictureCalls.keys, ['s0', 's1', 's2']);
    expect(
      store.illustrationIds.where((id) => id.startsWith('cloud-')),
      hasLength(2),
    );
  });

  test('full storage stops drawing and keeps what was saved', () async {
    final server = _Server();
    final store = _FullStore(room: 2);
    CloudBookDraft? saved;

    await expectLater(
      server
          .generator(store)
          .resume(_request(), onDraft: (d) async => saved = d),
      throwsA(CloudFailure.storage),
    );

    expect(server.pictureCalls.keys, ['s0', 's1', 's2']);
    expect(saved!.pictureKeys.where(store.holds), hasLength(2));
  });

  test('a draft that cannot be saved stops before any picture', () async {
    final server = _Server();

    await expectLater(
      server
          .generator(InMemoryIllustrationStore())
          .resume(_request(), onDraft: (_) async => throw StateError('full')),
      throwsA(CloudFailure.storage),
    );

    expect(server.pictureCalls, isEmpty);
  });

  test('a picture arriving after cancelling is not kept', () async {
    final gate = Completer<void>();
    final server = _Server()..hold = ('s1', gate);
    final store = InMemoryIllustrationStore();
    final generator = server.generator(store);
    CloudBookDraft? saved;

    final running = generator.resume(
      _request(),
      onDraft: (d) async => saved = d,
    );
    final outcome = expectLater(running, throwsA(CloudFailure.cancelled));
    await server.holding.future;
    await generator.cancelActiveGeneration();
    gate.complete();
    await outcome;

    expect(store.holds(saved!.pictureKey(1)), isFalse);
    expect(server.pictureCalls.keys, ['s0', 's1']);
  });

  group('the cover', () {
    test('is drawn last and counted in the progress', () async {
      final server = _Server();
      final store = InMemoryIllustrationStore();
      final progress = <(int, int)>[];
      final generator = CloudStoryGenerator(
        client: MockClient(server.handle),
        store: store,
        profileFor: (_) => child(),
        origin: Uri.parse('https://fiction.test'),
        onPicture: (done, total) => progress.add((done, total)),
        retryDelay: Duration.zero,
      );

      final book = await generator.generate(_request());

      expect(server.pictureCalls.keys, [for (var i = 0; i < 6; i++) 's$i']);
      expect(server.coverCalls, 1);
      expect(progress.last, (7, 7));
      expect(book.content.coverId, isNotNull);
      expect(store.holds(book.content.coverId!), isTrue);
      expect(BridgeIds.of(book), isNot(contains(book.content.coverId)));
    });

    for (final answer in ['refuse', 'quota', 'daily']) {
      test('a $answer answer never fails the book', () async {
        final server = _Server()..coverAnswer = answer;
        final store = InMemoryIllustrationStore();

        final book = await server.generator(store).generate(_request());

        expect(book.content.pages, hasLength(6));
        expect(BridgeIds.of(book).every(store.holds), isTrue);
        expect(store.holds(book.content.coverId!), isFalse);
        expect(
          server.coverCalls,
          answer == 'refuse' ? cloudPictureAttempts : 1,
        );
      });
    }

    test('a stopped run is still a stopped run', () async {
      final server = _Server()..coverAnswer = 'refuse';
      final generator = server.generator(InMemoryIllustrationStore());
      server.onCover = generator.cancelActiveGeneration;

      await expectLater(
        generator.generate(_request()),
        throwsA(CloudFailure.cancelled),
      );
    });

    test(
      'a resumed book draws only what is missing, the cover included',
      () async {
        final server = _Server()..coverAnswer = 'refuse';
        final store = InMemoryIllustrationStore();
        final generator = server.generator(store);
        CloudBookDraft? saved;
        await generator.resume(_request(), onDraft: (d) async => saved = d);
        expect(store.holds(saved!.coverKey), isFalse);

        server
          ..coverAnswer = 'ok'
          ..pictureCalls.clear()
          ..coverCalls = 0;
        await generator.resume(_request(), draft: saved, onDraft: (_) async {});

        expect(server.pictureCalls, isEmpty);
        expect(server.coverCalls, 1);
        expect(store.holds(saved!.coverKey), isTrue);
        expect(saved!.pictureKeys.last, saved!.coverKey);
      },
    );

    test('a candidate keeps nothing in the store', () async {
      final server = _Server();
      final store = InMemoryIllustrationStore();

      final bytes = await server
          .generator(store)
          .drawCoverCandidate(_request(), scene: 's0');

      expect(bytes, isNotEmpty);
      expect(
        store.illustrationIds.where((id) => id.endsWith('-cover')),
        isEmpty,
      );
    });
  });

  group('through the queue', () {
    test(
      'a stopped book survives a restart and finishes by drawing the rest',
      () async {
        final server = _Server()..failScene = 's4';
        final store = InMemoryIllustrationStore();
        var container = await _container(server, store);

        await expectLater(
          container.read(storyControllerProvider).createStory(_request()),
          throwsA(CloudFailure.unavailable),
        );
        expect(
          container.read(appControllerProvider).requireValue.stories,
          isEmpty,
        );
        container.dispose();

        container = await _container(server, store);
        final job = (await container.read(
          generationQueueControllerProvider.future,
        )).single;
        expect(job.status, GenerationJobStatus.failed);
        expect(job.draft!.pages, hasLength(6));
        expect(
          await container.read(cloudDraftPicturesProvider(job.id).future),
          4,
        );

        server
          ..failScene = null
          ..pictureCalls.clear();
        final story = await container
            .read(storyControllerProvider)
            .retryGeneration(job.id);

        expect(server.storyCalls, 1);
        expect(server.pictureCalls.keys, ['s4', 's5']);
        expect(story.reviewStatus, StoryReviewStatus.draft);
        expect(story.content.pages, hasLength(6));
        expect(
          container.read(generationQueueControllerProvider).requireValue,
          isEmpty,
        );
        expect(
          container.read(appControllerProvider).requireValue.stories.single.id,
          story.id,
        );
      },
    );

    test('a saved request waits while another book is being made', () async {
      final server = _Server()..failScene = 's3';
      final container = await _container(server, InMemoryIllustrationStore());
      final controller = container.read(storyControllerProvider);
      await expectLater(
        controller.createStory(_request()),
        throwsA(CloudFailure.unavailable),
      );
      final waiting = container
          .read(generationQueueControllerProvider)
          .requireValue
          .single;

      server.failScene = null;
      final gate = Completer<void>();
      // A page the stopped book never reached.
      server.hold = ('s4', gate);
      final making = controller.createStory(_request());
      await server.holding.future;
      await expectLater(
        controller.retryGeneration(waiting.id),
        throwsA(isA<UnknownEntityException>()),
      );
      await expectLater(
        controller.createStory(_request()),
        throwsA(isA<UnknownEntityException>()),
      );
      gate.complete();

      expect((await making).content.pages, hasLength(6));
      expect(
        container
            .read(generationQueueControllerProvider)
            .requireValue
            .single
            .id,
        waiting.id,
      );
    });

    test('cancelling removes the partial pages and the request', () async {
      final server = _Server()..failScene = 's3';
      final store = InMemoryIllustrationStore();
      final container = await _container(server, store);
      await expectLater(
        container.read(storyControllerProvider).createStory(_request()),
        throwsA(CloudFailure.unavailable),
      );
      final job = container
          .read(generationQueueControllerProvider)
          .requireValue
          .single;
      expect(
        store.illustrationIds.where((id) => id.startsWith('cloud-')),
        hasLength(3),
      );

      await container.read(storyControllerProvider).cancelGeneration(job.id);

      expect(
        store.illustrationIds.where((id) => id.startsWith('cloud-')),
        isEmpty,
      );
      expect(
        container.read(generationQueueControllerProvider).requireValue,
        isEmpty,
      );
      final repository = await LocalRepository.open();
      expect(await repository.readGenerationJobs(), isEmpty);
    });

    test(
      'keeping without the missing pictures saves an unapproved draft',
      () async {
        final server = _Server()..failScene = 's2';
        final store = InMemoryIllustrationStore();
        final container = await _container(server, store);
        await expectLater(
          container.read(storyControllerProvider).createStory(_request()),
          throwsA(CloudFailure.unavailable),
        );
        final job = container
            .read(generationQueueControllerProvider)
            .requireValue
            .single;

        final story = await container
            .read(storyControllerProvider)
            .keepUnfinishedStory(job.id);

        expect(story.reviewStatus, StoryReviewStatus.draft);
        expect(story.content.pages, hasLength(6));
        expect(BridgeIds.of(story).where(store.holds), hasLength(2));
        expect(
          container.read(generationQueueControllerProvider).requireValue,
          isEmpty,
        );
      },
    );

    test('a damaged saved draft does not make the queue unreadable', () {
      final json = GenerationJob(
        id: 'generation-1',
        createdAt: DateTime.utc(2026, 9, 1),
        request: _request(),
        status: GenerationJobStatus.failed,
      ).toJson()..['draft'] = <String, Object>{'id': 7};

      expect(GenerationJob.fromJson(json).draft, isNull);
    });
  });
}

/// Page picture identities of a book, in reading order.
class BridgeIds {
  static List<String> of(StoryBook book) => [
    for (final page in book.content.pages)
      page.sceneDescription
          .split(' — ')
          .last
          .replaceFirst('bridge-illustration:', ''),
  ];
}

/// Store that holds only [room] pictures of a book, then reports it is full.
class _FullStore extends InMemoryIllustrationStore {
  _FullStore({required this.room});
  int room;

  @override
  Future<void> write(String id, Uint8List bytes, {String? eTag}) async {
    if (id.startsWith('cloud-')) {
      if (room == 0) throw const IllustrationStoreException();
      room--;
    }
    await super.write(id, bytes, eTag: eTag);
  }
}

/// Fake Cloudflare Worker whose pictures can fail, run out or wait.
class _Server {
  int storyCalls = 0;
  final Map<String, int> pictureCalls = {};
  int coverCalls = 0;
  Future<void> Function()? onCover;

  /// What the cover route answers: 'ok', 'refuse', 'quota' or 'daily'.
  String coverAnswer = 'ok';
  String? failScene;
  String? failOnce;
  String? quotaScene;
  (String, Completer<void>)? hold;
  final holding = Completer<void>();

  CloudStoryGenerator generator(IllustrationStore store) {
    return CloudStoryGenerator(
      client: MockClient(handle),
      store: store,
      profileFor: (_) => child(),
      origin: Uri.parse('https://fiction.test'),
      onPicture: (_, _) {},
      retryDelay: Duration.zero,
    );
  }

  Future<http.Response> handle(http.Request request) async {
    final payload = jsonDecode(request.body) as Map<String, Object?>;
    switch (request.url.path) {
      case '/api/story':
        storyCalls++;
        return http.Response(
          jsonEncode({
            'title': 'HERO sings',
            'pages': [
              for (var i = 0; i < 6; i++)
                {'scene': 's$i', 'text': 'HERO sang $i.'},
            ],
          }),
          200,
        );
      case '/api/hero':
        return http.Response(
          jsonEncode({
            'image': ((payload['references'] as List).first as Map)['image'],
          }),
          200,
        );
      case '/api/cover':
        coverCalls++;
        await onCover?.call();
        return switch (coverAnswer) {
          'refuse' => http.Response('', 502),
          'quota' => http.Response('', 429),
          'daily' => http.Response(jsonEncode({'error': 'daily'}), 429),
          _ => http.Response(jsonEncode({'image': transparentPixelPhoto}), 200),
        };
    }
    final scene = payload['scene']! as String;
    final attempt = pictureCalls.update(scene, (n) => n + 1, ifAbsent: () => 1);
    if (hold != null && hold!.$1 == scene && attempt == 1) {
      holding.complete();
      await hold!.$2.future;
    }
    if (scene == quotaScene) return http.Response('', 429);
    if (scene == failScene) return http.Response('', 502);
    if (scene == failOnce && attempt == 1) return http.Response('', 502);
    return http.Response(jsonEncode({'image': transparentPixelPhoto}), 200);
  }
}

Future<ProviderContainer> _container(
  _Server server,
  IllustrationStore store,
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
      storyGeneratorProvider.overrideWith((ref) => server.generator(store)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(appControllerProvider.future);
  await container.read(generationQueueControllerProvider.future);
  return container;
}

StoryRequest _request() {
  return const StoryRequest(
    hero: StoryHero(profileId: 'miko', name: 'Miko', gender: ChildGender.girl),
    prompt: StoryPrompt(
      theme: 'a lantern festival',
      moral: 'sharing',
      preferences: ChildStoryPreferences(),
    ),
    presentation: StoryPresentation(
      language: AppLanguage.english,
      length: StoryLength.short,
      style: IllustrationStyle.pictureBook,
    ),
  );
}
