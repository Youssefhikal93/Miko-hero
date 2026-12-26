import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/generation/series_request.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

const _series = StorySeries(
  id: 'series-story-1',
  volume: 2,
  previousBookId: 'story-1',
  recap: StorySeriesRecap(
    previousTitle: 'Miko and the Lantern',
    people: <String>['Mira the fox', 'Miko'],
    places: <String>['a hilltop village'],
    events: <String>['MIKO lit the lantern.'],
    lookBook: StoryLookBook(
      places: <String>['a hilltop village'],
      people: <LookPerson>[
        LookPerson(who: 'Mira the fox', looks: 'orange fur, green scarf'),
      ],
    ),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the child\'s name goes out as HERO and nothing else is added', () {
    final json = seriesRequestJson(_series, const ['Miko'])['series']! as Map;
    expect(json['volume'], 2);
    expect(json['previousTitle'], 'HERO and the Lantern');
    expect(json['events'], ['HERO lit the lantern.']);
    expect(json['people'], ['Mira the fox', 'HERO']);
    expect(jsonEncode(json), isNot(contains('Miko')));
    expect(json, isNot(contains('previousBookId')));
    expect(json, isNot(contains('id')));
  });

  test(
    'a short name and a line break never push text past what is accepted',
    () {
      final event = 'Ali '.padRight(StorySeriesRecap.maximumEventLength, 'x');
      final json =
          seriesRequestJson(
                StorySeries(
                  id: 's',
                  volume: 2,
                  recap: StorySeriesRecap(
                    previousTitle: 'Ali and the alien',
                    events: <String>[event, 'He ran.\nThen he slept.'],
                  ),
                ),
                const ['Ali'],
              )['series']!
              as Map;
      expect(json['previousTitle'], 'HERO and the alien');
      final events = json['events'] as List;
      expect(events.first, startsWith('HERO x'));
      expect(events.first, hasLength(StorySeriesRecap.maximumEventLength));
      expect(events.last, 'He ran. Then he slept.');
    },
  );

  test('a book that is not a sequel sends nothing', () {
    expect(seriesRequestJson(null, const ['Miko']), isEmpty);
    expect(
      seriesRequestJson(const StorySeries(id: 's', volume: 1), const ['Miko']),
      isEmpty,
    );
  });

  test(
    'the cloud request carries the recap and the book keeps its series',
    () async {
      final bodies = <Map<String, Object?>>[];
      final generator = CloudStoryGenerator(
        client: MockClient((request) async {
          if (request.url.path == '/api/story') {
            bodies.add(jsonDecode(request.body) as Map<String, Object?>);
            return http.Response(
              jsonEncode({
                'title': 'HERO and the Kite',
                'pages': List.filled(6, {'scene': 'a hill', 'text': 'HERO.'}),
                'look': {
                  'places': ['a hilltop village', 'a ridge'],
                  'light': 'noon',
                  'props': <String>[],
                  'people': [
                    {'who': 'Mira the fox', 'looks': 'orange fur, green scarf'},
                  ],
                },
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({'image': transparentPixelPhoto}),
            200,
          );
        }),
        store: InMemoryIllustrationStore(),
        profileFor: (_) => child(),
        origin: Uri.parse('https://fiction.test'),
        onPicture: (_, _) {},
      );
      final plain = book(profileId: 'miko').content.request;
      final request = StoryRequest(
        hero: plain.hero,
        prompt: plain.prompt,
        presentation: plain.presentation,
        series: _series,
      );
      final result = await generator.generate(request);
      expect((bodies.single['series']! as Map)['volume'], 2);
      expect(jsonEncode(bodies.single['series']), isNot(contains('Miko')));
      expect(result.series, _series);
      expect(result.content.lookBook!.places, contains('a ridge'));
      expect(result.reviewStatus, StoryReviewStatus.draft);

      bodies.clear();
      await generator.generate(plain);
      expect(bodies.single.containsKey('series'), isFalse);
    },
  );

  test(
    'no request carries the child\'s name, wherever the parent typed it',
    () async {
      final bodies = <String>[];
      final generator = CloudStoryGenerator(
        client: MockClient((request) async {
          bodies.add(request.body);
          return http.Response(
            jsonEncode(
              request.url.path == '/api/story'
                  ? {
                      'title': 'HERO and the Kite',
                      'pages': List.filled(6, {
                        'scene': 'a hill',
                        'text': 'HERO.',
                      }),
                    }
                  : {'image': transparentPixelPhoto},
            ),
            200,
          );
        }),
        store: InMemoryIllustrationStore(),
        profileFor: (_) => child(),
        origin: Uri.parse('https://fiction.test'),
        onPicture: (_, _) {},
      );
      final plain = book(profileId: 'miko').content.request;
      await generator.generate(
        StoryRequest(
          hero: plain.hero,
          prompt: StoryPrompt(
            theme: 'Miko learns to swim ${'far ' * 200}',
            moral: 'Miko is brave',
            preferences: const ChildStoryPreferences(
              favoriteThings: 'the boat of Miko',
              recurringWorld: 'Miko land',
            ),
            memory: const StoryMemory(
              event: 'Miko started school',
              object: 'Miko the bear',
            ),
          ),
          presentation: plain.presentation,
        ),
      );
      expect(bodies, isNotEmpty);
      for (final body in bodies) {
        expect(body, isNot(contains('Miko')));
      }
      final story = jsonDecode(bodies.first) as Map<String, Object?>;
      expect(story['theme'], startsWith('HERO learns to swim'));
      expect(
        (story['theme']! as String).length,
        lessThanOrEqualTo(StoryRequest.maximumIdeaLength),
      );
    },
  );
}
