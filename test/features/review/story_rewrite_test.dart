import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/bridge_credential_storage.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/review/story_rewrite_controller.dart';
import 'package:miko_hero/features/review/story_rewrite_sheet.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// Writing one draft page again: asking, comparing, keeping or leaving it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  CloudConsent consent() => CloudConsent.forTest('miko');

  test(
    'a suggestion sends the page and its neighbours and saves nothing',
    () async {
      final fixture = await _Fixture.open();
      final before = fixture.saved();

      final words = await fixture.controller.suggest(
        fixture.story,
        1,
        CloudRewriteKind.shorter,
        consent(),
      );

      expect(words, 'New 1');
      final sent = fixture.server.requests.single;
      expect(sent['kind'], 'shorter');
      expect(sent['page'], 'Page 1');
      expect(sent['before'], 'Page 0');
      expect(sent['after'], 'Page 2');
      expect(sent['ending'], isFalse);
      expect(sent['number'], 2);
      expect(sent['count'], 3);
      expect(sent['heroName'], 'HERO', reason: 'the name stays here');
      expect(sent['moral'], 'sharing');
      expect(sent.containsKey('photo'), isFalse);
      expect(sent.containsKey('instruction'), isFalse);
      expect(fixture.saved(), same(before));
    },
  );

  test(
    'the last page is the ending and the note travels only when typed',
    () async {
      final fixture = await _Fixture.open();

      await fixture.controller.suggest(
        fixture.story,
        2,
        CloudRewriteKind.custom,
        consent(),
        instruction: '  a happier end  ',
      );

      final sent = fixture.server.requests.single;
      expect(sent['ending'], isTrue);
      expect(sent['after'], '');
      expect(sent['instruction'], 'a happier end');
    },
  );

  test('keeping changes only that page and keeps the old version', () async {
    final fixture = await _Fixture.open();
    final words = await fixture.controller.suggest(
      fixture.story,
      1,
      CloudRewriteKind.funnier,
      consent(),
    );

    await fixture.controller.keep('story-1', 1, words);

    final saved = fixture.saved();
    expect(saved.content.pages.map((p) => p.text), <String>[
      'Page 0',
      'New 1',
      'Page 2',
    ]);
    expect(saved.content.title, fixture.story.content.title);
    expect(saved.content.pages.map((p) => p.number), <int>[1, 2, 3]);
    expect(
      saved.content.pages.map((p) => p.sceneDescription),
      fixture.story.content.pages.map((p) => p.sceneDescription),
    );
    expect(
      saved.content.request.toJson(),
      fixture.story.content.request.toJson(),
    );
    expect(saved.content.pages.map((p) => p.pictureMayNotFit), <bool>[
      false,
      true,
      false,
    ]);
    expect(saved.revisions.single.pages.map((p) => p.text), <String>[
      'Page 0',
      'Page 1',
      'Page 2',
    ]);
    expect(saved.reviewStatus, StoryReviewStatus.draft);
  });

  test('a used-up allowance, a failure and a cancel change nothing', () async {
    final fixture = await _Fixture.open();
    final before = fixture.saved();

    fixture.server.status = 429;
    await expectLater(
      fixture.controller.suggest(
        fixture.story,
        0,
        CloudRewriteKind.simpler,
        consent(),
      ),
      throwsA(CloudFailure.quota),
    );
    expect(fixture.server.requests, hasLength(1));

    fixture.server.requests.clear();
    fixture.server.status = 502;
    await expectLater(
      fixture.controller.suggest(
        fixture.story,
        0,
        CloudRewriteKind.simpler,
        consent(),
      ),
      throwsA(CloudFailure.unavailable),
    );
    expect(fixture.server.requests, hasLength(cloudRewriteAttempts));

    fixture.server.status = 200;
    final gate = Completer<void>();
    fixture.server.hold = gate;
    final running = fixture.controller.suggest(
      fixture.story,
      0,
      CloudRewriteKind.simpler,
      consent(),
    );
    final outcome = expectLater(running, throwsA(CloudFailure.cancelled));
    await fixture.server.holding.future;
    await fixture.controller.cancel();
    gate.complete();
    await outcome;

    expect(fixture.saved(), same(before));
  });

  test(
    'empty, unchanged or too long words are a failure, not a candidate',
    () async {
      final fixture = await _Fixture.open();
      for (final reply in <String>['  ', 'Page 0', 'x' * 2001]) {
        fixture.server
          ..requests.clear()
          ..reply = reply;
        await expectLater(
          fixture.controller.suggest(
            fixture.story,
            0,
            CloudRewriteKind.shorter,
            consent(),
          ),
          throwsA(CloudFailure.unavailable),
        );
      }
    },
  );

  test(
    'one consent covers one request and an approved book is refused',
    () async {
      final fixture = await _Fixture.open();
      final once = consent();
      await fixture.controller.suggest(
        fixture.story,
        0,
        CloudRewriteKind.shorter,
        once,
      );
      fixture.server.requests.clear();
      await expectLater(
        fixture.controller.suggest(
          fixture.story,
          0,
          CloudRewriteKind.shorter,
          once,
        ),
        throwsA(CloudFailure.cancelled),
      );
      expect(fixture.server.requests, isEmpty);

      final approved = fixture.story.withReviewStatus(
        StoryReviewStatus.approved,
      );
      expect(fixture.controller.canRewrite(approved), isFalse);
      await expectLater(
        fixture.controller.suggest(
          approved,
          0,
          CloudRewriteKind.shorter,
          consent(),
        ),
        throwsA(CloudFailure.unavailable),
      );
    },
  );

  testWidgets('pick a page, keep the new words, and the book changes', (
    tester,
  ) async {
    final fixture = await tester.runAsync(_Fixture.open);
    await _open(tester, fixture!);

    await tester.tap(find.byKey(const ValueKey<String>('rewrite-page-3')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-shorter')));
    await _settle(tester);
    await _accept(tester);

    expect(find.byKey(const ValueKey<String>('rewrite-new-words')), findsOne);
    expect(find.text('New 2'), findsOne);
    expect(find.text('Page 2'), findsOne);
    expect(fixture.saved(), same(fixture.initial));

    await tester.tap(find.byKey(const ValueKey<String>('rewrite-keep-new')));
    await _settle(tester);

    expect(fixture.saved().content.pages[2].text, 'New 2');
    expect(find.byKey(const ValueKey<String>('rewrite-notice')), findsOne);
  });

  testWidgets('keeping the current words leaves the book as it was', (
    tester,
  ) async {
    final fixture = await tester.runAsync(_Fixture.open);
    await _open(tester, fixture!);

    await tester.tap(find.byKey(const ValueKey<String>('rewrite-page-1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-own')));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('rewrite-note')),
      'more sounds',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-go')));
    await _settle(tester);
    await _accept(tester);
    await tester.tap(
      find.byKey(const ValueKey<String>('rewrite-keep-current')),
    );
    await tester.pump();

    expect(fixture.server.requests.single['instruction'], 'more sounds');
    expect(fixture.saved(), same(fixture.initial));
    expect(
      find.byKey(const ValueKey<String>('rewrite-new-words')),
      findsNothing,
    );
  });

  testWidgets('declining the consent sends nothing, a failure says so', (
    tester,
  ) async {
    final fixture = await tester.runAsync(_Fixture.open);
    var agreed = false;
    await _open(tester, fixture!, agree: () => agreed);
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-page-2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-funnier')));
    await _settle(tester);
    expect(fixture.server.requests, isEmpty);

    agreed = true;
    fixture.server.status = 502;
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-funnier')));
    await _settle(tester);
    await _accept(tester);
    await _settle(tester);

    expect(find.byKey(const ValueKey<String>('rewrite-notice')), findsOne);
    expect(fixture.saved(), same(fixture.initial));
  });

  testWidgets('a book being made is never interrupted by a rewrite', (
    tester,
  ) async {
    final fixture = await tester.runAsync(_Fixture.open);
    await tester.runAsync(() async {
      final container = fixture!.container;
      await container.read(generationQueueControllerProvider.future);
      final queue = container.read(generationQueueControllerProvider.notifier);
      final job = await queue.enqueue(fixture.story.content.request);
      await queue.markRunning(job.id);
    });
    await _open(tester, fixture!);
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-page-2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-funnier')));
    await _settle(tester);
    await _accept(tester);

    expect(fixture.server.requests, isEmpty);
    expect(find.byKey(const ValueKey<String>('rewrite-notice')), findsOne);
  });

  testWidgets('fits 375 px wide at double text size, right to left', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fixture = await tester.runAsync(_Fixture.open);
    await _open(tester, fixture!, locale: const Locale('ar'), scale: 2);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey<String>('rewrite-page-3')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey<String>('rewrite-own')));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('rewrite-note')), findsOne);
  });
}

