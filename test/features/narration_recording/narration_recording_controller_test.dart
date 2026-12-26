import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/features/narration_recording/narration_recording_controller.dart';

import '../../support/narration_clip_fakes.dart';

void main() {
  const pages = <String>['One.', 'Two.'];

  late FakeClipRecorder recorder;
  late FakeClipPlayer player;
  late InMemoryNarrationClipStore store;
  late NarrationRecordingController controller;

  setUp(() {
    recorder = FakeClipRecorder();
    player = FakeClipPlayer();
    store = InMemoryNarrationClipStore();
    controller = NarrationRecordingController(
      storyId: 'story-a',
      recorder: recorder,
      player: player,
      store: store,
      maxDuration: const Duration(seconds: 5),
    );
  });

  test('record, review, keep, replace and delete one page', () async {
    await controller.load(pages);
    await controller.startRecording(0);
    expect(controller.recordingPage, 0);
    expect(recorder.open, isTrue);

    await controller.stopRecording();
    expect(recorder.open, isFalse);
    expect(controller.take, isNotNull);
    expect(controller.hasRecording(0), isFalse);

    await controller.keepTake();
    expect(controller.hasRecording(0), isTrue);
    expect(controller.isOutdated(0), isFalse);
    expect(store.keys, <String>['story-a_0']);

    await controller.startRecording(0);
    await controller.stopRecording();
    await controller.discardTake();
    expect(controller.hasRecording(0), isTrue);

    await controller.delete(0);
    expect(controller.hasRecording(0), isFalse);
    expect(store.keys, isEmpty);
  });

  test('a refused microphone is explained and nothing stays open', () async {
    recorder.failure = ClipRecordingFailure.denied;
    await controller.startRecording(0);
    expect(controller.problem, NarrationRecordingProblem.denied);
    expect(controller.recordingPage, isNull);
    expect(recorder.open, isFalse);
  });

  test('leaving while the prompt is open releases the microphone', () async {
    recorder.prompt = Completer<void>();
    unawaited(controller.startRecording(0));
    await Future<void>.delayed(Duration.zero);
    controller.dispose();
    recorder.prompt!.complete();
    await Future<void>.delayed(Duration.zero);
    expect(recorder.open, isFalse);
    expect(recorder.cancelled, greaterThan(0));
  });

  test('hiding the page stops a recording in progress', () async {
    await controller.startRecording(1);
    controller.releaseMicrophone();
    expect(recorder.open, isFalse);
    expect(controller.recordingPage, isNull);
    expect(controller.take, isNull);
    expect(controller.problem, NarrationRecordingProblem.interrupted);
  });

  test('hiding the page with nothing recording reports no problem', () {
    controller.releaseMicrophone();
    expect(controller.problem, isNull);
  });

  test('a take stops by itself at the longest length', () async {
    final short = NarrationRecordingController(
      storyId: 'story-a',
      recorder: recorder,
      player: player,
      store: store,
      maxDuration: const Duration(milliseconds: 20),
    );
    await short.startRecording(0);
    await Future<void>.delayed(const Duration(milliseconds: 120));
    expect(short.recordingPage, isNull);
    expect(short.take, isNotNull);
    expect(recorder.open, isFalse);
    short.dispose();
  });

  test('a failed save keeps the take and says so', () async {
    await controller.load(pages);
    store.failWrites = true;
    await controller.startRecording(0);
    await controller.stopRecording();
    await controller.keepTake();
    expect(controller.problem, NarrationRecordingProblem.saveFailed);
    expect(controller.take, isNotNull);
  });

  test('a recording of changed text is reported as outdated', () async {
    await store.write('story-a', 0, clipFor('Old words.'));
    await controller.load(pages);
    expect(controller.hasRecording(0), isTrue);
    expect(controller.isOutdated(0), isTrue);
    expect(controller.currentCount, 0);
  });

  test('disposing releases both microphone and speaker', () async {
    await controller.startRecording(0);
    controller.dispose();
    expect(recorder.open, isFalse);
    expect(player.disposed, isTrue);
  });
}
