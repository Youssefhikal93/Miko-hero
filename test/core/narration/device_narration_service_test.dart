import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/narration/device_narration_service.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_voice.dart';

/// Verifies voice lookup and selection against a scripted speech plugin.
///
/// Widget tests are used for their clock, which makes the bounded wait instant.
void main() {
  testWidgets('voices that load late are still found', (tester) async {
    final engine = _FakeEngine(tester);
    final service = DeviceNarrationService(FlutterTts());

    bool? supported;
    unawaited(
      service.supports(AppLanguage.arabic).then((answer) => supported = answer),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(supported, isNull);

    // A browser may list its built-in voices before the rest.
    engine.voices = <Map<String, String>>[_david];
    await tester.pump(const Duration(milliseconds: 500));
    expect(supported, isNull);

    engine.voices = <Map<String, String>>[_david, _salma];
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(supported, isTrue);
  });

  testWidgets('the wait for a voice ends after two seconds', (tester) async {
    for (final voices in <List<Map<String, String>>>[
      <Map<String, String>>[],
      <Map<String, String>>[_david],
    ]) {
      _FakeEngine(tester).voices = voices;
      final service = DeviceNarrationService(FlutterTts());

      bool? supported;
      unawaited(
        service.supports(AppLanguage.somali).then((answer) {
          supported = answer;
        }),
      );
      for (var step = 0; step < 21; step++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(supported, isFalse);
    }
  });

  testWidgets('a regional voice is selected exactly as the engine named it', (
    tester,
  ) async {
    final engine = _FakeEngine(tester)
      ..voices = <Map<String, String>>[_david, _salma];
    final service = DeviceNarrationService(FlutterTts());

    unawaited(service.speak(_request(AppLanguage.arabic)));
    await tester.pump();

    expect(engine.called('setLanguage'), <Object?>['ar_EG']);
    expect(engine.called('setVoice'), <Object?>[_salma]);
    expect(engine.called('speak'), <Object?>['Hello.']);
    expect(
      engine.methods.indexOf('setLanguage'),
      lessThan(engine.methods.indexOf('setVoice')),
    );
  });

  testWidgets('a browser voice is online only when the browser says so', (
    tester,
  ) async {
    const susan = <String, String>{'name': 'Susan', 'locale': 'en-GB'};
    final engine = _FakeEngine(tester)
      ..voices = <Map<String, String>>[_david, susan];
    final service = DeviceNarrationService(
      FlutterTts(),
      onlineVoices: () => <VoiceKey>{(name: 'David', locale: 'en-US')},
    );

    unawaited(service.speak(_request(AppLanguage.english)));
    await tester.pump();
    expect(engine.called('setVoice'), <Object?>[susan]);
  });

  testWidgets('normal speed is natural speech on every platform', (
    tester,
  ) async {
    for (final (inBrowser, rates) in <(bool, List<double>)>[
      (false, <double>[0.35, 0.5, 0.65]),
      (true, <double>[0.7, 1, 1.3]),
    ]) {
      final engine = _FakeEngine(tester)
        ..voices = <Map<String, String>>[_david];
      final service = DeviceNarrationService(
        FlutterTts(),
        inBrowser: inBrowser,
      );
      for (final speed in NarrationSpeed.values) {
        unawaited(service.speak(_request(AppLanguage.english, speed: speed)));
        await tester.pump();
      }
      expect(engine.called('setSpeechRate'), rates);
    }
  });

  testWidgets('nothing is spoken without a voice of the language', (
    tester,
  ) async {
    final engine = _FakeEngine(tester)..voices = <Map<String, String>>[_david];
    final service = DeviceNarrationService(FlutterTts());

    Object? failure;
    unawaited(
      service.speak(_request(AppLanguage.arabic)).catchError((Object error) {
        failure = error;
      }),
    );
    for (var step = 0; step < 21; step++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(failure, isA<NarrationVoiceException>());
    expect(engine.called('setLanguage'), isEmpty);
    expect(engine.called('speak'), isEmpty);
  });

  testWidgets('a voice the engine lost fails instead of using another', (
    tester,
  ) async {
    final engine = _FakeEngine(tester)
      ..voices = <Map<String, String>>[_david]
      ..selectVoiceAnswer = 0;
    final service = DeviceNarrationService(FlutterTts());

    await expectLater(
      service.speak(_request(AppLanguage.english)),
      throwsA(isA<NarrationVoiceException>()),
    );
    expect(engine.called('speak'), isEmpty);
  });

  testWidgets('an engine that lists no voices is asked by language', (
    tester,
  ) async {
    final engine = _FakeEngine(tester)
      ..voices = null
      ..languages = <String>{'sv'};
    final service = DeviceNarrationService(FlutterTts());

    expect(await service.supports(AppLanguage.arabic), isFalse);
    expect(await service.supports(AppLanguage.swedish), isTrue);

    unawaited(service.speak(_request(AppLanguage.swedish)));
    await tester.pump();
    expect(engine.called('setLanguage'), <Object?>['sv-SE', 'sv']);
    expect(engine.called('setVoice'), isEmpty);
    expect(engine.called('speak'), <Object?>['Hello.']);
  });

  testWidgets('a voice failing mid-sentence ends the utterance with an error', (
    tester,
  ) async {
    final engine = _FakeEngine(tester)..voices = <Map<String, String>>[_david];
    final service = DeviceNarrationService(FlutterTts());

    Object? failure;
    unawaited(
      service.speak(_request(AppLanguage.english)).catchError((Object error) {
        failure = error;
      }),
    );
    await tester.pump();

    // The browser's own word for silencing the sentence before this one.
    await engine.report('interrupted');
    expect(failure, isNull);

    await engine.report('network');
    expect(failure, isA<NarrationSpeechException>());
  });

  testWidgets('silencing the device releases the utterance quietly', (
    tester,
  ) async {
    _FakeEngine(tester).voices = <Map<String, String>>[_david];
    final service = DeviceNarrationService(FlutterTts());

    var finished = false;
    unawaited(
      service.speak(_request(AppLanguage.english)).then((_) => finished = true),
    );
    await tester.pump();
    expect(finished, isFalse);

    await service.stop();
    await tester.pump();
    expect(finished, isTrue);
  });

  testWidgets('stopping cancels at once, even before a sentence began', (
    tester,
  ) async {
    final engine = _FakeEngine(tester)..voices = <Map<String, String>>[_david];
    var cancelled = 0;
    final service = DeviceNarrationService(
      FlutterTts(),
      cancelSpeech: () => cancelled++,
    );
    unawaited(service.speak(_request(AppLanguage.english)));
    await tester.pump();
    final before = (cancelled, engine.called('stop').length);

    // Leaving the reader cannot wait for the plugin's answer.
    unawaited(service.stop());
    expect(cancelled, before.$1 + 1);
    await tester.pump();
    expect(engine.called('stop'), hasLength(before.$2 + 1));
  });
}

const _david = <String, String>{'name': 'David', 'locale': 'en-US'};
const _salma = <String, String>{'name': 'Salma', 'locale': 'ar_EG'};

/// One short sentence in the language under test.
NarrationRequest _request(
  AppLanguage language, {
  NarrationSpeed speed = NarrationSpeed.normal,
}) {
  return NarrationRequest(text: 'Hello.', language: language, speed: speed);
}

/// The speech plugin's platform side, scripted through its method channel.
class _FakeEngine {
  /// Answers the plugin's calls for the length of one test.
  _FakeEngine(this._tester) {
    _tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      _answer,
    );
  }

  static const _channel = MethodChannel('flutter_tts');

  final WidgetTester _tester;
  final _calls = <MethodCall>[];

  /// What the engine lists, where null is an engine that cannot list voices.
  List<Map<String, String>>? voices = <Map<String, String>>[];

  /// Locales accepted by an engine that cannot list voices.
  Set<String> languages = <String>{};

  /// What selecting a voice reports; a browser reports nothing.
  int? selectVoiceAnswer;

  /// Every method called, in order.
  List<String> get methods => _calls.map((call) => call.method).toList();

  /// Arguments of each call to [method], in order.
  List<Object?> called(String method) {
    return <Object?>[
      for (final call in _calls)
        if (call.method == method) call.arguments,
    ];
  }

  /// Reports a speech error the way every platform does.
  Future<void> report(String error) async {
    await _tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(MethodCall('speak.onError', error)),
      (_) {},
    );
    await _tester.pump();
  }

  Future<Object?> _answer(MethodCall call) async {
    _calls.add(call);
    return switch (call.method) {
      'getVoices' => voices,
      'isLanguageAvailable' => languages.contains(call.arguments),
      'setLanguage' =>
        voices != null || languages.contains(call.arguments) ? 1 : 0,
      'setVoice' => selectVoiceAnswer,
      // Never answered, the way a sentence still being spoken is not.
      'speak' => Completer<Object?>().future,
      _ => 1,
    };
  }
}
