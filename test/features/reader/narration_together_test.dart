import 'dart:async';
import 'dart:ui' show VoidCallback;

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/narration/ambience/ambience.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/features/reader/narration_controller.dart';

/// Verifies reading together: turns, automatic page turns and quiet sound.
void main() {
  const book = <String>['One.', 'Two.', 'Three.', 'Four.'];

  group('taking turns', () {
    test('the voice reads a page, then waits for the reader', () async {
      final voice = _Voice();
      final turned = <int>[];
      final controller = NarrationController(voice)
        ..onPageChanged = turned.add
        ..setTakeTurns(value: true);

      unawaited(_start(controller, book));
      await _settle();
      expect(voice.spoken, <String>['One.']);

      await voice.finish();
      expect(controller.playback, NarrationPlayback.yourTurn);
      expect(controller.turnPage, 1);
      expect(turned, <int>[1]);
      expect(controller.currentCue, isNull);

      // Waiting is silent and has no timeout.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(voice.spoken, <String>['One.']);
      expect(controller.playback, NarrationPlayback.yourTurn);

      unawaited(controller.continueTurn());
      await _settle();
      expect(controller.playback, NarrationPlayback.playing);
      expect(voice.spoken, <String>['One.', 'Three.']);
      expect(turned, <int>[1, 2]);

      await voice.finish();
      expect(controller.turnPage, 3);
      await controller.continueTurn();
      expect(controller.playback, NarrationPlayback.idle);
    });

    test('a swipe to the voice page counts as going on', () async {
      final voice = _Voice();
      final controller = NarrationController(voice)..setTakeTurns(value: true);
      unawaited(_start(controller, book));
      await _settle();
      await voice.finish();

      await controller.handlePageChange(1);
      expect(controller.playback, NarrationPlayback.yourTurn);

      await controller.handlePageChange(2);
      await _settle();
      expect(controller.playback, NarrationPlayback.playing);
      expect(voice.spoken.last, 'Three.');
    });

    test('jumping anywhere else ends the reading', () async {
      final voice = _Voice();
      final controller = NarrationController(voice)..setTakeTurns(value: true);
      unawaited(_start(controller, book));
      await _settle();
      await voice.finish();

      await controller.handlePageChange(0);
      expect(controller.playback, NarrationPlayback.idle);
    });

    test('stop ends a waiting turn', () async {
      final voice = _Voice();
      final controller = NarrationController(voice)..setTakeTurns(value: true);
      unawaited(_start(controller, book));
      await _settle();
      await voice.finish();
      await controller.stop();
      expect(controller.playback, NarrationPlayback.idle);
      expect(controller.turnPage, isNull);
    });

    test('the sleep timer ends a waiting turn', () async {
      final voice = _Voice();
      late void Function() expire;
      final controller =
          NarrationController(
              voice,
              scheduleSleepTimer: (delay, onExpire) {
                expire = onExpire;
                return Timer(const Duration(days: 1), () {});
              },
            )
            ..setTakeTurns(value: true)
            ..setSleepTimer(NarrationSleepTimer.fiveMinutes);
      unawaited(_start(controller, book));
      await _settle();
      await voice.finish();
      expect(controller.playback, NarrationPlayback.yourTurn);

      expire();
      await _settle();
      expect(controller.playback, NarrationPlayback.idle);
    });

    test('with no voice it is a silent reading aid', () async {
      final voice = _Voice()..available = false;
      final turned = <int>[];
      var unavailable = 0;
      final controller = NarrationController(voice)
        ..onPageChanged = turned.add
        ..onUnavailable = (() => unavailable++)
        ..setTakeTurns(value: true);

      await _start(controller, book);
      expect(controller.playback, NarrationPlayback.yourTurn);
      expect(controller.turnPage, 0);
      expect(unavailable, 0);

      await controller.continueTurn();
      expect(controller.turnPage, 1);
      expect(turned, <int>[1]);
      expect(voice.spoken, isEmpty);

      await controller.continueTurn();
      await controller.continueTurn();
      expect(controller.turnPage, 3);
      await controller.continueTurn();
      expect(controller.playback, NarrationPlayback.idle);
    });

    test('without taking turns a missing voice still reports', () async {
      final voice = _Voice()..available = false;
      var unavailable = 0;
      final controller = NarrationController(voice)
        ..onUnavailable = () => unavailable++;
      await _start(controller, book);
      expect(unavailable, 1);
      expect(controller.playback, NarrationPlayback.idle);
    });
  });

  group('automatic page turns', () {
    test('turn the book once the spoken page has ended', () async {
      final voice = _Voice();
      final turned = <int>[];
      final controller = NarrationController(voice)
        ..onPageChanged = turned.add
        ..setAutoTurn(value: true);
      unawaited(_start(controller, book));
      await _settle();
      expect(turned, isEmpty);

      await voice.finish();
      expect(turned, <int>[1]);
      expect(controller.playback, NarrationPlayback.idle);
    });

    test('do nothing on the last page and when switched off', () async {
      final voice = _Voice();
      final turned = <int>[];
      final controller = NarrationController(voice)
        ..onPageChanged = turned.add
        ..setAutoTurn(value: true);
      unawaited(
        controller.start(
          pageTexts: book,
          pageIndex: 3,
          language: AppLanguage.english,
        ),
      );
      await _settle();
      await voice.finish();
      expect(turned, isEmpty);

      controller.setAutoTurn(value: false);
      unawaited(_start(controller, book));
      await _settle();
      await voice.finish();
      expect(turned, isEmpty);
    });

    test('pausing holds the page until the sentence is finished', () async {
      final voice = _Voice();
      final turned = <int>[];
      final controller = NarrationController(voice)
        ..onPageChanged = turned.add
        ..setAutoTurn(value: true);
      unawaited(_start(controller, book));
      await _settle();
      await controller.pause();
      await voice.finish();
      expect(turned, isEmpty);
      expect(controller.playback, NarrationPlayback.paused);
    });
  });

  group('background sound', () {
    test(
      'starts from a tap, ducks under the voice and stops with it',
      () async {
        final voice = _Voice();
        final sound = _Ambience();
        final controller = NarrationController(voice, ambience: sound)
          ..setAmbience(AmbienceSound.rain);
        expect(sound.playing, AmbienceSound.rain);
        expect(controller.ambienceRunning, isTrue);

        unawaited(_start(controller, book));
        await _settle();
        expect(sound.ducked, isTrue);

        await controller.pause();
        expect(sound.ducked, isFalse);
        expect(sound.playing, AmbienceSound.rain);

        controller.setAmbience(AmbienceSound.off);
        expect(sound.playing, isNull);
        expect(controller.ambienceRunning, isFalse);
      },
    );

    test('is not offered where the platform cannot make it', () {
      final sound = _Ambience()..supported = false;
      final controller = NarrationController(_Voice(), ambience: sound)
        ..setAmbience(AmbienceSound.waves);
      expect(controller.ambienceSupported, isFalse);
      expect(sound.playing, isNull);
      expect(controller.ambienceRunning, isFalse);
    });

    test('the sleep timer stops it even with no narration', () async {
      final sound = _Ambience();
      late void Function() expire;
      final controller =
          NarrationController(
              _Voice(),
              ambience: sound,
              scheduleSleepTimer: (delay, onExpire) {
                expire = onExpire;
                return Timer(const Duration(days: 1), () {});
              },
            )
            ..setSleepTimer(NarrationSleepTimer.tenMinutes)
            ..setAmbience(AmbienceSound.soft);
      expect(sound.playing, AmbienceSound.soft);

      expire();
      await _settle();
      expect(sound.playing, isNull);
      expect(controller.ambienceRunning, isFalse);
      expect(controller.ambience, AmbienceSound.soft);
    });

    test('a hidden tab stops it until the next tap', () async {
      final sound = _Ambience();
      final controller = NarrationController(_Voice(), ambience: sound)
        ..setAmbience(AmbienceSound.rain);
      sound.interrupt();
      expect(controller.ambienceRunning, isFalse);

      unawaited(_start(controller, book));
      await _settle();
      expect(sound.playing, AmbienceSound.rain);
      expect(controller.ambienceRunning, isTrue);
    });

    test('is suspended for a recording and returns with a reading', () async {
      final voice = _Voice();
      final sound = _Ambience();
      final controller = NarrationController(voice, ambience: sound)
        ..setSleepTimer(NarrationSleepTimer.tenMinutes)
        ..setAmbience(AmbienceSound.rain);
      expect(controller.remainingSleep, isNotNull);

      controller.suspendAmbience();
      expect(sound.playing, isNull);
      expect(controller.ambienceRunning, isFalse);
      expect(controller.remainingSleep, isNull);

      unawaited(_start(controller, book));
      await _settle();
      expect(sound.playing, AmbienceSound.rain);
      controller.dispose();
    });

    test('leaving the reader releases it', () async {
      final sound = _Ambience();
      NarrationController(_Voice(), ambience: sound)
        ..setAmbience(AmbienceSound.rain)
        ..dispose();
      expect(sound.disposed, isTrue);
      expect(sound.playing, isNull);
    });

    test('works on its own, without taking turns or turning pages', () async {
      final voice = _Voice();
      final sound = _Ambience();
      final turned = <int>[];
      final controller = NarrationController(voice, ambience: sound)
        ..onPageChanged = turned.add
        ..setAmbience(AmbienceSound.waves);
      unawaited(_start(controller, book));
      await _settle();
      await voice.finish();
      expect(turned, isEmpty);
      expect(controller.playback, NarrationPlayback.idle);
      expect(sound.playing, AmbienceSound.waves);
    });
  });
}

Future<void> _start(NarrationController controller, List<String> pages) {
  return controller.start(
    pageTexts: pages,
    pageIndex: 0,
    language: AppLanguage.english,
  );
}

Future<void> _settle() async {
  for (var pass = 0; pass < 4; pass++) {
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
    final utterance = Completer<void>();
    _utterance = utterance;
    return utterance.future;
  }

  @override
  Future<void> stop() async {}

  Future<void> finish() async {
    _utterance?.complete();
    _utterance = null;
    await _settle();
  }
}

class _Ambience implements AmbiencePlayer {
  bool supported = true;
  AmbienceSound? playing;
  bool ducked = false;
  bool disposed = false;
  VoidCallback? _interrupted;

  @override
  bool get isSupported => supported;

  @override
  set onInterrupted(VoidCallback? callback) => _interrupted = callback;

  @override
  void play(AmbienceSound sound) => playing = sound;

  @override
  void setDucked({required bool ducked}) => this.ducked = ducked;

  @override
  void stop() => playing = null;

  @override
  void dispose() {
    disposed = true;
    playing = null;
  }

  void interrupt() {
    playing = null;
    _interrupted?.call();
  }
}
