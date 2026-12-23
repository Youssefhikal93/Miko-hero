import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/bridge_credential_storage.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/review/story_translation_controller.dart';
import 'package:miko_hero/features/review/story_translation_sheet.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// A second language for an approved book: asking, typing, checking, printing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  CloudConsent consent() => CloudConsent.forTest('miko');

  group('asking the cloud', () {
    test('sends the words with the name as HERO and no photo, and spells the '
        'name the way the second language does', () async {
      final fixture = await _Fixture.open();
      final before = fixture.saved();

      final draft = await fixture.controller.suggest(
        fixture.story,
        AppLanguage.arabic,
        consent(),
      );

      final sent = fixture.server.requests.single;
      expect(sent['from'], 'en');
      expect(sent['to'], 'ar');
      expect(sent['title'], 'HERO and the lantern');
      expect(sent['pages'], [
        'HERO found a lantern.',
        'The lantern was warm.',
        'HERO smiled.',
      ]);
      expect(sent['exclude'], isA<List<Object?>>());
      for (final secret in <String>['Miko', 'photo', 'heroName']) {
        expect(jsonEncode(sent), isNot(contains(secret)), reason: secret);
      }
      expect(draft.title, 'ميكو والفانوس');
      expect(draft.pages.first, 'وجد ميكو فانوسا.');
      expect(draft.reviewed, isFalse);
      expect(fixture.saved(), same(before), reason: 'nothing is stored');
    });

    test(
      'a wrong page count, a lost placeholder or too much is a failure',
      () async {
        for (final reply in <Map<String, Object?>>[
          {
            'title': 'HERO',
            'pages': ['HERO a', 'b'],
          },
          {
            'title': 'HERO',
            'pages': ['HERO a', 'b', 'HERO c', 'd'],
          },
          {
            'title': 'HERO',
            'pages': ['no name', 'b', 'HERO c'],
          },
          {
            'title': 'no name',
            'pages': ['HERO a', 'b', 'HERO c'],
          },
          {
            'title': 'HERO',
            'pages': ['HERO a', '', 'HERO c'],
          },
          {
            'title': 'HERO',
            'pages': ['HERO a', 'b', 'HERO ${'x' * 3000}'],
          },
          {
            'pages': ['HERO a', 'b', 'HERO c'],
          },
        ]) {
          final fixture = await _Fixture.open(reply: reply);
          await expectLater(
            fixture.controller.suggest(
              fixture.story,
              AppLanguage.arabic,
              consent(),
            ),
            throwsA(CloudFailure.unavailable),
            reason: '$reply',
          );
          expect(fixture.saved().content.translations, isEmpty);
        }
      },
    );

    test('a used-up allowance and a short limit are told apart', () async {
      final daily = await _Fixture.open(status: 429, body: '{"error":"daily"}');
      await expectLater(
        daily.controller.suggest(daily.story, AppLanguage.arabic, consent()),
        throwsA(CloudFailure.dailyQuota),
      );
      final rate = await _Fixture.open(status: 429, body: '{"error":"quota"}');
      await expectLater(
        rate.controller.suggest(rate.story, AppLanguage.arabic, consent()),
        throwsA(CloudFailure.quota),
      );
      expect(daily.server.requests, hasLength(1), reason: 'no retry');
    });

    test(
      'a draft, the book\'s own language and a used consent are refused',
      () async {
        final fixture = await _Fixture.open();
        final draft = fixture.story.withReviewStatus(StoryReviewStatus.draft);
        expect(fixture.controller.canAsk(draft), isFalse);
        await expectLater(
          fixture.controller.suggest(draft, AppLanguage.arabic, consent()),
          throwsA(CloudFailure.unavailable),
        );
        await expectLater(
          fixture.controller.suggest(
            fixture.story,
            AppLanguage.english,
            consent(),
          ),
          throwsA(CloudFailure.unavailable),
        );
        final used = consent();
        await fixture.controller.suggest(
          fixture.story,
          AppLanguage.arabic,
          used,
        );
        await expectLater(
          fixture.controller.suggest(fixture.story, AppLanguage.arabic, used),
          throwsA(CloudFailure.cancelled),
        );
        expect(fixture.controller.languagesFor(fixture.story), [
          AppLanguage.arabic,
          AppLanguage.swedish,
          AppLanguage.somali,
        ]);
      },
    );
  });

  group('saving and reviewing', () {
    test(
      'saving keeps a draft that cannot print until it is reviewed',
      () async {
        final fixture = await _Fixture.open();
        final stories = fixture.container.read(storyControllerProvider);
        await stories.saveTranslation(
          'story-1',
          AppLanguage.arabic,
          title: 'العنوان',
          pages: const ['واحد', 'اثنان', ''],
        );
        var saved = fixture.saved();
        expect(saved.content.translations.single.missingPages(3), [2]);
        expect(saved.content.printableTranslations, isEmpty);
        await expectLater(
          stories.reviewTranslation('story-1', AppLanguage.arabic),
          throwsFormatException,
          reason: 'a gap blocks the review',
        );

        await stories.saveTranslation(
          'story-1',
          AppLanguage.arabic,
          title: 'العنوان',
          pages: const ['واحد', 'اثنان', 'ثلاثة'],
        );
        await stories.reviewTranslation('story-1', AppLanguage.arabic);
        saved = fixture.saved();
        expect(saved.content.printableTranslations, hasLength(1));

        await stories.saveTranslation(
          'story-1',
          AppLanguage.arabic,
          title: 'العنوان',
          pages: const ['واحد', 'اثنان', 'ثلاثة!'],
        );
        expect(fixture.saved().content.printableTranslations, isEmpty);
        expect(fixture.saved().content.translations, hasLength(1));
      },
    );

    test(
      'a wrong page count, over-long text, a draft or the own language fail',
      () async {
        final fixture = await _Fixture.open();
        final stories = fixture.container.read(storyControllerProvider);
        for (final call in <Future<void> Function()>[
          () => stories.saveTranslation(
            'story-1',
            AppLanguage.arabic,
            title: 't',
            pages: ['a'],
          ),
          () => stories.saveTranslation(
            'story-1',
            AppLanguage.arabic,
            title: 't' * 201,
            pages: ['a', 'b', 'c'],
          ),
          () => stories.saveTranslation(
            'story-1',
            AppLanguage.arabic,
            title: 't',
            pages: ['a', 'b', 'c' * 3001],
          ),
          () => stories.saveTranslation(
            'story-1',
            AppLanguage.english,
            title: 't',
            pages: ['a', 'b', 'c'],
          ),
        ]) {
          await expectLater(call(), throwsFormatException);
        }
        expect(fixture.saved().content.translations, isEmpty);
      },
    );
  });

  group('the sheet', () {
    testWidgets(
      'typing by hand works without the cloud; review needs every page',
      (tester) async {
        final fixture = await tester.runAsync(
          () => _Fixture.open(cloud: false),
        );
        await _open(tester, fixture!);
        expect(
          find.byKey(const ValueKey<String>('translation-ask')),
          findsNothing,
        );
        expect(_button(tester, 'translation-save').onPressed, isNull);
        expect(_button(tester, 'translation-review').onPressed, isNull);

        await _type(tester, 'translation-title', 'العنوان');
        await _type(tester, 'translation-page-0', 'واحد');
        await tester.pump();
        expect(
          find.byKey(const ValueKey<String>('translation-missing')),
          findsOne,
        );
        expect(find.textContaining('2 pages are empty'), findsOne);
        await _tapKey(tester, 'translation-save');
        await _settle(tester);
        expect(fixture.saved().content.translations.single.pages, [
          'واحد',
          '',
          '',
        ]);
        expect(
          _button(tester, 'translation-review').onPressed,
          isNull,
          reason: 'two pages are still empty',
        );

        await _type(tester, 'translation-page-1', 'اثنان');
        await _type(tester, 'translation-page-2', 'ثلاثة');
        await tester.pump();
        expect(
          _button(tester, 'translation-review').onPressed,
          isNull,
          reason: 'unsaved words cannot be reviewed',
        );
        await _tapKey(tester, 'translation-save');
        await _settle(tester);
        expect(_button(tester, 'translation-review').onPressed, isNotNull);
        await _tapKey(tester, 'translation-review');
        await _settle(tester);
        expect(fixture.saved().content.printableTranslations, hasLength(1));
        expect(_button(tester, 'translation-review').onPressed, isNull);

        // Typing again takes the review away until it is saved and checked again.
        await _type(tester, 'translation-page-2', 'ثلاثة جدا');
        await tester.pump();
        await _tapKey(tester, 'translation-save');
        await _settle(tester);
        expect(fixture.saved().content.printableTranslations, isEmpty);
        expect(_button(tester, 'translation-review').onPressed, isNotNull);

        // Removing asks first, and then the boxes really are empty.
        await _tapKey(tester, 'translation-remove');
        await _settle(tester);
        expect(fixture.saved().content.translations, hasLength(1));
        await _tapKey(tester, 'translation-remove-confirm');
        await _settle(tester);
        expect(fixture.saved().content.translations, isEmpty);
        expect(find.text('ثلاثة جدا'), findsNothing);
        expect(find.text('العنوان'), findsNothing);
      },
    );

    testWidgets(
      'the cloud fills the boxes as a draft; nothing is kept until saved',
      (tester) async {
        final fixture = await tester.runAsync(_Fixture.open);
        await _open(tester, fixture!);
        await _tapKey(tester, 'translation-ask');
        await _settle(tester);
        await _accept(tester);

        expect(fixture.server.requests, hasLength(1));
        expect(find.text('ميكو والفانوس'), findsOne);
        expect(fixture.saved().content.translations, isEmpty);
        expect(_button(tester, 'translation-review').onPressed, isNull);
        await _tapKey(tester, 'translation-save');
        await _settle(tester);
        final kept = fixture.saved().content.translations.single;
        expect(kept.title, 'ميكو والفانوس');
        expect(kept.reviewed, isFalse);
      },
    );

    testWidgets(
      'declining the consent sends nothing; a failure says so and keeps what is typed',
      (tester) async {
        final fixture = await tester.runAsync(_Fixture.open);
        var agreed = false;
        await _open(tester, fixture!, agree: () => agreed);
        await _type(tester, 'translation-title', 'عنواني');
        await tester.pump();
        await _tapKey(tester, 'translation-ask');
        await tester.pump();
        await tester.tap(find.text('Replace'));
        await _settle(tester);
        expect(fixture.server.requests, isEmpty);

        agreed = true;
        fixture.server.status = 502;
        await _tapKey(tester, 'translation-ask');
        await tester.pump();
        await tester.tap(find.text('Replace'));
        await _settle(tester);
        await _accept(tester);
        await _settle(tester);
        expect(
          find.byKey(const ValueKey<String>('translation-notice')),
          findsOne,
        );
        expect(find.text('عنواني'), findsOne);
        expect(fixture.saved().content.translations, isEmpty);
      },
    );

    testWidgets('closing with unsaved words asks, and can save them', (
      tester,
    ) async {
      final fixture = await tester.runAsync(() => _Fixture.open(cloud: false));
      await _open(tester, fixture!);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      Future<void> openAgain() async {
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(body: StoryTranslationSheet(storyId: 'story-1')),
          ),
        );
        await tester.pumpAndSettle();
      }

      await openAgain();
      await _tapKey(tester, 'translation-close');
      await tester.pumpAndSettle();
      expect(navigator.canPop(), isFalse, reason: 'nothing typed, no question');

      await openAgain();
      await _type(tester, 'translation-title', 'العنوان');
      await tester.pump();
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOne);
      await tester.tap(find.text('Discard changes'));
      await tester.pumpAndSettle();
      expect(navigator.canPop(), isFalse);
      expect(fixture.saved().content.translations, isEmpty);

      await openAgain();
      await _type(tester, 'translation-title', 'العنوان');
      await tester.pump();
      await _tapKey(tester, 'translation-close');
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Save the words').last,
      );
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(navigator.canPop(), isFalse);
      expect(fixture.saved().content.translations.single.title, 'العنوان');
    });

    testWidgets('a book being made is never interrupted by a translation', (
      tester,
    ) async {
      final fixture = await tester.runAsync(_Fixture.open);
      await tester.runAsync(() async {
        final container = fixture!.container;
        await container.read(generationQueueControllerProvider.future);
        final queue = container.read(
          generationQueueControllerProvider.notifier,
        );
        final job = await queue.enqueue(fixture.story.content.request);
        await queue.markRunning(job.id);
      });
      await _open(tester, fixture!);
      await _tapKey(tester, 'translation-ask');
      await _settle(tester);
      await _accept(tester);
      expect(fixture.server.requests, isEmpty);
      expect(
        find.byKey(const ValueKey<String>('translation-notice')),
        findsOne,
      );
    });

    testWidgets('a change to the original after the review is said plainly', (
      tester,
    ) async {
      final fixture = await tester.runAsync(_Fixture.open);
      final stories = fixture!.container.read(storyControllerProvider);
      await tester.runAsync(() async {
        await stories.saveTranslation(
          'story-1',
          AppLanguage.arabic,
          title: 'ع',
          pages: const ['أ', 'ب', 'ج'],
        );
        await stories.reviewTranslation('story-1', AppLanguage.arabic);
        await fixture.container
            .read(libraryTransactionProvider)
            .updateStory(
              'story-1',
              (story) => story.withEditedText(
                title: story.content.title,
                pageTexts: ['Miko changed', 'b', 'c'],
                now: DateTime.utc(2026),
              ),
            );
      });
      await _open(tester, fixture);
      expect(find.textContaining('changed after the review'), findsOne);
      expect(_button(tester, 'translation-review').onPressed, isNotNull);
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
      await _type(tester, 'translation-page-0', 'نص');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey<String>('translation-page-0')),
        findsOne,
      );
    });
  });
}

