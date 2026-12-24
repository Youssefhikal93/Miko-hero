import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/shared/app_icons.dart';

import '../../support/seeded_device.dart';

/// Verifies the local reading rewards a child earns by finishing stories.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('badges are earned at one, five, ten, and twenty-five stories', () {
    expect(ReadingBadge.earnedWith(0), isEmpty);
    expect(ReadingBadge.earnedWith(1), <ReadingBadge>[ReadingBadge.firstStory]);
    expect(ReadingBadge.earnedWith(4), <ReadingBadge>[ReadingBadge.firstStory]);
    expect(ReadingBadge.earnedWith(5), <ReadingBadge>[
      ReadingBadge.firstStory,
      ReadingBadge.fiveStories,
    ]);
    expect(ReadingBadge.earnedWith(25), ReadingBadge.values);
    expect(ReadingBadge.reachedAt(1), ReadingBadge.firstStory);
    expect(ReadingBadge.reachedAt(10), ReadingBadge.tenStories);
    expect(ReadingBadge.reachedAt(11), isNull);
    expect(ReadingBadge.nextAfter(1), ReadingBadge.fiveStories);
    expect(ReadingBadge.nextAfter(25), isNull);
  });

  test('finishing a story counts it once and reports the new badge', () async {
    final container = await _familyContainer();
    final controller = container.read(profileControllerProvider);

    final firstBadge = await controller.recordFinishedStory(
      'miko',
      'story-moon',
    );
    final repeatBadge = await controller.recordFinishedStory(
      'miko',
      'story-moon',
    );

    expect(firstBadge, ReadingBadge.firstStory);
    expect(repeatBadge, isNull);
    final reopened = await (await LocalRepository.open()).readState();
    expect(reopened.profileById('miko')!.finishedStoryIds, <String>[
      'story-moon',
    ]);
    expect(reopened.profileById('miko')!.finishedStoryCount, 1);
  });

  test('a second finished story reports no badge before five', () async {
    final container = await _familyContainer();
    final controller = container.read(profileControllerProvider);
    await controller.recordFinishedStory('miko', 'story-moon');

    final badge = await controller.recordFinishedStory('miko', 'story-sun');

    expect(badge, isNull);
    expect(
      container
          .read(appControllerProvider)
          .requireValue
          .profileById('miko')!
          .finishedStoryCount,
      2,
    );
  });

  test('scenery opens with its badge and the rest stays free', () {
    expect(KingdomScenery.unlockedWith(0), <KingdomScenery>[
      KingdomScenery.none,
    ]);
    expect(KingdomScenery.unlockedWith(5), <KingdomScenery>[
      KingdomScenery.none,
      KingdomScenery.hills,
      KingdomScenery.clouds,
    ]);
    expect(KingdomScenery.nextAfter(5), KingdomScenery.lanterns);
    expect(KingdomScenery.nextAfter(25), isNull);
    expect(KingdomScenery.wonAt(10), KingdomScenery.lanterns);
    expect(KingdomScenery.wonAt(2), isNull);
    // A deleted story that drops a child below a threshold only rests it.
    expect(KingdomScenery.shown(KingdomScenery.clouds, 4), KingdomScenery.none);
    expect(
      KingdomScenery.shown(KingdomScenery.clouds, 5),
      KingdomScenery.clouds,
    );
  });

  test('scenery survives a stored round trip and old data decodes', () {
    const theme = KingdomTheme(scenery: KingdomScenery.lanterns);
    expect(
      KingdomTheme.fromJson(theme.toJson()).scenery,
      KingdomScenery.lanterns,
    );
    expect(
      KingdomTheme.fromJson(const <String, Object?>{}).scenery,
      KingdomScenery.none,
    );
    expect(const KingdomTheme().toJson().containsKey('scenery'), isFalse);
  });

  test('a first finish reports the scenery won and a reread nothing', () async {
    final container = await _familyContainer();
    final controller = container.read(profileControllerProvider);

    final first = await controller.completeStory('miko', 'story-moon');
    final again = await controller.completeStory('miko', 'story-moon');

    expect(first!.scenery, KingdomScenery.hills);
    expect(again, isNull);
  });

  test('chosen scenery is kept per child across a restart', () async {
    final container = await _familyContainer();
    final controller = container.read(profileControllerProvider);
    await controller.completeStory('miko', 'story-moon');

    // Two taps in one moment: neither undoes the other.
    await Future.wait(<Future<void>>[
      controller.setKingdomTheme(
        'miko',
        (theme) => theme.withScenery(KingdomScenery.hills),
      ),
      controller.setKingdomTheme(
        'miko',
        (theme) => theme.withSymbol(KingdomSymbol.values.last),
      ),
      controller.setKingdomLook(
        'miko',
        change: (theme) => theme.withBackdrop(KingdomBackdrop.ocean),
        themeColorValue: 0xFF336699,
      ),
    ]);

    final reopened = await (await LocalRepository.open()).readState();
    final miko = reopened.profileById('miko')!;
    expect(miko.kingdomTheme.scenery, KingdomScenery.hills);
    expect(miko.kingdomTheme.symbol, KingdomSymbol.values.last);
    expect(miko.kingdomTheme.backdrop, KingdomBackdrop.ocean);
    expect(miko.themeColorValue, 0xFF336699);
  });

  test('deleting a story removes it from the reward history', () async {
    final container = await _familyContainer(
      stories: <StoryBook>[_story('story-moon'), _story('story-sun')],
    );
    await container
        .read(profileControllerProvider)
        .recordFinishedStory('miko', 'story-moon');
    await container
        .read(profileControllerProvider)
        .recordFinishedStory('miko', 'story-sun');

    await container.read(storyControllerProvider).deleteStory('story-moon');

    final reopened = await (await LocalRepository.open()).readState();
    expect(reopened.profileById('miko')!.finishedStoryIds, <String>[
      'story-sun',
    ]);
    expect(reopened.stories.single.id, 'story-sun');
  });

  testWidgets('reaching the last page celebrates the first badge once', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      // Two pages, so one page turn is enough to finish the book.
      stories: <StoryBook>[book(profileId: 'miko', id: 'story-moon')],
      activeProfileId: 'miko',
    );

    await pumpApp(tester, route: '/story/story-moon');

    expect(find.text('New badge earned: First story'), findsNothing);

    await tester.tap(find.byIcon(AppIcons.nextPage));
    await tester.pumpAndSettle();

    expect(find.text('Page 2 of 2'), findsOneWidget);
    expect(find.text('New badge earned: First story'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('dismiss-finished-celebration')),
    );
    await tester.pumpAndSettle();
    expect(find.text('New badge earned: First story'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    appRouter.go('/kingdom');
    await tester.pumpAndSettle();

    expect(find.text('Stories finished: 1'), findsOneWidget);
    expect(find.text('4 more to go until Five stories.'), findsOneWidget);

    appRouter.go('/story/story-moon');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.nextPage));
    await tester.pumpAndSettle();

    expect(find.text('New badge earned: First story'), findsNothing);

    appRouter.go('/kingdom');
    await tester.pumpAndSettle();

    expect(find.text('Stories finished: 1'), findsOneWidget);
  });

  testWidgets('the third finished book wins a theme and says so', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[
        child().withFinishedStory('a').withFinishedStory('b'),
      ],
      stories: <StoryBook>[book(profileId: 'miko', id: 'story-moon')],
      activeProfileId: 'miko',
    );
    await pumpApp(tester, route: '/story/story-moon');

    await tester.tap(find.byIcon(AppIcons.nextPage));
    await tester.pumpAndSettle();

    expect(find.text('New theme won: Snow'), findsOneWidget);
    expect(find.textContaining('New badge earned'), findsNothing);
  });

  testWidgets(
    'a draft is never opened as a book, so it is neither counted nor celebrated',
    (tester) async {
      await seedDevice(
        profiles: <ChildProfile>[child()],
        stories: <StoryBook>[
          book(
            profileId: 'miko',
            id: 'story-draft',
            reviewStatus: StoryReviewStatus.draft,
          ),
        ],
        activeProfileId: 'miko',
      );

      await pumpApp(tester, route: '/story/story-draft');
      expect(find.byIcon(AppIcons.nextPage), findsNothing);
      expect(find.text('Story finished!'), findsNothing);
      final saved = await (await LocalRepository.open()).readState();
      expect(saved.profileById('miko')!.finishedStoryCount, 0);
    },
  );

  testWidgets('the kingdom shows won scenery and only the next one locked', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child().withFinishedStory('a')],
      activeProfileId: 'miko',
    );

    await pumpApp(tester, route: '/kingdom');

    expect(find.byKey(const ValueKey<String>('scenery-none')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('scenery-hills')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('scenery-locked-clouds')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('scenery-clouds')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('scenery-locked-lanterns')),
      findsNothing,
    );
  });
}

/// Opens a container over real persisted state with one saved child profile.
Future<ProviderContainer> _familyContainer({
  List<StoryBook> stories = const <StoryBook>[],
}) async {
  await seedDevice(
    profiles: <ChildProfile>[child()],
    stories: stories,
    activeProfileId: 'miko',
  );
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await container.read(appControllerProvider.future);
  return container;
}

/// Builds one approved book belonging to the container's only child.
StoryBook _story(String storyId) {
  return book(
    id: storyId,
    profileId: 'miko',
    title: 'Moon Garden',
    theme: 'moon garden',
    createdAt: DateTime.utc(2026, 8, 18),
    style: IllustrationStyle.watercolor,
    pages: <StoryPage>[
      storyPage(1, 'A kind beginning.', scene: 'A moonlit garden.'),
    ],
  );
}
