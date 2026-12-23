import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/generation/demo_story_generator.dart';
import 'package:miko_hero/core/generation/story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/shared/app_icons.dart';

import '../support/seeded_device.dart';

/// Verifies localized application behavior from the user's point of view.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await seedDevice();
    appRouter.go('/');
  });

  testWidgets('first launch offers the first private child profile', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('This castle needs a hero!'), findsOneWidget);
    expect(find.text('Add a profile'), findsWidgets);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('Arabic interface applies right-to-left direction', (
    tester,
  ) async {
    await seedDevice(locale: AppLanguage.arabic.locale);

    await pumpApp(tester);

    final prompt = find.text('هذه القلعة تحتاج إلى بطل!');
    expect(prompt, findsOneWidget);
    expect(Directionality.of(tester.element(prompt)), TextDirection.rtl);
  });

  testWidgets('Somali selection keeps localized Material controls available', (
    tester,
  ) async {
    await pumpApp(tester);
    appRouter.go('/settings/family');
    await tester.pumpAndSettle();

    final languageSelector = find.byKey(
      const ValueKey<String>('app-language-en'),
    );
    await tester.tap(languageSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Somali').last);
    await tester.pumpAndSettle();

    final somaliTitle = find.text('Qoyska');
    expect(somaliTitle, findsOneWidget);
    expect(MaterialLocalizations.of(tester.element(somaliTitle)), isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile editor keeps the family drawer available', (
    tester,
  ) async {
    await pumpApp(tester);
    appRouter.go('/profiles/new');
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('bottom-navigation')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('My Kingdom'), findsWidgets);
    await tester.tap(find.text('My Kingdom').last);
    await tester.pumpAndSettle();

    expect(find.text('Pick your look and see your badges.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('bottom-navigation')),
      findsOneWidget,
    );
  });

  testWidgets(
    'the bottom bar names only the current page and marks it in the accent',
    (tester) async {
      await seedDevice(
        profiles: <ChildProfile>[_miko()],
        activeProfileId: 'miko',
      );
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      final bar = find.byKey(const ValueKey<String>('bottom-navigation'));
      expect(bar, findsOneWidget);
      _expectActivePill(tester, '/', accent: AppTheme.girlPink);

      for (final route in <String>[
        '/create',
        '/library',
        '/kingdom',
        '/settings',
        '/',
      ]) {
        await tester.tap(
          find.descendant(
            of: bar,
            matching: find.bySemanticsLabel(
              RegExp('^${_destinationLabels[route]}'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        _expectActivePill(tester, route, accent: AppTheme.girlPink);
      }
      semantics.dispose();
    },
  );

  testWidgets('each hero restores the custom color saved in My Kingdom', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[
        _miko(),
        child(
          id: 'abbas',
          name: 'Abbas',
          legacyAge: 9,
          gender: ChildGender.boy,
          themeColorValue: AppTheme.boyCyan.toARGB32(),
        ),
      ],
      activeProfileId: 'miko',
    );
    await pumpApp(tester, route: '/kingdom');

    final themeTitle = find.text('Kingdom color');
    expect(
      Theme.of(tester.element(themeTitle)).colorScheme.primary,
      AppTheme.girlPink,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('kingdom-profile-abbas')),
    );
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(themeTitle)).colorScheme.primary,
      AppTheme.boyCyan,
    );

    final customColorButton = find.text('Custom color');
    await tester.ensureVisible(customColorButton);
    await tester.tap(customColorButton);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(3));
    await tester.drag(find.byType(Slider).first, const Offset(90, 0));
    await tester.pump();
    await tester.tap(find.text('Use this color'));
    await tester.pumpAndSettle();
    final customColor = Theme.of(
      tester.element(themeTitle),
    ).colorScheme.primary;
    expect(customColor, isNot(AppTheme.boyCyan));

    final mikoProfile = find.byKey(
      const ValueKey<String>('kingdom-profile-miko'),
    );
    await tester.ensureVisible(mikoProfile);
    await tester.tap(mikoProfile);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(themeTitle)).colorScheme.primary,
      AppTheme.girlPink,
    );
    final abbasProfile = find.byKey(
      const ValueKey<String>('kingdom-profile-abbas'),
    );
    await tester.ensureVisible(abbasProfile);
    await tester.tap(abbasProfile);
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(themeTitle)).colorScheme.primary,
      customColor,
    );

    await tester.tap(find.text('Edit name and profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Abbas New');
    final saveProfileButton = find.text('Save profile');
    await tester.ensureVisible(saveProfileButton);
    await tester.tap(saveProfileButton);
    await tester.pumpAndSettle();
    expect(find.text('Abbas New hero'), findsWidgets);
    expect(
      Theme.of(tester.element(find.text('Kingdom color'))).colorScheme.primary,
      customColor,
    );
  });

  testWidgets('a legacy profile keeps its age until a birth date is chosen', (
    tester,
  ) async {
    // No birth date: the saved age is all this profile has ever carried.
    await seedDevice(
      profiles: <ChildProfile>[child()],
      activeProfileId: 'miko',
    );
    await pumpApp(tester, route: '/profiles/miko');

    expect(find.text('Age'), findsNothing);
    expect(
      find.text('Saved age: 7. Choose a birth date so it stays correct.'),
      findsOneWidget,
    );

    final pickBirthDateButton = find.text('Choose birth date').last;
    await tester.ensureVisible(pickBirthDateButton);
    await tester.pumpAndSettle();
    await tester.tap(pickBirthDateButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('7 years old'), findsOneWidget);
    final saveProfileButton = find.text('Save profile');
    await tester.ensureVisible(saveProfileButton);
    await tester.tap(saveProfileButton);
    await tester.pumpAndSettle();

    expect(find.text('7 years old'), findsOneWidget);
    expect(find.text('Miko hero'), findsWidgets);
  });

  testWidgets('selected child receives the story and a separate library tab', (
    tester,
  ) async {
    // No active child yet, and Abbas has never been given a Girl/Boy answer.
    await seedDevice(
      profiles: <ChildProfile>[
        child(),
        child(
          id: 'abbas',
          name: 'Abbas',
          legacyAge: 9,
          gender: ChildGender.unspecified,
        ),
      ],
    );
    final fixedTime = DateTime.utc(2026, 8, 17, 12);

    await pumpApp(
      tester,
      overrides: [
        storyGeneratorProvider.overrideWithValue(
          DemoStoryGenerator(
            latency: Duration.zero,
            currentTime: () => fixedTime,
          ),
        ),
      ],
    );
    await tester.ensureVisible(find.text('New story'));
    await tester.tap(find.text('New story'));
    await tester.pumpAndSettle();

    expect(find.text('Who is the hero'), findsOneWidget);
    final abbasCard = find.byKey(const ValueKey<String>('story-hero-abbas'));
    await tester.ensureVisible(abbasCard);
    await tester.tap(abbasCard);
    await tester.pumpAndSettle();
    expect(find.text('Is this hero a girl or a boy?'), findsOneWidget);
    await tester.tap(find.text('Boy'));
    await tester.pumpAndSettle();
    final storyTitle = find.text('New story');
    expect(
      Theme.of(tester.element(storyTitle)).colorScheme.primary,
      AppTheme.boyCyan,
    );
    await _nextStep(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-theme')),
      'a moon garden',
    );
    await _nextStep(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-moral')),
      'kindness',
    );
    await _nextStep(tester);
    final generateButton = find.text('Write the story');
    await tester.ensureVisible(generateButton);
    await tester.tap(generateButton);
    await tester.pumpAndSettle();

    expect(find.text('Review this story'), findsOneWidget);
    expect(find.text('Approve story'), findsOneWidget);
    final approveButton = find.text('Approve story');
    await tester.ensureVisible(approveButton);
    await tester.tap(approveButton);
    await tester.pumpAndSettle();
    expect(find.text('Page 1 of 6'), findsOneWidget);
    expect(find.text('DEMO'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.nextPage));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'He stepped forward with a curious heart and a very brave smile.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Abbas hero'), findsOneWidget);
    expect(find.text('Miko hero'), findsNothing);
    // The shelf opens on the child the app is reading as, which writing this
    // story made Abbas; Miko's empty shelf is one tap away in the pill.
    expect(find.text("a moon garden: Abbas's Adventure"), findsWidgets);
    await tester.tap(find.byKey(const ValueKey<String>('shelf-child-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('shelf-child-miko')));
    await tester.pumpAndSettle();
    expect(find.text("a moon garden: Abbas's Adventure"), findsNothing);
  });

  testWidgets('tap choices reach the controller as the existing request', (
    tester,
  ) async {
    await seedDevice(profiles: <ChildProfile>[child()]);
    final generator = _RecordingStoryGenerator();

    await pumpApp(
      tester,
      overrides: [storyGeneratorProvider.overrideWithValue(generator)],
    );
    appRouter.go('/create');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('story-hero-miko')));
    await tester.pumpAndSettle();
    expect(find.text('7 · Girl'), findsOneWidget);
    expect(find.text('Is this hero a girl or a boy?'), findsNothing);

    await _nextStep(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-theme')),
      'a moon garden',
    );
    await _nextStep(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-moral')),
      'kindness',
    );
    await _nextStep(tester);
    final eightPages = find.byKey(
      const ValueKey<String>('story-length-medium'),
    );
    await tester.ensureVisible(eightPages);
    await tester.tap(eightPages);
    await tester.pumpAndSettle();
    final lots = find.byKey(const ValueKey<String>('story-text-lots'));
    await tester.ensureVisible(lots);
    await tester.tap(lots);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('story-reading-time')), findsOne);
    final adventurous = find.byKey(
      const ValueKey<String>('story-mood-adventurous'),
    );
    await tester.ensureVisible(adventurous);
    await tester.tap(adventurous);
    await tester.pumpAndSettle();
    final swedish = find.byKey(const ValueKey<String>('story-language-sv'));
    await tester.ensureVisible(swedish);
    await tester.tap(swedish);
    await tester.pumpAndSettle();
    final submit = find.byKey(const ValueKey<String>('story-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(generator.requests, hasLength(1));
    final request = generator.requests.single;
    expect(request.profileId, 'miko');
    expect(request.heroName, 'Miko');
    expect(request.gender, ChildGender.girl);
    expect(request.theme, 'a moon garden');
    expect(request.moral, 'kindness');
    expect(request.presentation.length, StoryLength.medium);
    expect(request.presentation.textAmount, StoryTextAmount.lots);
    expect(request.presentation.mood, StoryMood.adventurous);
    expect(request.presentation.language, AppLanguage.swedish);
    expect(request.presentation.style, IllustrationStyle.pictureBook);
  });

  testWidgets('a first school day with a sibling is previewed and sent', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[
        child(),
        child(id: 'abbas', name: 'Abbas'),
      ],
    );
    final generator = _RecordingStoryGenerator();
    await pumpApp(
      tester,
      overrides: [storyGeneratorProvider.overrideWithValue(generator)],
    );
    appRouter.go('/create');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('story-hero-miko')));
    await tester.pumpAndSettle();
    await _nextStep(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-theme')),
      'a moon garden',
    );
    // Nobody is chosen at first; the event stays collapsed and optional.
    expect(
      find.byKey(const ValueKey<String>('story-person-name-sister')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('story-memory-event')),
      findsNothing,
    );
    final sister = find.byKey(const ValueKey<String>('story-person-sister'));
    await tester.ensureVisible(sister);
    await tester.tap(sister);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-person-name-sister')),
      'Lina',
    );
    final section = find.byKey(const ValueKey<String>('story-memory'));
    await tester.ensureVisible(section);
    await tester.tap(section);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-memory-event')),
      'The first day of school',
    );

    // Leaving the step and coming back keeps what was typed.
    await _nextStep(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-moral')),
      'kindness',
    );
    await _nextStep(tester);
    expect(find.textContaining('Event: The first day of school'), findsOne);
    expect(find.textContaining('Lina, Sister'), findsOne);
    final submit = find.byKey(const ValueKey<String>('story-submit'));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    final memory = generator.requests.single.prompt.memory;
    expect(memory.event, 'The first day of school');
    expect(memory.people.single.name, 'Lina');
    expect(memory.people.single.role, StoryPersonRole.sister);
    expect(memory.object, isEmpty);
  });

  testWidgets('the memory section fits a phone at double text size', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seedDevice(profiles: <ChildProfile>[child()]);
    await pumpApp(tester, route: '/create');
    final hero = find.byKey(const ValueKey<String>('story-hero-miko'));
    await tester.ensureVisible(hero);
    await tester.tap(hero);
    await tester.pumpAndSettle();
    await _nextStep(tester);
    for (final role in ['mother', 'father', 'sister', 'brother', 'friend']) {
      final chip = find.byKey(ValueKey<String>('story-person-$role'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }
    // A fifth person is not accepted.
    expect(
      find.byKey(const ValueKey<String>('story-person-name-friend')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('story-person-name-brother')),
      findsOne,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('each step waits for its answer, and going back keeps it', (
    tester,
  ) async {
    await seedDevice(profiles: <ChildProfile>[child()]);
    await pumpApp(tester, route: '/create');

    // No hero yet: the first question stays.
    await _nextStep(tester);
    expect(find.text('Who is the hero'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('story-hero-miko')));
    await tester.pumpAndSettle();
    await _nextStep(tester);
    expect(find.text('What happens'), findsOneWidget);

    // No adventure yet either.
    await _nextStep(tester);
    expect(find.text('What happens'), findsOneWidget);
    final world = find.byKey(const ValueKey<String>('world-1'));
    await tester.ensureVisible(world);
    await tester.tap(world);
    await tester.pumpAndSettle();
    await _nextStep(tester);

    final brave = find.byKey(const ValueKey<String>('lesson-2'));
    await tester.ensureVisible(brave);
    await tester.tap(brave);
    await tester.pumpAndSettle();
    await _nextStep(tester);
    expect(find.byKey(const ValueKey<String>('story-submit')), findsOneWidget);

    final back = find.byKey(const ValueKey<String>('story-previous-step'));
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey<String>('story-moral')),
          )
          .controller!
          .text,
      isNotEmpty,
    );

    // The header's arrow is one question back too, not a way to lose them all.
    final arrow = find.byIcon(AppIcons.back);
    await tester.ensureVisible(arrow);
    await tester.tap(arrow);
    await tester.pumpAndSettle();
    expect(find.text('What happens'), findsOneWidget);

    // Back at the first question the chosen hero still counts as an answer.
    await tester.ensureVisible(arrow);
    await tester.tap(arrow);
    await tester.pumpAndSettle();
    expect(find.text('Who is the hero'), findsOneWidget);
    await _nextStep(tester);
    expect(find.text('What happens'), findsOneWidget);
  });

  testWidgets('the header names the saved Local AI generator, never the demo', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      aiConnection: localAiConnection(),
    );

    await pumpApp(tester);
    appRouter.go('/create');
    await tester.pumpAndSettle();

    expect(find.text('New story'), findsOneWidget);
    expect(find.text('Local AI'), findsOneWidget);
    expect(find.text('Demo'), findsNothing);
  });
}

