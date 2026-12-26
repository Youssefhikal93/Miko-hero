import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/features/reader/narration_controller.dart';

import '../../support/narration_clip_fakes.dart';

void main() {
  const pages = <String>['One. Two.', 'Three.'];

  test('a recorded page is played and a bare page uses the voice', () async {
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor(pages[0]));
    final player = FakeClipPlayer();
    final voice = _Voice();
    final controller = NarrationController(voice, player: player, clips: store)
      ..setScope(NarrationScope.remainingStory);
    await controller.loadClips('story-a', pages);
    expect(controller.hasClips, isTrue);

    unawaited(_start(controller, pages));
    await _settle();
    expect(player.played, hasLength(1));
    expect(voice.spoken, isEmpty);
    expect(controller.highlightedSentence(0), isNull);

    player.finish();
    await _settle();
    expect(voice.spoken, <String>['Three.']);
    voice.finish();
    await _settle();
    expect(controller.playback, NarrationPlayback.idle);
  });

  test('a recorded page needs no device voice', () async {
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor(pages[0]));
    final player = FakeClipPlayer();
    final controller = NarrationController(
      _Voice()..available = false,
      player: player,
      clips: store,
    );
    await controller.loadClips('story-a', pages);
    var unavailable = 0;
    controller.onUnavailable = () => unavailable++;

    unawaited(_start(controller, <String>[pages[0]]));
    await _settle();
    expect(player.played, hasLength(1));
    expect(unavailable, 0);
  });

  test('without a voice the recorded pages play up to the first gap', () async {
    const book = <String>['One.', 'Two.', 'Three.', 'Four.'];
    final store = InMemoryNarrationClipStore();
    for (final page in <int>[0, 1, 3]) {
      await store.write('story-a', page, clipFor(book[page]));
    }
    final player = FakeClipPlayer();
    var unavailable = 0;
    final controller =
        NarrationController(
            _Voice()..available = false,
            player: player,
            clips: store,
          )
          ..setScope(NarrationScope.remainingStory)
          ..onUnavailable = () => unavailable++;
    await controller.loadClips('story-a', book);

    unawaited(_start(controller, book));
    await _settle();
    player.finish();
    await _settle();
    expect(player.played, hasLength(2));
    player.finish();
    await _settle();
    expect(player.played, hasLength(2));
    expect(controller.playback, NarrationPlayback.idle);
    expect(unavailable, 0);
  });

  test('taking turns without a voice plays recordings, then waits', () async {
    const book = <String>['One.', 'Two.', 'Three.', 'Four.'];
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor(book[0]));
    final player = FakeClipPlayer();
    final controller = NarrationController(
      _Voice()..available = false,
      player: player,
      clips: store,
    )..setTakeTurns(value: true);
    await controller.loadClips('story-a', book);

    unawaited(_start(controller, book));
    await _settle();
    expect(player.played, hasLength(1));
    player.finish();
    await _settle();
    expect(controller.turnPage, 1);

    // Nothing can read page three aloud, so the reader has that one too.
    await controller.continueTurn();
    expect(controller.turnPage, 2);
    await controller.handlePageChange(3);
    expect(controller.turnPage, 3);
    await controller.continueTurn();
    expect(controller.playback, NarrationPlayback.idle);
  });

  test('a book with recordings unlocks the browser voice in the tap', () async {
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor(pages[0]));
    var unlocked = 0;
    final controller = NarrationController(
      _Voice(),
      player: FakeClipPlayer(),
      clips: store,
      unlockSpeech: () => unlocked++,
    )..primeAudio();
    expect(unlocked, 0);

    await controller.loadClips('story-a', pages);
    controller.primeAudio();
    expect(unlocked, 1);
  });

  test('an edited page does not play its old recording', () async {
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor('Old words.'));
    final player = FakeClipPlayer();
    final voice = _Voice();
    final controller = NarrationController(voice, player: player, clips: store);
    await controller.loadClips('story-a', pages);
    expect(controller.hasClips, isFalse);

    unawaited(_start(controller, pages));
    await _settle();
    expect(player.played, isEmpty);
    expect(voice.spoken, <String>['One.']);
  });

  test('a clip that cannot play falls back to the device voice', () async {
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor(pages[0]));
    final player = FakeClipPlayer()..failing = true;
    final voice = _Voice();
    final controller = NarrationController(voice, player: player, clips: store);
    await controller.loadClips('story-a', pages);

    unawaited(_start(controller, pages));
    await _settle();
    expect(voice.spoken, <String>['One. Two.']);
  });

  test(
    'stopping and leaving silence the recording and free the player',
    () async {
      final store = InMemoryNarrationClipStore();
      await store.write('story-a', 0, clipFor(pages[0]));
      final player = FakeClipPlayer();
      final controller = NarrationController(
        _Voice(),
        player: player,
        clips: store,
      );
      await controller.loadClips('story-a', pages);
      unawaited(_start(controller, pages));
      await _settle();

      await controller.pause();
      expect(player.stopped, greaterThan(0));
      controller.primeAudio();
      expect(player.primed, 1);
      controller.dispose();
      expect(player.disposed, isTrue);
    },
  );

  test('another story never receives these recordings', () async {
    final store = InMemoryNarrationClipStore();
    await store.write('story-a', 0, clipFor(pages[0]));
    final controller = NarrationController(
      _Voice(),
      player: FakeClipPlayer(),
      clips: store,
    );
    await controller.loadClips('story-b', pages);
    expect(controller.hasClips, isFalse);
  });
}

Future<void> _start(NarrationController controller, List<String> texts) {
  return controller.start(
    pageTexts: texts,
    pageIndex: 0,
    language: AppLanguage.english,
  );
}

Future<void> _settle() async {
  for (var i = 0; i < 6; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _Voice implements NarrationService {
  final spoken = <String>[];
  bool available = true;
  Completer<void>? _utterance;

  @override
  Future<bool> supports(AppLanguage language) async => available;

  @override
  Future<void> speak(NarrationRequest request) {
    spoken.add(request.text);
    _utterance = Completer<void>();
    return _utterance!.future;
  }

  @override
  Future<void> stop() async {}

  void finish() => _utterance?.complete();
}
