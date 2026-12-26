import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:iam_hero_bridge/src/generation/cancellation.dart';
import 'package:iam_hero_bridge/src/generation/generation_errors.dart';
import 'package:iam_hero_bridge/src/generation/generation_job.dart';
import 'package:iam_hero_bridge/src/generation/ollama_client.dart';
import 'package:iam_hero_bridge/src/server/api_errors.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

/// Body of a valid `POST /stories/generate` request.
Map<String, Object?> generateRequestBody({
  String profileId = 'profile-1',
  String heroName = 'Nour',
  int ageYears = 6,
  String genderContext = 'girl',
  String languageCode = 'en',
  String theme = 'A lantern festival by the sea',
  String moral = 'Sharing a small light makes it bigger',
  int pageCount = 6,
  String illustrationStyle = 'pictureBook',
}) {
  return <String, Object?>{
    'profileId': profileId,
    'heroName': heroName,
    'ageYears': ageYears,
    'genderContext': genderContext,
    'languageCode': languageCode,
    'theme': theme,
    'moral': moral,
    'pageCount': pageCount,
    'illustrationStyle': illustrationStyle,
  };
}

/// A schema-valid model answer with [pageCount] pages.
///
/// [text] builds the prose of the one-based page number; [includeTitle] can
/// be turned off to reproduce the model's observed habit of dropping it.
String storyPayload({
  required int pageCount,
  String title = 'Nour and the Sea Lanterns',
  String Function(int pageNumber)? text,
  bool includeTitle = true,
}) {
  return jsonEncode(<String, Object?>{
    if (includeTitle) 'title': title,
    'pages': List<Object?>.generate(
      pageCount,
      (index) => <String, Object?>{
        'pageNumber': index + 1,
        'text':
            text?.call(index + 1) ??
            'Page ${index + 1}: Nour lit one small lantern and smiled.',
        'illustrationScene':
            'A child on a moonlit beach holding paper lantern '
            '${index + 1}.',
      },
    ),
  });
}

/// A fake Ollama call that blocks until released or cancelled.
///
/// It lets a test hold the single worker busy while it inspects the queue.
class _GatedOllamaCall {
  _GatedOllamaCall(this.payload, {String? outline})
    : outline = outline ?? outlinePayload(pageCount: 6);

  /// Answer returned once the page pass is released.
  final String payload;

  /// Answer returned once the outline pass is released.
  final String outline;

  /// Completes as soon as the worker has entered the call.
  final Completer<void> started = Completer<void>();

  /// Completed by the test to let the call finish.
  final Completer<void> release = Completer<void>();

  /// The responder handed to [FakeOllamaStoryClient].
  Future<OllamaGenerateResponse> call(
    OllamaGenerateRequest request,
    CancellationToken cancellation,
  ) async {
    if (!started.isCompleted) {
      started.complete();
    }
    await Future.any(<Future<void>>[
      release.future,
      cancellation.whenCancelled,
    ]);
    if (cancellation.isCancelled) {
      throw const GenerationException(
        GenerationFailureCode.cancelled,
        'The bridge aborted this call.',
      );
    }
    return ollamaEnvelope(isOutlineRequest(request) ? outline : payload);
  }
}

/// Starts one generation job and returns its id.
Future<String> startJob(
  TestServer testServer,
  String token, {
  Map<String, Object?>? body,
  int expectedQueuePosition = 1,
}) async {
  final (status, response) = await callJson(
    testServer.handler,
    'POST',
    '/stories/generate',
    headers: authHeaders(token),
    body: jsonEncode(body ?? generateRequestBody()),
  );
  expect(status, 202, reason: 'body was $response');
  expect(response['queuePosition'], expectedQueuePosition);
  return response['jobId']! as String;
}

/// Reads one job over HTTP.
Future<Map<String, Object?>> readJob(
  TestServer testServer,
  String token,
  String jobId,
) async {
  final (status, body) = await callJson(
    testServer.handler,
    'GET',
    '/stories/jobs/$jobId',
    headers: authHeaders(token),
  );
  expect(status, 200, reason: 'body was $body');
  return body;
}

