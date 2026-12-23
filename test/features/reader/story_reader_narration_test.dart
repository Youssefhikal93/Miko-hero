import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/features/reader/reader_turn_prompt.dart';

import '../../support/seeded_device.dart';

/// Verifies what a reader sees while a story is being narrated to them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: <StoryBook>[_story()],
      activeProfileId: 'miko',
    );
  });

  testWidgets('starting narration highlights the first spoken sentence', (
    tester,
  ) async {
    final voice = _FakeVoice();
    await _pumpReader(tester, voice);

    expect(_highlighted(tester), isNull);

    await tester.tap(find.byTooltip('Play narration'));
    await tester.pumpAndSettle();

    expect(_highlighted(tester), 'Miko woke up.');
    expect(find.byTooltip('Pause narration'), findsOneWidget);
    expect(find.byTooltip('Stop narration'), findsOneWidget);

    voice.finishUtterance();
    await tester.pumpAndSettle();

    expect(_highlighted(tester), 'The garden glowed.');
  });

  testWidgets('pausing keeps the sentence and resuming speaks it again', (
    tester,
  ) async {
    final voice = _FakeVoice();
    await _pumpReader(tester, voice);
    await tester.tap(find.byTooltip('Play narration'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pause narration'));
    await tester.pumpAndSettle();

    expect(_highlighted(tester), 'Miko woke up.');
    expect(find.byTooltip('Continue narration'), findsOneWidget);
    expect(voice.spokenText, <String>['Miko woke up.']);

    await tester.tap(find.byTooltip('Continue narration'));
    await tester.pumpAndSettle();

    expect(voice.spokenText, <String>['Miko woke up.', 'Miko woke up.']);
    expect(find.byTooltip('Pause narration'), findsOneWidget);
  });

  testWidgets('stopping clears the highlight and hides the stop control', (
    tester,
  ) async {
    final voice = _FakeVoice();
    await _pumpReader(tester, voice);
    await tester.tap(find.byTooltip('Play narration'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Stop narration'));
    await tester.pumpAndSettle();

    expect(_highlighted(tester), isNull);
    expect(find.byTooltip('Stop narration'), findsNothing);
    expect(find.byTooltip('Play narration'), findsOneWidget);
  });

  testWidgets('narration leaves the reader once no voice is certain', (
    tester,
  ) async {
    final voice = _FakeVoice()..answer = Completer<bool>();
    await _pumpReader(tester, voice);

    expect(find.byTooltip('Play narration'), findsOneWidget);
    expect(find.byTooltip('Sleep timer'), findsOneWidget);

    voice.answer!.complete(false);
    await tester.pumpAndSettle();

    expect(voice.askedFor, <AppLanguage>[AppLanguage.english]);
    expect(find.byTooltip('Play narration'), findsNothing);
    expect(find.byTooltip('Reading speed'), findsNothing);
    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 2'), findsOneWidget);
  });

  testWidgets('taking turns can be chosen and started without a voice', (
    tester,
  ) async {
    final voice = _FakeVoice()..answer = (Completer<bool>()..complete(false));
    await _pumpReader(tester, voice);
    expect(find.byTooltip('Play narration'), findsNothing);

    await _chooseTakeTurns(tester);
    await tester.tap(find.byTooltip('Play narration'));
    await tester.pumpAndSettle();

    expect(find.byType(ReaderTurnPrompt), findsOneWidget);
    expect(voice.spoken, isEmpty);
  });

  testWidgets('the turn card stays clear of the page on a small phone', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 667)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final voice = _FakeVoice()..answer = (Completer<bool>()..complete(false));
    await _pumpReader(tester, voice);
    await _chooseTakeTurns(tester);
    await tester.tap(find.byTooltip('Play narration'));
    await tester.pumpAndSettle();

    final card = find.byType(ReaderTurnPrompt);
    final page = find.byType(PageView);
    final goOn = find.byKey(const ValueKey<String>('reader-turn-go-on'));
    expect(
      tester.getRect(card).top,
      greaterThanOrEqualTo(tester.getRect(page).bottom),
    );
    // The control bar already has the button, so the page keeps the room.
    expect(goOn, findsNothing);
    expect(find.text('Go on'), findsOneWidget);
    expect(tester.getSize(card).height, lessThan(64));

    await tester.tap(find.byTooltip('Hide the buttons'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(card).top,
      greaterThanOrEqualTo(tester.getRect(page).bottom),
    );
    await tester.tap(goOn);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show the buttons'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 of 2'), findsOneWidget);
  });

  testWidgets('the narration dialog offers a sleep timer', (tester) async {
    final voice = _FakeVoice();
    await _pumpReader(tester, voice);

    await tester.tap(find.byTooltip('Sleep timer'));
    await tester.pumpAndSettle();

    expect(find.text('Sleep timer'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
  });

  testWidgets('choosing to take turns starts over from this page', (
    tester,
  ) async {
    final voice = _FakeVoice();
    await _pumpReader(tester, voice);
    await tester.tap(find.byTooltip('Play narration'));
    await tester.pumpAndSettle();

    await _chooseTakeTurns(tester);

    // The old queue would have read the reader's own page aloud.
    expect(find.byTooltip('Play narration'), findsOneWidget);
    expect(_highlighted(tester), isNull);
  });
}

/// Opens the reader on the seeded story with a controllable device voice.
Future<void> _pumpReader(WidgetTester tester, _FakeVoice voice) {
  return pumpApp(
    tester,
    route: '/story/story-1',
    overrides: [narrationServiceProvider.overrideWithValue(voice)],
  );
}

/// Switches taking turns on in the reader's narration dialog.
Future<void> _chooseTakeTurns(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Sleep timer'));
  await tester.pumpAndSettle();
  final turns = find.byKey(const ValueKey<String>('read-together-take-turns'));
  await tester.ensureVisible(turns);
  await tester.tap(turns);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Apply'));
  await tester.pumpAndSettle();
}

/// Reads the sentence the reader is currently tinting, if any.
String? _highlighted(WidgetTester tester) {
  final prose = tester.widget<Text>(
    find.byKey(const ValueKey<String>('story-prose')),
  );
  String? highlighted;
  prose.textSpan?.visitChildren((span) {
    if (span is TextSpan && span.style?.backgroundColor != null) {
      highlighted = span.text;
      return false;
    }
    return true;
  });
  return highlighted;
}

/// One approved two-page book whose sentences are easy to assert on.
StoryBook _story() {
  return book(
    profileId: 'miko',
    pages: <StoryPage>[
      storyPage(1, 'Miko woke up. The garden glowed.'),
      storyPage(2, 'She ran outside. The stars sang.', scene: 'singing stars'),
    ],
  );
}

/// Device voice whose utterances complete only when the test says so.
class _FakeVoice implements NarrationService {
  /// Requests handed to the platform boundary, in the order they arrived.
  final spoken = <NarrationRequest>[];

  /// Languages the reader asked about, in order.
  final askedFor = <AppLanguage>[];

  /// Withheld answer about the device's voices, or null to say yes at once.
  Completer<bool>? answer;

  Completer<void>? _utterance;

  /// Text of every request, which is what sentence order is asserted on.
  List<String> get spokenText {
    return spoken.map((request) => request.text).toList(growable: false);
  }

  @override
  /// Reports an installed voice unless the test holds the answer back.
  Future<bool> supports(AppLanguage language) async {
    askedFor.add(language);
    return await answer?.future ?? true;
  }

  @override
  /// Holds the utterance open until [finishUtterance] reports completion.
  Future<void> speak(NarrationRequest request) {
    spoken.add(request);
    final utterance = Completer<void>();
    _utterance = utterance;
    return utterance.future;
  }

  @override
  /// Accepts cancellation without completing the outstanding utterance.
  Future<void> stop() async {}

  /// Completes the pending utterance the way a real engine reports it.
  void finishUtterance() {
    final utterance = _utterance;
    _utterance = null;
    utterance?.complete();
  }
}