/// Moves the creation form on to its next question.
Future<void> _nextStep(WidgetTester tester) async {
  final next = find.byKey(const ValueKey<String>('story-next-step'));
  await tester.ensureVisible(next);
  await tester.tap(next);
  await tester.pumpAndSettle();
}

class _RecordingStoryGenerator implements StoryGenerator {
  final DemoStoryGenerator _delegate = DemoStoryGenerator(
    latency: Duration.zero,
    currentTime: _fixedGenerationTime,
  );

  final List<StoryRequest> requests = <StoryRequest>[];

  @override
  Future<StoryBook> generate(StoryRequest request) {
    requests.add(request);
    return _delegate.generate(request);
  }
}

DateTime _fixedGenerationTime() => DateTime.utc(2026, 8, 17, 12);

/// The girl profile whose saved kingdom color the application theme follows.
ChildProfile _miko() {
  return child(themeColorValue: AppTheme.girlPink.toARGB32());
}

/// English name every bottom destination keeps for accessibility tooling.
const _destinationLabels = <String, String>{
  '/': 'Home',
  '/create': 'Create',
  '/library': 'Library',
  '/kingdom': 'My Kingdom',
  '/settings': 'Settings',
};

/// Fails unless [route] alone prints its name, in a pill of the [accent].
void _expectActivePill(
  WidgetTester tester,
  String route, {
  required Color accent,
}) {
  for (final candidate in _destinationLabels.keys) {
    final button = find.byKey(ValueKey<String>('bottom-nav-$candidate'));
    expect(button, findsOneWidget);
    final name = find.descendant(
      of: button,
      matching: find.text(_destinationLabels[candidate]!),
    );
    final pill = tester.widget<AnimatedContainer>(
      find.descendant(of: button, matching: find.byType(AnimatedContainer)),
    );
    final wash = (pill.decoration! as BoxDecoration).gradient!.colors.first;
    if (candidate != route) {
      expect(name, findsNothing);
      expect(wash.a, 0);
      continue;
    }
    expect(name, findsOneWidget);
    expect(wash.withValues(alpha: 1), accent);
    expect(wash.a, greaterThan(0.3));
    expect(Theme.of(tester.element(button)).colorScheme.primary, accent);
  }
}