void main() {
  test('both story passes use the less-random story temperature', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      story: storyPayload(pageCount: 6),
      pageCount: 6,
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(testServer, token);
    await testServer.server.awaitStoryJob(jobId);

    expect(client.outlineRequests.single.temperature, 0.6);
    expect(client.pageRequests.single.temperature, 0.6);
  });

  for (final pageCount in <int>[6, 8, 10]) {
    test(
      'a $pageCount-page story is stored with pending illustrations',
      () async {
        final printedCodes = <String>[];
        final client = FakeOllamaStoryClient.writing(
          story: storyPayload(pageCount: pageCount),
          pageCount: pageCount,
        );
        final testServer = await createTestServer(
          ollamaClient: client,
          notifyCode: printedCodes.add,
        );
        addTearDown(testServer.close);
        final token = await pairDevice(testServer, printedCodes);

        final jobId = await startJob(
          testServer,
          token,
          body: generateRequestBody(pageCount: pageCount),
        );
        final settled = await testServer.server.awaitStoryJob(jobId);
        expect(settled.status, GenerationJobStatus.completed);
        expect(client.unloadRequests, hasLength(1));
        expect(client.allRequests.last, isA<OllamaUnloadRequest>());

        final jobBody = await readJob(testServer, token, jobId);
        expect(jobBody['status'], 'completed');
        expect(
          jobBody.containsKey('queuePosition'),
          isFalse,
          reason: 'a finished job is not in line any more',
        );
        expect(
          jobBody.containsKey('request'),
          isFalse,
          reason: 'the request holds the child name and is never echoed',
        );

        final story = jobBody['story']! as Map<String, Object?>;
        expect(story['title'], 'Nour and the Sea Lanterns');
        expect(story['languageCode'], 'en');
        expect(story['profileId'], 'profile-1');
        final pages = story['pages']! as List<Object?>;
        expect(pages, hasLength(pageCount));
        for (var index = 0; index < pageCount; index++) {
          final page = pages[index]! as Map<String, Object?>;
          expect(page['pageNumber'], index + 1);
          expect(page['text'] as String, isNotEmpty);
          expect(page['illustrationScene'] as String, isNotEmpty);
          expect(page['illustrationId'] as String, isNotEmpty);
          expect(page['illustrationStatus'], 'pending');
          expect(
            page['illustrationRelativePath'],
            'illustrations/${story['id']}/$index.png',
          );
        }

        expect(testServer.countRows('profiles'), 1);
        expect(testServer.countRows('stories'), 1);
        expect(testServer.countRows('story_pages'), pageCount);
        expect(testServer.countRows('illustrations'), pageCount);
        final statuses = testServer.library.database
            .select('SELECT status FROM illustrations')
            .map((row) => row['status'])
            .toList();
        expect(statuses, everyElement('pending'));
        final profile = testServer.library.database
            .select('SELECT id, display_name FROM profiles')
            .single;
        expect(profile['id'], 'profile-1');
        expect(profile['display_name'], 'Nour');
      },
    );
  }

  test(
    'language and gender context reach Ollama and survive into the library',
    () async {
      const arabicTitle = 'نور وفوانيس البحر';
      const arabicPage = 'مشى يوسف على الشاطئ ورأى فانوسًا صغيرًا يضيء.';
      const arabicTheme = 'مهرجان الفوانيس على البحر';
      final printedCodes = <String>[];
      final client = FakeOllamaStoryClient.writing(
        pageCount: 8,
        outline: outlinePayload(
          pageCount: 8,
          title: arabicTitle,
          lessonMoment:
              'يطلب والد يوسف أن يبقى قريبًا، لكن الفانوس البعيد يناديه.',
          summary: (pageNumber) => 'مشى يوسف خطوة أخرى ($pageNumber).',
        ),
        story: storyPayload(
          pageCount: 8,
          title: arabicTitle,
          text: (pageNumber) => '$arabicPage ($pageNumber)',
        ),
      );
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final jobId = await startJob(
        testServer,
        token,
        body: generateRequestBody(
          heroName: 'Yusuf',
          genderContext: 'boy',
          languageCode: 'ar',
          theme: arabicTheme,
          pageCount: 8,
          illustrationStyle: 'watercolor',
        ),
      );
      final settled = await testServer.server.awaitStoryJob(jobId);
      expect(settled.status, GenerationJobStatus.completed);

      expect(client.outlineRequests, hasLength(1));
      final outlineCall = client.outlineRequests.single;
      expect(
        (jsonDecode(utf8.decode(outlineCall.encodeBody()))!
            as Map<String, Object?>)['think'],
        isFalse,
        reason: 'the outline pass must not think either',
      );
      expect(outlineCall.prompt, contains('Arabic'));
      expect(outlineCall.prompt, contains(arabicTheme));
      expect(
        outlineCall.prompt,
        contains('فصحى مبسطة'),
        reason: 'the Arabic outline must be planned in fusha too',
      );

      final call = client.pageRequests.single;
      expect(call.model, 'gemma3:4b');
      expect(call.endpoint.path, '/api/generate');
      expect(call.prompt, contains('Arabic'));
      expect(call.prompt, contains('boy'));
      expect(call.prompt, contains('Yusuf'));
      expect(call.prompt, contains(arabicTheme));
      expect(call.prompt, contains('watercolor'));
      expect(
        call.prompt,
        contains(arabicTitle),
        reason: 'the approved outline travels into the page pass',
      );

      final encoded = utf8.decode(call.encodeBody());
      expect(
        encoded,
        contains(arabicTheme),
        reason: 'Arabic must survive explicit UTF-8 encoding',
      );
      final decoded = jsonDecode(encoded)! as Map<String, Object?>;
      expect(decoded['stream'], isFalse);
      expect(decoded['think'], isFalse);
      final format = decoded['format']! as Map<String, Object?>;
      final properties = format['properties']! as Map<String, Object?>;
      final pagesSchema = properties['pages']! as Map<String, Object?>;
      expect(pagesSchema['minItems'], 8);
      expect(pagesSchema['maxItems'], 8);

      final storyRow = testServer.library.database
          .select('SELECT language_code, title FROM stories')
          .single;
      expect(storyRow['language_code'], 'ar');
      expect(storyRow['title'], arabicTitle);
      final prose = testServer.library.database
          .select('SELECT prose FROM story_pages ORDER BY page_index')
          .map((row) => row['prose'])
          .toList();
      expect(prose, hasLength(8));
      expect(prose.first, '$arabicPage (1)');

      final jobBody = await readJob(testServer, token, jobId);
      final story = jobBody['story']! as Map<String, Object?>;
      expect(story['languageCode'], 'ar');
      expect(story['title'], arabicTitle);
    },
  );

  final malformedAnswers = <String, String>{
    'a missing title': storyPayload(pageCount: 6, includeTitle: false),
    'the wrong page count': storyPayload(pageCount: 4),
    'output that is not JSON': 'Sure! Here is a lovely story for Nour.',
    'pages in the wrong language': storyPayload(
      pageCount: 6,
      text: (pageNumber) => 'أشعل نور فانوسًا صغيرًا وابتسم ($pageNumber).',
    ),
  };
  malformedAnswers.forEach((description, payload) {
    test(
      '$description is retried and then fails with nothing stored',
      () async {
        final printedCodes = <String>[];
        final client = FakeOllamaStoryClient.writing(story: payload);
        final testServer = await createTestServer(
          ollamaClient: client,
          notifyCode: printedCodes.add,
        );
        addTearDown(testServer.close);
        final token = await pairDevice(testServer, printedCodes);

        final jobId = await startJob(testServer, token);
        final settled = await testServer.server.awaitStoryJob(jobId);

        expect(settled.status, GenerationJobStatus.failed);
        expect(
          client.pageRequests,
          hasLength(testServer.server.config.maxGenerationAttempts),
          reason: 'the page pass is retried on every attempt',
        );
        expect(
          client.outlineRequests,
          hasLength(1),
          reason: 'the approved outline is reused instead of re-planned',
        );
        final jobBody = await readJob(testServer, token, jobId);
        expect(jobBody['status'], 'failed');
        final error = jobBody['error']! as Map<String, Object?>;
        expect(error['code'], 'invalid_model_output');
        expect(jobBody.containsKey('story'), isFalse);
        testServer.expectEmptyLibrary();
      },
    );
  });

  final malformedOutlines = <String, String>{
    'an outline with the wrong beat count': outlinePayload(pageCount: 4),
    'an outline without a hero appearance': outlinePayload(
      pageCount: 6,
      includeHeroAppearance: false,
    ),
    'an outline without a lesson moment': outlinePayload(
      pageCount: 6,
      includeLessonMoment: false,
    ),
    'an outline with a blank lesson moment': outlinePayload(
      pageCount: 6,
      lessonMoment: '   ',
    ),
    'an outline whose lesson moment is in the wrong language': outlinePayload(
      pageCount: 6,
      lessonMoment: 'يطلب والد نور أن تبقى قريبة، لكن الفانوس البعيد يناديها.',
    ),
    'an outline that turns on the last page': outlinePayload(
      pageCount: 6,
      turnPage: 6,
    ),
    'an outline that is not JSON': 'Sure! Here is a plan for Nour.',
    'an outline in the wrong language': outlinePayload(
      pageCount: 6,
      title: 'نور وفوانيس البحر',
      summary: (pageNumber) => 'مشى نور خطوة أخرى ($pageNumber).',
    ),
  };
  malformedOutlines.forEach((description, plan) {
    test('$description fails before any page is written', () async {
      final printedCodes = <String>[];
      final client = FakeOllamaStoryClient.writing(
        outline: plan,
        story: storyPayload(pageCount: 6),
      );
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final jobId = await startJob(testServer, token);
      final settled = await testServer.server.awaitStoryJob(jobId);

      expect(settled.status, GenerationJobStatus.failed);
      expect(
        client.outlineRequests,
        hasLength(testServer.server.config.maxGenerationAttempts),
        reason: 'a bad plan is re-planned on every attempt',
      );
      expect(
        client.pageRequests,
        isEmpty,
        reason: 'pass two never runs without an approved outline',
      );
      final jobBody = await readJob(testServer, token, jobId);
      final error = jobBody['error']! as Map<String, Object?>;
      expect(error['code'], 'invalid_model_output');
      testServer.expectEmptyLibrary();
    });
  });

  test(
    'a retry after one malformed answer still completes the story',
    () async {
      final printedCodes = <String>[];
      var pageCalls = 0;
      final client = FakeOllamaStoryClient((request, cancellation) async {
        if (isOutlineRequest(request)) {
          return ollamaEnvelope(outlinePayload(pageCount: 6));
        }
        pageCalls++;
        return ollamaEnvelope(
          pageCalls == 1 ? 'not a story at all' : storyPayload(pageCount: 6),
        );
      });
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final jobId = await startJob(testServer, token);
      final settled = await testServer.server.awaitStoryJob(jobId);

      expect(settled.status, GenerationJobStatus.completed);
      expect(client.outlineRequests, hasLength(1));
      expect(client.pageRequests, hasLength(2));
      expect(testServer.countRows('stories'), 1);
      expect(testServer.countRows('story_pages'), 6);
    },
  );

  test('the hero appearance sheet reaches every stored scene', () async {
    const appearance =
        'short curly black hair, mustard-yellow raincoat, red boots, '
        'carries a small brass lantern';
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      outline: outlinePayload(pageCount: 6, heroAppearance: appearance),
      story: storyPayload(pageCount: 6),
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(testServer, token);
    final settled = await testServer.server.awaitStoryJob(jobId);
    expect(settled.status, GenerationJobStatus.completed);

    final scenes = testServer.library.database
        .select('SELECT scene_description FROM story_pages ORDER BY page_index')
        .map((row) => row['scene_description']! as String)
        .toList();
    expect(scenes, hasLength(6));
    for (final scene in scenes) {
      expect(
        scene,
        contains(appearance),
        reason: 'every page must draw the same child in the same clothes',
      );
      expect(
        scene,
        startsWith('A child on a moonlit beach'),
        reason: 'the scene itself still leads',
      );
    }
  });

  test('the saved preferences of a child reach both prompts', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      story: storyPayload(pageCount: 6),
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(
      testServer,
      token,
      body: generateRequestBody()
        ..['favoriteTopics'] = 'sea turtles and paper boats'
        ..['recurringWorld'] = 'the Lantern Harbour',
    );
    final settled = await testServer.server.awaitStoryJob(jobId);
    expect(settled.status, GenerationJobStatus.completed);

    for (final call in client.requests) {
      expect(call.prompt, contains('sea turtles and paper boats'));
      expect(call.prompt, contains('the Lantern Harbour'));
    }
  });

  test('only a lot of text widens the context, for both passes', () async {
    for (final (amount, sentences, window) in <(String?, String, int?)>[
      (null, '3 to 5', null),
      ('little', '1 to 2', null),
      ('lots', '6 to 9', 8192),
    ]) {
      final printedCodes = <String>[];
      final client = FakeOllamaStoryClient.writing(
        story: storyPayload(pageCount: 6),
        outline: outlinePayload(pageCount: 6),
      );
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final jobId = await startJob(
        testServer,
        token,
        body: generateRequestBody()..['textAmount'] = amount,
      );
      final settled = await testServer.server.awaitStoryJob(jobId);

      expect(settled.status, GenerationJobStatus.completed);
      expect(client.requests, hasLength(2));
      expect(client.requests.last.prompt, contains(sentences));
      for (final call in client.requests) {
        final options = call.toJson()['options']! as Map<String, Object?>;
        expect(options['num_ctx'], window);
      }
    }
  });

  test('a confirmed name spelling is the only name both passes see', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      story: storyPayload(
        title: 'مليكة وفوانيس البحر',
        pageCount: 6,
        text: (pageNumber) =>
            'أشعلت مليكة فانوسًا صغيرًا على الشاطئ، وابتسمت للبحر، '
            'ثم جلست تنتظر أن يضيء الليل كله.',
      ),
      outline: outlinePayload(
        pageCount: 6,
        title: 'مليكة وفوانيس البحر',
        lessonMoment: 'تُطلب من مليكة أن تشارك فانوسها الوحيد مع طفل أصغر.',
        summary: (pageNumber) =>
            'تقترب مليكة خطوة أخرى من الفوانيس على الشاطئ.',
      ),
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(
      testServer,
      token,
      body: generateRequestBody(heroName: 'Malika', languageCode: 'ar')
        ..['heroNameSpelling'] = 'مليكة',
    );
    final settled = await testServer.server.awaitStoryJob(jobId);

    expect(settled.status, GenerationJobStatus.completed);
    expect(client.outlineRequests, hasLength(1));
    expect(client.pageRequests, hasLength(1));
    for (final call in <OllamaGenerateRequest>[
      ...client.outlineRequests,
      ...client.pageRequests,
    ]) {
      expect(call.prompt, contains('- Name: مليكة'));
      expect(call.prompt, contains('letter for letter, every single'));
      expect(
        call.prompt,
        isNot(contains('Malika')),
        reason: 'the Latin spelling never reaches an Arabic book',
      );
    }
  });

  test(
    'a spelled Arabic story refuses a Latin word it used to allow',
    () async {
      final printedCodes = <String>[];
      final client = FakeOllamaStoryClient.writing(
        story: storyPayload(
          title: 'مليكة وفوانيس البحر',
          pageCount: 6,
          // One Latin word in six pages: under the 5% tolerance, and refused
          // anyway now that the family confirmed how the name is written.
          text: (pageNumber) =>
              'أشعلت Malika فانوسًا صغيرًا على الشاطئ، وابتسمت للبحر، '
              'ثم جلست تنتظر أن يضيء الليل كله.',
        ),
        outline: outlinePayload(
          pageCount: 6,
          title: 'مليكة وفوانيس البحر',
          lessonMoment: 'تُطلب من مليكة أن تشارك فانوسها الوحيد مع طفل أصغر.',
          summary: (pageNumber) =>
              'تقترب مليكة خطوة أخرى من الفوانيس على الشاطئ.',
        ),
      );
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final jobId = await startJob(
        testServer,
        token,
        body: generateRequestBody(heroName: 'Malika', languageCode: 'ar')
          ..['heroNameSpelling'] = 'مليكة',
      );
      final settled = await testServer.server.awaitStoryJob(jobId);

      expect(settled.status, GenerationJobStatus.failed);
      expect(settled.failure?.code, GenerationFailureCode.invalidModelOutput);
      testServer.expectEmptyLibrary();
    },
  );

  test('a request without preferences says nothing about them', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      story: storyPayload(pageCount: 6),
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(testServer, token);
    await testServer.server.awaitStoryJob(jobId);

    for (final call in client.requests) {
      expect(call.prompt, isNot(contains('recurring story world')));
      expect(call.prompt, isNot(contains('Things Nour loves')));
    }
  });

  test(
    'an unreachable Ollama fails the job and leaves the library alone',
    () async {
      final printedCodes = <String>[];
      final client = FakeOllamaStoryClient.failing(
        const SocketException('Connection refused.'),
      );
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final jobId = await startJob(testServer, token);
      final settled = await testServer.server.awaitStoryJob(jobId);

      expect(settled.status, GenerationJobStatus.failed);
      final jobBody = await readJob(testServer, token, jobId);
      final error = jobBody['error']! as Map<String, Object?>;
      expect(error['code'], 'ollama_unavailable');
      expect(
        client.requests,
        hasLength(1),
        reason: 'a down server is not retried',
      );
      expect(client.unloadRequests, hasLength(1));
      expect(client.allRequests.last, isA<OllamaUnloadRequest>());
      testServer.expectEmptyLibrary();
    },
  );

  test('an unload failure does not change a completed job', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      story: storyPayload(pageCount: 6),
      unloadResponder: (request) async {
        throw const SocketException('Unload failed.');
      },
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(testServer, token);
    final settled = await testServer.server.awaitStoryJob(jobId);

    expect(settled.status, GenerationJobStatus.completed);
    expect(client.unloadRequests, hasLength(1));
    expect(testServer.countRows('stories'), 1);
  });

  test('a generation timeout fails the job with a typed error', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.failing(
      TimeoutException('Ollama did not answer.', const Duration(minutes: 10)),
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(testServer, token);
    final settled = await testServer.server.awaitStoryJob(jobId);

    expect(settled.status, GenerationJobStatus.failed);
    final jobBody = await readJob(testServer, token, jobId);
    final error = jobBody['error']! as Map<String, Object?>;
    expect(error['code'], 'ollama_timeout');
    testServer.expectEmptyLibrary();
  });

  test('a queued job can be cancelled before it ever reaches Ollama', () async {
    final printedCodes = <String>[];
    final gate = _GatedOllamaCall(storyPayload(pageCount: 6));
    final client = FakeOllamaStoryClient(gate.call);
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final runningJobId = await startJob(testServer, token);
    await gate.started.future;
    final queuedJobId = await startJob(
      testServer,
      token,
      expectedQueuePosition: 2,
    );

    final (cancelStatus, cancelBody) = await callJson(
      testServer.handler,
      'POST',
      '/stories/jobs/$queuedJobId/cancel',
      headers: authHeaders(token),
    );
    expect(cancelStatus, 200, reason: 'body was $cancelBody');
    expect(cancelBody['status'], 'cancelled');

    gate.release.complete();
    await testServer.server.awaitStoryJob(runningJobId);
    final cancelled = await testServer.server.awaitStoryJob(queuedJobId);

    expect(cancelled.status, GenerationJobStatus.cancelled);
    expect(
      client.requests,
      hasLength(2),
      reason:
          'only the running job planned and wrote; the cancelled one '
          'never called the model',
    );
    expect(testServer.countRows('stories'), 1);
    expect(testServer.countRows('story_pages'), 6);
  });

  test('cancelling the running job stores nothing and is idempotent', () async {
    final printedCodes = <String>[];
    final gate = _GatedOllamaCall(storyPayload(pageCount: 6));
    final client = FakeOllamaStoryClient(gate.call);
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final jobId = await startJob(testServer, token);
    await gate.started.future;

    final (cancelStatus, cancelBody) = await callJson(
      testServer.handler,
      'POST',
      '/stories/jobs/$jobId/cancel',
      headers: authHeaders(token),
    );
    expect(cancelStatus, 200, reason: 'body was $cancelBody');
    expect(cancelBody['status'], 'cancelled');

    final settled = await testServer.server.awaitStoryJob(jobId);
    expect(settled.status, GenerationJobStatus.cancelled);
    expect(client.unloadRequests, hasLength(1));
    expect(client.allRequests.last, isA<OllamaUnloadRequest>());
    testServer.expectEmptyLibrary();

    final (repeatStatus, repeatBody) = await callJson(
      testServer.handler,
      'POST',
      '/stories/jobs/$jobId/cancel',
      headers: authHeaders(token),
    );
    expect(repeatStatus, 200);
    expect(repeatBody['status'], 'cancelled');

    final jobBody = await readJob(testServer, token, jobId);
    expect(jobBody['status'], 'cancelled');
    expect(jobBody.containsKey('story'), isFalse);
  });

  test('a second job waits its turn and reports its queue position', () async {
    final printedCodes = <String>[];
    final gate = _GatedOllamaCall(storyPayload(pageCount: 6));
    final client = FakeOllamaStoryClient(gate.call);
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final firstJobId = await startJob(testServer, token);
    await gate.started.future;
    final secondJobId = await startJob(
      testServer,
      token,
      expectedQueuePosition: 2,
    );

    final queuedBody = await readJob(testServer, token, secondJobId);
    expect(queuedBody['status'], 'queued');
    expect(queuedBody['queuePosition'], 2);
    final runningBody = await readJob(testServer, token, firstJobId);
    expect(runningBody['status'], 'generating');
    expect(runningBody.containsKey('queuePosition'), isFalse);
    expect(
      client.requests,
      hasLength(1),
      reason: 'only one generation runs at a time',
    );

    gate.release.complete();
    final first = await testServer.server.awaitStoryJob(firstJobId);
    final second = await testServer.server.awaitStoryJob(secondJobId);

    expect(first.status, GenerationJobStatus.completed);
    expect(second.status, GenerationJobStatus.completed);
    expect(
      client.requests,
      hasLength(4),
      reason: 'two stories, each planned once and written once',
    );
    expect(testServer.countRows('stories'), 2);
    expect(testServer.countRows('story_pages'), 12);
    expect(testServer.countRows('illustrations'), 12);
    expect(
      testServer.countRows('profiles'),
      1,
      reason: 'the profile row is upserted, not duplicated',
    );
  });

  test('a device cannot read or cancel another device\'s job', () async {
    final printedCodes = <String>[];
    final client = FakeOllamaStoryClient.writing(
      story: storyPayload(pageCount: 6),
    );
    final testServer = await createTestServer(
      ollamaClient: client,
      notifyCode: printedCodes.add,
    );
    addTearDown(testServer.close);
    final ownerToken = await pairDevice(testServer, printedCodes);
    final otherToken = await pairDevice(
      testServer,
      printedCodes,
      deviceName: 'Second phone',
    );

    final jobId = await startJob(testServer, ownerToken);
    await testServer.server.awaitStoryJob(jobId);

    final (readStatus, readBody) = await callJson(
      testServer.handler,
      'GET',
      '/stories/jobs/$jobId',
      headers: authHeaders(otherToken),
    );
    expect(readStatus, 404);
    expect(errorCode(readBody), ApiErrorCode.jobNotFound);

    final (cancelStatus, cancelBody) = await callJson(
      testServer.handler,
      'POST',
      '/stories/jobs/$jobId/cancel',
      headers: authHeaders(otherToken),
    );
    expect(cancelStatus, 404);
    expect(errorCode(cancelBody), ApiErrorCode.jobNotFound);

    final ownerBody = await readJob(testServer, ownerToken, jobId);
    expect(ownerBody['status'], 'completed');
  });

  test('every generation endpoint requires a device token', () async {
    final testServer = await createTestServer();
    addTearDown(testServer.close);

    final calls = <(String, String, Object?)>[
      ('POST', '/stories/generate', jsonEncode(generateRequestBody())),
      ('GET', '/stories/jobs/any-job', null),
      ('POST', '/stories/jobs/any-job/cancel', null),
    ];
    for (final (method, path, body) in calls) {
      final (status, response) = await callJson(
        testServer.handler,
        method,
        path,
        body: body,
      );
      expect(status, 401, reason: '$method $path must require auth');
      expect(errorCode(response), ApiErrorCode.unauthorized);

      final (badTokenStatus, badTokenBody) = await callJson(
        testServer.handler,
        method,
        path,
        headers: authHeaders('not-a-real-token'),
        body: body,
      );
      expect(badTokenStatus, 401, reason: '$method $path rejects bad tokens');
      expect(errorCode(badTokenBody), ApiErrorCode.unauthorized);
    }
  });

  test('unknown job ids are reported as not found', () async {
    final printedCodes = <String>[];
    final testServer = await createTestServer(notifyCode: printedCodes.add);
    addTearDown(testServer.close);
    final token = await pairDevice(testServer, printedCodes);

    final (readStatus, readBody) = await callJson(
      testServer.handler,
      'GET',
      '/stories/jobs/does-not-exist',
      headers: authHeaders(token),
    );
    expect(readStatus, 404);
    expect(errorCode(readBody), ApiErrorCode.jobNotFound);

    final (cancelStatus, cancelBody) = await callJson(
      testServer.handler,
      'POST',
      '/stories/jobs/does-not-exist/cancel',
      headers: authHeaders(token),
    );
    expect(cancelStatus, 404);
    expect(errorCode(cancelBody), ApiErrorCode.jobNotFound);
  });

  test(
    'invalid generation requests are rejected before anything is queued',
    () async {
      final printedCodes = <String>[];
      final client = FakeOllamaStoryClient.writing(
        story: storyPayload(pageCount: 6),
      );
      final testServer = await createTestServer(
        ollamaClient: client,
        notifyCode: printedCodes.add,
      );
      addTearDown(testServer.close);
      final token = await pairDevice(testServer, printedCodes);

      final invalidBodies = <String, Map<String, Object?>>{
        'page count': generateRequestBody(pageCount: 7),
        'language': generateRequestBody(languageCode: 'de'),
        'gender': generateRequestBody(genderContext: 'unspecified'),
        'age': generateRequestBody(ageYears: 0),
        'style': generateRequestBody(illustrationStyle: 'photoreal'),
        'favorite topics': generateRequestBody()
          ..['favoriteTopics'] = 'a' * 241,
        'recurring world': generateRequestBody()..['recurringWorld'] = 7,
        'text amount': generateRequestBody()..['textAmount'] = 'endless',
      };
      for (final entry in invalidBodies.entries) {
        final body = Map<String, Object?>.of(entry.value);
        final (status, response) = await callJson(
          testServer.handler,
          'POST',
          '/stories/generate',
          headers: authHeaders(token),
          body: jsonEncode(body),
        );
        expect(status, 400, reason: 'invalid ${entry.key} must be rejected');
        expect(errorCode(response), ApiErrorCode.invalidField);
      }

      final missingHeroName = generateRequestBody()..remove('heroName');
      final (status, response) = await callJson(
        testServer.handler,
        'POST',
        '/stories/generate',
        headers: authHeaders(token),
        body: jsonEncode(missingHeroName),
      );
      expect(status, 400);
      expect(errorCode(response), ApiErrorCode.invalidField);

      expect(client.requests, isEmpty);
      testServer.expectEmptyLibrary();
    },
  );
}