bool _always() => true;

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Lets the request the consent stand-in allowed finish.
Future<void> _accept(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

Future<void> _open(
  WidgetTester tester,
  _Fixture fixture, {
  bool Function() agree = _always,
  Locale locale = const Locale('en'),
  double scale = 1,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: fixture.container,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: StoryRewriteSheet(
            storyId: 'story-1',
            askConsent: (context, ref, id, name) async =>
                agree() ? CloudConsent.forTest(id) : null,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

class _Server {
  final List<Map<String, Object?>> requests = <Map<String, Object?>>[];
  int status = 200;
  String? reply;
  Completer<void>? hold;
  final holding = Completer<void>();

  Future<http.Response> handle(http.Request request) async {
    final payload = jsonDecode(request.body) as Map<String, Object?>;
    requests.add(payload);
    if (hold != null) {
      if (!holding.isCompleted) holding.complete();
      await hold!.future;
    }
    if (status != 200) return http.Response('', status);
    return http.Response(
      jsonEncode({'text': reply ?? 'New ${(payload['number']! as int) - 1}'}),
      200,
    );
  }
}

class _Fixture {
  _Fixture(this.container, this.server, this.story);

  final ProviderContainer container;
  final _Server server;
  final StoryBook story;

  /// The book as it was stored before anything was asked.
  late final StoryBook initial = saved();

  StoryRewriteController get controller =>
      container.read(storyRewriteControllerProvider);

  StoryBook saved() =>
      container.read(appControllerProvider).requireValue.storyById('story-1')!;

  /// A three-page draft, "Page 0" to "Page 2".
  static Future<_Fixture> open() async {
    final server = _Server();
    final draft = CloudBookDraft(
      id: 'cloud-t',
      createdAt: DateTime.utc(2026, 9, 1),
      title: 'Miko sings',
      pages: <CloudDraftPage>[
        for (var i = 0; i < 3; i++)
          CloudDraftPage(text: 'Page $i', scene: 's$i'),
      ],
    );
    final story = draft
        .toBook(
          const StoryRequest(
            hero: StoryHero(
              profileId: 'miko',
              name: 'Miko',
              gender: ChildGender.girl,
            ),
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
          ),
          'Miko',
        )
        .withId('story-1');
    final store = InMemoryIllustrationStore();
    final credentials = InMemoryBridgeCredentialStorage();
    final repository = await LocalRepository.open(
      bridgeCredentialStorage: credentials,
    );
    await repository.saveProfiles([child()]);
    await repository.saveStories([story]);
    final container = ProviderContainer(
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
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(appControllerProvider.future);
    return _Fixture(container, server, story);
  }
}
