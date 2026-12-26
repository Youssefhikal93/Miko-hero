import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/new_story_allowance.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';

import '../../support/seeded_device.dart';

/// The one rule every way into a new story asks, and the places it is kept.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AppState state({
    List<StoryBook> stories = const <StoryBook>[],
    List<String> mikoFinished = const <String>[],
    int limit = defaultUnreadStoryLimit,
  }) {
    return AppState.validated(
      locale: AppLanguage.english.locale,
      profiles: <ChildProfile>[
        child(finishedStoryIds: mikoFinished),
        child(id: 'abbas', name: 'Abbas', gender: ChildGender.boy),
      ],
      stories: stories,
      activeProfileId: 'miko',
      unreadStoryLimit: limit,
    );
  }

  List<StoryBook> books(int count, {String profileId = 'miko'}) {
    return <StoryBook>[
      for (var index = 0; index < count; index++)
        book(
          id: '$profileId-$index',
          profileId: profileId,
          createdAt: DateTime.utc(2026, 8, 17, 1 + index),
        ),
    ];
  }

  group('newStoryAllowance', () {
    test('allows a story below the default limit of three', () {
      final result = newStoryAllowance(state(stories: books(2)), 'miko');
      expect(result.isAllowed, isTrue);
      expect(result.route, '/create');
    });

    test('pauses at the limit and suggests an unread book', () {
      final result = newStoryAllowance(state(stories: books(3)), 'miko');
      expect(result.verdict, NewStoryVerdict.readFirst);
      expect(result.suggestion?.id, 'miko-2');
      expect(result.route, '/story/miko-2');
    });

    test('finishing a book frees a place', () {
      final result = newStoryAllowance(
        state(stories: books(3), mikoFinished: const <String>['miko-0']),
        'miko',
      );
      expect(result.isAllowed, isTrue);
    });

    test('counts drafts waiting for a parent', () {
      final stories = <StoryBook>[
        ...books(2),
        book(
          id: 'draft',
          profileId: 'miko',
          reviewStatus: StoryReviewStatus.draft,
        ),
      ];
      final result = newStoryAllowance(state(stories: stories), 'miko');
      expect(result.verdict, NewStoryVerdict.readFirst);
      expect(result.unreadCount, 3);
    });

    test('sends a child with only drafts left to the parent', () {
      final stories = <StoryBook>[
        for (var index = 0; index < 3; index++)
          book(
            id: 'draft-$index',
            profileId: 'miko',
            reviewStatus: StoryReviewStatus.draft,
          ),
      ];
      final result = newStoryAllowance(state(stories: stories), 'miko');
      expect(result.verdict, NewStoryVerdict.parentToCheck);
      expect(result.route, '/review');
      expect(result.suggestion, isNull);
    });

    test('counts every child on their own', () {
      final stories = <StoryBook>[...books(3), ...books(1, profileId: 'abbas')];
      final current = state(stories: stories);
      expect(newStoryAllowance(current, 'miko').isAllowed, isFalse);
      expect(newStoryAllowance(current, 'abbas').isAllowed, isTrue);
    });

    test('Off, an unknown child and no child never pause', () {
      final full = state(stories: books(10), limit: unreadStoryLimitOff);
      expect(newStoryAllowance(full, 'miko').isAllowed, isTrue);
      final capped = state(stories: books(10));
      expect(newStoryAllowance(capped, 'nobody').isAllowed, isTrue);
      expect(newStoryAllowance(capped, null).isAllowed, isTrue);
    });

    test('each listed limit pauses exactly at its own number', () {
      for (final limit in unreadStoryLimitChoices.skip(1)) {
        final below = state(stories: books(limit - 1), limit: limit);
        final at = state(stories: books(limit), limit: limit);
        expect(newStoryAllowance(below, 'miko').isAllowed, isTrue);
        expect(newStoryAllowance(at, 'miko').isAllowed, isFalse);
      }
    });
  });

  group('the saved limit', () {
    test('an older save without one reads as the default', () {
      final json = state().toJson()..remove('unreadStoryLimit');
      expect(AppState.fromJson(json).unreadStoryLimit, 3);
    });

    test('a value that is not a listed choice reads as the default', () {
      for (final bad in <Object?>[4, -1, 'many', 99]) {
        final json = state().toJson()..['unreadStoryLimit'] = bad;
        expect(AppState.fromJson(json).unreadStoryLimit, 3, reason: '$bad');
      }
    });

    test('survives backup, restore and a restart', () async {
      await seedDevice(profiles: <ChildProfile>[child()]);
      final repository = await LocalRepository.open();
      final off = state(limit: unreadStoryLimitOff);
      final decoded = AppState.fromJson(off.toJson());
      expect(decoded.unreadStoryLimit, unreadStoryLimitOff);
      await repository.replaceState(decoded);
      expect((await repository.readState()).unreadStoryLimit, 0);
      await repository.saveUnreadStoryLimit(5);
      expect((await repository.readState()).unreadStoryLimit, 5);
    });
  });

  group('the controller that starts a story', () {
    test('refuses a child at the limit before anything is queued', () async {
      await seedDevice(
        profiles: <ChildProfile>[child()],
        stories: books(3),
        activeProfileId: 'miko',
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appControllerProvider.future);

      await expectLater(
        container.read(storyControllerProvider).createStory(_request('miko')),
        throwsA(isA<NewStoryLimitException>()),
      );
      expect(
        (await LocalRepository.open()).readGenerationJobs(),
        completion(isEmpty),
      );
    });
  });
}

StoryRequest _request(String profileId) {
  return book(profileId: profileId).content.request;
}
