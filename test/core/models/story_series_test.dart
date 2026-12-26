import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series.dart';
import 'package:miko_hero/core/models/story_series_index.dart';
import 'package:miko_hero/features/story_creation/series_continuity_section.dart';
import 'package:miko_hero/features/story_creation/story_request_draft.dart';

import '../../support/seeded_device.dart';

StoryBook _volume(
  String id,
  int? volume, {
  String seriesId = 'series-a',
  DateTime? createdAt,
  StoryReviewStatus status = StoryReviewStatus.approved,
  String profileId = 'miko',
}) {
  return book(
    profileId: profileId,
    id: id,
    title: 'Title $id',
    createdAt: createdAt,
    reviewStatus: status,
    series: volume == null
        ? null
        : StorySeries(id: seriesId, volume: volume, previousBookId: 'a'),
  );
}

void main() {
  group('StorySeries', () {
    test('round-trips through JSON and drops anything malformed', () {
      const series = StorySeries(
        id: 'series-a',
        volume: 3,
        previousBookId: 'b',
        recap: StorySeriesRecap(
          previousTitle: 'Moon',
          people: <String>['Mira the fox'],
          places: <String>['a hill'],
          events: <String>['They found a lantern.'],
        ),
      );
      final restored = StorySeries.tryParse(
        jsonDecode(jsonEncode(series.toJson())),
      )!;
      expect(restored, series);
      expect(restored.recap!.events, ['They found a lantern.']);
      for (final bad in <Object?>[
        null,
        'x',
        <String, Object>{'id': 'a'},
        <String, Object>{'id': '', 'volume': 2},
        <String, Object>{'id': 'a', 'volume': 0},
        <String, Object>{'id': 'a', 'volume': 100},
        <String, Object>{'id': 'a', 'volume': '2'},
      ]) {
        expect(StorySeries.tryParse(bad), isNull);
      }
    });

    test('a recap keeps only bounded, non-empty parts', () {
      final recap = StorySeriesRecap.tryParse(<String, Object>{
        'previousTitle': 'T' * 200,
        'people': <Object>['A', 7, '', 'B', 'C', 'D', 'E', 'F', 'G'],
        'events': <Object>['e' * 500, 'ok'],
      })!;
      expect(recap.previousTitle, isEmpty);
      expect(recap.people, hasLength(StorySeriesRecap.maximumPeople));
      expect(recap.events, ['ok']);
      final edited = recap.copyWith(events: <String>['  ', 'x' * 500, 'y']);
      expect(
        edited.events.first,
        hasLength(StorySeriesRecap.maximumEventLength),
      );
      expect(edited.events, hasLength(2));
    });
  });

  test('switching a person or place off also drops it from the look book', () {
    const recap = StorySeriesRecap(
      people: <String>['Mira the fox'],
      places: <String>['a hilltop village'],
      lookBook: StoryLookBook(
        places: <String>['a hilltop village'],
        light: 'dusk',
        people: <LookPerson>[LookPerson(who: 'Mira the fox', looks: 'orange')],
      ),
    );
    final edited = recap.copyWith(
      people: const <String>[],
      places: const <String>[],
    );
    expect(edited.lookBook!.people, isEmpty);
    expect(edited.lookBook!.places, isEmpty);
    expect(edited.lookBook!.light, 'dusk');
    expect(recap.copyWith().lookBook!.people, hasLength(1));
  });

  group('a book keeps its series', () {
    final plain = book(profileId: 'miko', pageCount: 2);
    final sequel = book(
      profileId: 'miko',
      pageCount: 2,
      series: const StorySeries(
        id: 'series-story-1',
        volume: 2,
        previousBookId: 'story-1',
      ),
    );

    test('older books have none and stay unchanged on disk', () {
      expect(plain.series, isNull);
      final request = (plain.toJson()['content'] as Map)['request'] as Map;
      expect(request, isNot(contains('series')));
      expect(StoryBook.fromJson(plain.toJson()).series, isNull);
    });

    test('through storage, edits, versions, pictures and re-homing', () {
      final restored = StoryBook.fromJson(
        jsonDecode(jsonEncode(sequel.toJson())) as Map<String, Object?>,
      );
      expect(restored.series, sequel.series);
      expect(restored.content.request.series?.volume, 2);
      expect(
        restored.content.withProfileId('abbas').request.series,
        sequel.series,
      );
      expect(restored.withProfileId('abbas').series, sequel.series);
      final edited = restored.withEditedText(
        title: 'New title',
        pageTexts: [for (final p in restored.content.pages) '${p.text}!'],
        now: DateTime.utc(2026),
      );
      expect(edited.series, sequel.series);
      expect(
        edited.withRestoredRevision(0, now: DateTime.utc(2027)).series,
        sequel.series,
      );
      expect(edited.viewingRevision(0).series, sequel.series);
      expect(edited.withPictureConfirmed(0).series, sequel.series);
      expect(edited.withFavorite(true).series, sequel.series);
      expect(
        edited.withReviewStatus(StoryReviewStatus.approved).series,
        sequel.series,
      );
    });
  });

  group('StorySeriesIndex', () {
    test('orders by volume, not by date, and leaves gaps alone', () {
      final first = _volume('a', null, createdAt: DateTime.utc(2026, 3));
      final third = _volume('c', 3, createdAt: DateTime.utc(2026, 4));
      final second = _volume('b', 2, createdAt: DateTime.utc(2026, 5));
      final index = StorySeriesIndex([third, second, first]);
      expect(index.membersOf(second).map((b) => b.id), ['a', 'b', 'c']);
      expect(StorySeriesIndex.volumeOf(first), 1);
      expect(index.isInSeries(first), isTrue);
      expect(StorySeriesIndex([first]).isInSeries(first), isFalse);
    });

    test(
      'a deleted earlier volume breaks nothing and nothing is renumbered',
      () {
        final first = _volume('a', null);
        final second = _volume('b', 2);
        final third = _volume('c', 3);
        final remaining = StorySeriesIndex([first, third]);
        expect(StorySeriesIndex.volumeOf(third), 3);
        expect(remaining.membersOf(third).map((b) => b.id), ['a', 'c']);
        expect(remaining.nextVolumeAfter(first), 4);
        // The next volume can start from any remaining one.
        final fromThird = remaining.continuing(third);
        expect(fromThird.volume, 4);
        expect(fromThird.id, 'series-a');
        // Even with the middle one gone and the first gone too.
        final lonely = StorySeriesIndex([third]);
        expect(lonely.isInSeries(third), isTrue);
        expect(lonely.nextVolumeAfter(third), 4);
        expect(StorySeriesIndex([second]).nextVolumeAfter(second), 3);
      },
    );

    test('two sequels of one volume get different numbers', () {
      final first = _volume('a', null);
      final one = first;
      final index = StorySeriesIndex([one]);
      final firstSequel = index.continuing(first);
      expect(firstSequel.volume, 2);
      final saved = _volume('b', firstSequel.volume);
      final again = StorySeriesIndex([one, saved]).continuing(first);
      expect(again.volume, 3);
      // A request still being written counts too.
      expect(index.continuing(first, queuedVolumes: const [2]).volume, 3);
    });

    test('an imported sequel whose series is unknown still has its number', () {
      final imported = _volume('x', 4, seriesId: 'series-from-elsewhere');
      final index = StorySeriesIndex([imported]);
      expect(index.isInSeries(imported), isTrue);
      expect(StorySeriesIndex.volumeOf(imported), 4);
    });

    test(
      'a book without a series is volume 1 of the series that grows from it',
      () {
        final plain = book(profileId: 'miko', id: 'story-9');
        final next = StorySeriesIndex([plain]).continuing(plain);
        expect(next.id, 'series-story-9');
        expect(next.volume, 2);
        expect(next.previousBookId, 'story-9');
      },
    );

    test('the recap is built from what the book already holds', () {
      final source = StoryBook(
        id: 'story-1',
        createdAt: DateTime.utc(2026),
        content: StoryContent(
          title: 'Miko and the Lantern',
          request: book(profileId: 'miko').content.request,
          lookBook: const StoryLookBook(
            subject: 'a lantern hunt',
            cover: 'HERO lifts a lantern',
            places: <String>['a hilltop village'],
            people: <LookPerson>[
              LookPerson(who: 'Mira the fox', looks: 'orange fur'),
            ],
          ),
          pages: <StoryPage>[
            storyPage(1, 'One. Two.'),
            storyPage(2, 'Miko lit the lantern! Then more.'),
            storyPage(3, 'They crossed the bridge.'),
            storyPage(4, 'A storm came.'),
            storyPage(5, 'They hid in a cave.'),
            storyPage(6, 'Home at last. Warm.'),
          ],
        ),
      );
      final recap = buildSeriesRecap(source);
      expect(recap.previousTitle, 'Miko and the Lantern');
      expect(recap.people, ['Mira the fox']);
      expect(recap.places, ['a hilltop village']);
      expect(recap.events, [
        'They crossed the bridge.',
        'They hid in a cave.',
        'Home at last.',
      ]);
      expect(recap.lookBook!.subject, isEmpty);
      expect(recap.lookBook!.cover, isEmpty);
    });
  });

  group('StoryRequestDraft.continuing', () {
    test('prefills the earlier choices and leaves the new problem empty', () {
      final earlier = book(
        profileId: 'miko',
        id: 'story-1',
        language: AppLanguage.swedish,
        length: StoryLength.long,
        style: IllustrationStyle.watercolor,
      );
      final withPeople = StoryBook(
        id: earlier.id,
        createdAt: earlier.createdAt,
        content: StoryContent(
          title: earlier.content.title,
          pages: earlier.content.pages,
          request: StoryRequest(
            hero: earlier.content.request.hero,
            prompt: StoryPrompt(
              theme: 'a moon garden',
              moral: 'kindness',
              preferences: earlier.content.request.prompt.preferences,
              memory: StoryMemory.cleaned(
                event: 'first school day',
                people: const [
                  StoryPerson(role: StoryPersonRole.sister, name: 'Lina'),
                ],
              ),
            ),
            presentation: earlier.content.request.presentation,
          ),
        ),
      );
      final draft = StoryRequestDraft.continuing(
        withPeople,
        child(),
        StorySeriesIndex([withPeople]),
      );
      expect(draft.language, AppLanguage.swedish);
      expect(draft.length, StoryLength.long);
      expect(draft.style, IllustrationStyle.watercolor);
      expect(draft.memory.people.single.name, 'Lina');
      expect(draft.memory.event, isEmpty);
      expect(draft.theme, isEmpty);
      expect(draft.series!.volume, 2);
      final request = draft
          .withTheme('a snowy hill')
          .withMoral('patience')
          .toRequest();
      expect(request.series!.previousBookId, 'story-1');
      // Another child never inherits a series.
      final other = draft.withHero(
        child(id: 'abbas', name: 'Abbas', gender: ChildGender.boy),
      );
      expect(other.series, isNull);
      // The same child keeps it.
      expect(draft.withHero(child()).series, isNotNull);
      // So does an ordinary book keep the choices made for its child.
      final plain = const StoryRequestDraft(
        language: AppLanguage.english,
      ).withHero(child()).withLanguage(AppLanguage.arabic);
      expect(plain.withHero(child()).language, AppLanguage.arabic);
    });

    test('a part switched off can be switched on again', () {
      final choices = SeriesRecapChoices(
        const StorySeriesRecap(
          previousTitle: 'The lantern',
          people: <String>['Mira', 'Omar'],
          events: <String>['They met.'],
        ),
      );
      choices.people[0] = false;
      choices.events[0] = 'They became friends.';
      expect(choices.recap.people, <String>['Omar']);
      choices.people[0] = true;
      expect(choices.recap.people, <String>['Mira', 'Omar']);
      expect(choices.recap.events, <String>['They became friends.']);
    });
  });
}
