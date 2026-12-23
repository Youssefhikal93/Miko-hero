import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/intl.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/bridge_credential_storage.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/story_creation/generation_center_page.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/l10n/somali_platform_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// The live view of a book being made, and the controls on its card.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('remaining time', () {
    test('is not promised without enough history', () {
      expect(estimateRemaining([30, 30, 30, 30], 4), isNull);
      expect(estimateRemaining([], 4), isNull);
    });

    test('uses the typical picture, not one slow one', () {
      expect(
        estimateRemaining([30, 30, 30, 30, 600], 4),
        const Duration(minutes: 2),
      );
    });

    test('says nothing once no picture is left', () {
      expect(estimateRemaining([30, 30, 30, 30, 30], 0), isNull);
    });
  });

  group('the daily allowance', () {
    for (final (body, expected) in <(String, CloudFailure)>[
      ('{"error":"daily"}', CloudFailure.dailyQuota),
      ('{"error":"quota"}', CloudFailure.quota),
      ('', CloudFailure.quota),
    ]) {
      test('a 429 saying "$body" is $expected', () async {
        final generator = CloudStoryGenerator(
          client: MockClient((_) async => http.Response(body, 429)),
          store: InMemoryIllustrationStore(),
          profileFor: (_) => child(),
          origin: Uri.parse('https://fiction.test'),
          onPicture: (_, _) {},
          retryDelay: Duration.zero,
        );
        await expectLater(generator.generate(_request()), throwsA(expected));
      });
    }

    test('starts again at the next 00:00 UTC', () {
      expect(
        dailyAllowanceReset(DateTime.utc(2026, 12, 31, 23, 59)),
        DateTime.utc(2027),
      );
      expect(
        dailyAllowanceReset(DateTime.utc(2026, 12, 23)),
        DateTime.utc(2026, 12, 24),
      );
    });
  });

  group('the card', () {
    testWidgets('names writing while the story is not written yet', (
      tester,
    ) async {
      final run = await _pump(tester, [_job(GenerationJobStatus.running)]);

      expect(find.text('Writing the story'), findsOneWidget);
      expect(find.byKey(const ValueKey('live-keep-open-job')), findsOneWidget);
      expect(find.byKey(const ValueKey('live-estimate-job')), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(run.store, isNotNull);
    });

    testWidgets('previews finished pictures with a draft notice', (
      tester,
    ) async {
      final run = await _pump(tester, [
        _job(GenerationJobStatus.running, draft: _draft()),
      ], drawn: 2);
      run.container.read(cloudPictureProvider.notifier).report(3, 6);
      await tester.pumpAndSettle();

      expect(find.text('Drawing picture 3 of 6…'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(2));
      expect(
        find.text(
          'Draft pictures, not approved yet. Only a parent can see them here.',
        ),
        findsOneWidget,
      );
      // A running book cannot be kept or retried yet.
      expect(find.byKey(const ValueKey('job-keep-job')), findsNothing);
      expect(find.byKey(const ValueKey('live-estimate-job')), findsNothing);
    });

    testWidgets('shows a time left only after enough pictures were timed', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'cloud_picture_seconds': <String>['30', '30', '30', '30', '30'],
      });
      final run = await _pump(tester, [
        _job(GenerationJobStatus.running, draft: _draft()),
      ], drawn: 2);
      run.container.read(cloudPictureProvider.notifier).report(3, 6);
      await tester.pumpAndSettle();

      expect(find.text('About 2 minutes left'), findsOneWidget);
    });

    for (final (failure, expected) in <(CloudFailure, String)>[
      (CloudFailure.quota, 'The AI is busy for a moment'),
      (CloudFailure.storage, 'no room left'),
      (CloudFailure.unavailable, 'Could not finish this book'),
    ]) {
      testWidgets('explains $failure on the stopped book', (tester) async {
        final run = await _pump(tester, [
          _job(GenerationJobStatus.failed, draft: _draft()),
        ]);
        run.container
            .read(cloudFailureProvider.notifier)
            .record('job', failure);
        await tester.pumpAndSettle();

        expect(
          find.textContaining(expected, findRichText: true),
          findsOneWidget,
        );
      });
    }

    testWidgets('names the reset time, apart from a short rate limit', (
      tester,
    ) async {
      final run = await _pump(tester, [
        _job(GenerationJobStatus.failed, draft: _draft()),
      ]);
      run.container
          .read(cloudFailureProvider.notifier)
          .record('job', CloudFailure.dailyQuota);
      await tester.pumpAndSettle();

      final reset = dailyAllowanceReset(DateTime.now()).toLocal();
      expect(
        find.textContaining('Today\'s free AI allowance is used up'),
        findsOneWidget,
      );
      expect(find.textContaining('AI is busy'), findsNothing);
      expect(
        find.textContaining(DateFormat.jm('en').format(reset)),
        findsOneWidget,
      );
    });

    testWidgets('keep, retry and cancel reach the controller', (tester) async {
      final run = await _pump(tester, [
        _job(GenerationJobStatus.failed, draft: _draft()),
      ], drawn: 2);

      await tester.tap(find.byKey(const ValueKey('job-keep-job')));
      await tester.pumpAndSettle();
      expect(run.controller.calls, ['keep job']);
      expect(find.text('review story-job'), findsOneWidget);
    });

    testWidgets('retry opens the review of the finished book', (tester) async {
      final run = await _pump(tester, [
        _job(GenerationJobStatus.failed, draft: _draft()),
      ]);

      await tester.tap(find.byTooltip('Retry generation'));
      await tester.pumpAndSettle();

      expect(run.controller.calls, ['retry job']);
      expect(find.text('review story-job'), findsOneWidget);
    });

    testWidgets('cancel asks first and does nothing when declined', (
      tester,
    ) async {
      final run = await _pump(tester, [
        _job(GenerationJobStatus.failed, draft: _draft()),
      ]);
      final close = find.byTooltip(
        AppLocalizations.of(
          tester.element(find.byType(Scaffold)),
        ).removeFromQueue,
      );

      await tester.tap(close);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
      expect(run.controller.calls, isEmpty);

      await tester.tap(close);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      expect(run.controller.calls, ['cancel job']);
    });

    testWidgets('a failed retry explains the daily allowance in a message', (
      tester,
    ) async {
      final run = await _pump(tester, [
        _job(GenerationJobStatus.failed, draft: _draft()),
      ]);
      run.controller.failWith = CloudFailure.dailyQuota;

      await tester.tap(find.byTooltip('Retry generation'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('allowance is used up'), findsWidgets);
    });
  });

  group('in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('${locale.languageCode} fits a phone at double text size '
          'with reduced motion', (tester) async {
        final run = await _pump(
          tester,
          [_job(GenerationJobStatus.running, draft: _draft())],
          drawn: 3,
          locale: locale,
          textScale: 2,
          reduceMotion: true,
        );
        run.container.read(cloudPictureProvider.notifier).report(4, 6);
        run.container
            .read(cloudFailureProvider.notifier)
            .record('other', CloudFailure.dailyQuota);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(Image), findsNWidgets(3));
        expect(
          find.byKey(const ValueKey('live-keep-open-job')),
          findsOneWidget,
        );
      });
    }
  });

  group('while the parent is elsewhere', () {
    test('the book keeps being made with no page open', () async {
      final gate = Completer<void>();
      final container = await _realContainer(gate);

      final making = container
          .read(storyControllerProvider)
          .createStory(_request());
      await _until(
        () => container
            .read(generationQueueControllerProvider)
            .requireValue
            .any(
              (job) =>
                  job.status == GenerationJobStatus.running &&
                  job.draft != null,
            ),
      );
      expect(
        container
            .read(generationQueueControllerProvider)
            .requireValue
            .single
            .draft,
        isNotNull,
      );

      gate.complete();
      final story = await making;

      expect(story.reviewStatus, StoryReviewStatus.draft);
      expect(story.content.pages, hasLength(6));
      expect(
        container.read(generationQueueControllerProvider).requireValue,
        isEmpty,
      );
    });
  });
}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 400 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(done(), isTrue);
}