FilledButton _button(WidgetTester tester, String key) =>
    tester.widget<FilledButton>(find.byKey(ValueKey<String>(key)));

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(ValueKey<String>(key));
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.enterText(finder, text);
  await tester.pump();
}

bool _always() => true;

Future<void> _settle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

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
  tester.view
    ..physicalSize = tester.view.physicalSize.width == 375
        ? tester.view.physicalSize
        : const Size(800, 3000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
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
          body: StoryTranslationSheet(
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

class _Fixture {
  _Fixture(this.container, this.server, this.story);

  final ProviderContainer container;
  final _Server server;
  final StoryBook story;

  StoryTranslationController get controller =>
      container.read(storyTranslationControllerProvider);

  StoryBook saved() =>
      container.read(appControllerProvider).requireValue.storyById('story-1')!;

  /// An approved three-page English book about Miko, whose Arabic spelling is
  /// ميكو; the fake writer answers with that name as HERO.
  static Future<_Fixture> open({
    bool cloud = true,
    Map<String, Object?>? reply,
    int status = 200,
    String body = '',
  }) async {
    final server = _Server()
      ..status = status
      ..body = body
      ..reply =
          reply ??
          {
            'title': 'HERO والفانوس',
            'pages': ['وجد HERO فانوسا.', 'كان الفانوس دافئا.', 'ابتسم HERO.'],
          };
    final story = book(
      profileId: 'miko',
      id: 'story-1',
      title: 'Miko and the lantern',
      pages: [
        storyPage(1, 'Miko found a lantern.'),
        storyPage(2, 'The lantern was warm.'),
        storyPage(3, 'Miko smiled.'),
      ],
    );
    final profile = child(nameSpellings: const {AppLanguage.arabic: 'ميكو'});
    final store = InMemoryIllustrationStore();
    final credentials = InMemoryBridgeCredentialStorage();
    final repository = await LocalRepository.open(
      bridgeCredentialStorage: credentials,
    );
    await repository.saveProfiles([profile]);
    await repository.saveStories([story]);
    final container = ProviderContainer(
      overrides: [
        bridgeCredentialStorageProvider.overrideWithValue(credentials),
        illustrationStoreProvider.overrideWithValue(store),
        if (cloud)
          storyGeneratorProvider.overrideWith(
            (ref) => CloudStoryGenerator(
              client: MockClient(server.handle),
              store: store,
              profileFor: (_) => profile,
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

class _Server {
  final List<Map<String, Object?>> requests = <Map<String, Object?>>[];
  int status = 200;
  String body = '';
  Map<String, Object?> reply = const {};

  Future<http.Response> handle(http.Request request) async {
    expect(request.url.path, '/api/translate');
    requests.add(jsonDecode(request.body) as Map<String, Object?>);
    if (status != 200) return http.Response(body, status);
    return http.Response(
      jsonEncode(reply),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
}
