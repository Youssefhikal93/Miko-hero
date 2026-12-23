import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/narration/ambience/ambience.dart';
import 'package:miko_hero/core/narration/ambience/ambience_providers.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_providers.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/l10n/app_localizations_en.dart';

import '../../support/narration_clip_fakes.dart';
import '../../support/seeded_device.dart';

/// Verifies what the recording page does as the app loses and leaves focus.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final text = AppLocalizationsEn();

  setUp(() async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: <StoryBook>[book(profileId: 'miko', pageCount: 2)],
      activeProfileId: 'miko',
    );
  });

  testWidgets('losing focus keeps recording, leaving the screen says so', (
    tester,
  ) async {
    addTearDown(
      () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );
    final recorder = FakeClipRecorder();
    await pumpApp(
      tester,
      route: '/narration/story-1',
      overrides: [
        clipRecorderFactoryProvider.overrideWithValue(() => recorder),
        clipPlayerFactoryProvider.overrideWithValue(FakeClipPlayer.new),
      ],
    );
    final start = find.text(text.narrationRecordStart).first;
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    expect(recorder.open, isTrue);

    // What a browser reports when its own microphone prompt is answered.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(recorder.open, isTrue);
    expect(find.text(text.narrationRecordInterrupted), findsNothing);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(recorder.open, isFalse);
    expect(find.text(text.narrationRecordInterrupted), findsOneWidget);
  });

  testWidgets('opening it from a book silences the background sound', (
    tester,
  ) async {
    final sound = _Ambience();
    await pumpApp(
      tester,
      route: '/story/story-1',
      overrides: [
        narrationServiceProvider.overrideWithValue(_Voice()),
        ambiencePlayerFactoryProvider.overrideWithValue(() => sound),
        clipRecorderFactoryProvider.overrideWithValue(FakeClipRecorder.new),
        clipPlayerFactoryProvider.overrideWithValue(FakeClipPlayer.new),
      ],
    );
    await tester.tap(find.byTooltip(text.sleepTimer));
    await tester.pumpAndSettle();
    final rain = find.byKey(const ValueKey<String>('ambience-rain'));
    await tester.ensureVisible(rain);
    await tester.tap(rain);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.applyNarrationSettings));
    await tester.pumpAndSettle();
    expect(sound.playing, AmbienceSound.rain);

    await tester.tap(find.byTooltip(text.narrationRecordEntry));
    await tester.pumpAndSettle();
    expect(find.text(text.narrationRecordTitle), findsOneWidget);
    expect(sound.playing, isNull);
  });
}

/// Device voice that says nothing.
class _Voice implements NarrationService {
  @override
  Future<bool> supports(AppLanguage language) async => true;

  @override
  Future<void> speak(NarrationRequest request) async {}

  @override
  Future<void> stop() async {}
}

/// Background sound that only remembers what it was told.
class _Ambience implements AmbiencePlayer {
  AmbienceSound? playing;

  @override
  bool get isSupported => true;

  @override
  set onInterrupted(VoidCallback? callback) {}

  @override
  void play(AmbienceSound sound) => playing = sound;

  @override
  void setDucked({required bool ducked}) {}

  @override
  void stop() => playing = null;

  @override
  void dispose() => playing = null;
}