CloudBookDraft _draft() => CloudBookDraft(
  id: 'cloud-1',
  createdAt: DateTime.utc(2026, 9, 1),
  title: 'Miko sings',
  pages: [
    for (var i = 0; i < 6; i++) CloudDraftPage(text: 'Miko $i', scene: 's$i'),
  ],
);

GenerationJob _job(GenerationJobStatus status, {CloudBookDraft? draft}) {
  return GenerationJob(
    id: 'job',
    createdAt: DateTime.utc(2026, 9, 1),
    request: _request(),
    status: status,
    draft: draft,
  );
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

class _Run {
  _Run(this.container, this.controller, this.store);
  final ProviderContainer container;
  final _FakeController controller;
  final InMemoryIllustrationStore store;
}

Future<_Run> _pump(
  WidgetTester tester,
  List<GenerationJob> jobs, {
  int drawn = 0,
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  tester.view
    ..physicalSize = const Size(375 * 2, 3000 * 2)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final store = InMemoryIllustrationStore();
  final draft = jobs.first.draft;
  for (var i = 0; i < drawn; i++) {
    await store.write(
      draft!.pictureKey(i),
      base64Decode(transparentPixelPhoto),
    );
  }
  final controller = _FakeController();
  final container = ProviderContainer(
    overrides: [
      illustrationStoreProvider.overrideWithValue(store),
      generationQueueControllerProvider.overrideWith(() => _FakeQueue(jobs)),
      storyControllerProvider.overrideWithValue(controller),
    ],
  );
  addTearDown(container.dispose);
  await container.read(generationQueueControllerProvider.future);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const Scaffold(body: GenerationCenterPage()),
      ),
      GoRoute(
        path: '/review/:id',
        builder: (context, state) =>
            Scaffold(body: Text('review ${state.pathParameters['id']}')),
      ),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          SomaliMaterialLocalizationsDelegate(),
          SomaliCupertinoLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Run(container, controller, store);
}

/// A queue that holds the jobs it is given and never touches storage.
class _FakeQueue extends GenerationQueueController {
  _FakeQueue(this.jobs);
  final List<GenerationJob> jobs;

  @override
  Future<List<GenerationJob>> build() async => jobs;
}

/// Records which command a card button reached.
class _FakeController implements StoryController {
  final List<String> calls = [];
  Object? failWith;

  @override
  Future<StoryBook> retryGeneration(String jobId, {consent}) async {
    if (failWith != null) throw failWith!;
    calls.add('retry $jobId');
    return book(profileId: 'miko', id: 'story-$jobId');
  }

  @override
  Future<StoryBook> keepUnfinishedStory(String jobId) async {
    calls.add('keep $jobId');
    return book(profileId: 'miko', id: 'story-$jobId');
  }

  @override
  Future<void> cancelGeneration(String jobId) async {
    calls.add('cancel $jobId');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Real queue and controller over a fake Worker that waits on [gate].
Future<ProviderContainer> _realContainer(Completer<void> gate) async {
  final store = InMemoryIllustrationStore();
  final credentials = InMemoryBridgeCredentialStorage();
  final repository = await LocalRepository.open(
    bridgeCredentialStorage: credentials,
  );
  await repository.saveProfiles([child()]);
  final client = MockClient((request) async {
    final payload = jsonDecode(request.body) as Map<String, Object?>;
    switch (request.url.path) {
      case '/api/story':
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
    }
    if (payload['scene'] == 's2') await gate.future;
    return http.Response(jsonEncode({'image': transparentPixelPhoto}), 200);
  });
  final container = ProviderContainer(
    overrides: [
      bridgeCredentialStorageProvider.overrideWithValue(credentials),
      illustrationStoreProvider.overrideWithValue(store),
      storyGeneratorProvider.overrideWith(
        (ref) => CloudStoryGenerator(
          client: client,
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
  await container.read(generationQueueControllerProvider.future);
  return container;
}
