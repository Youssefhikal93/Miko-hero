import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/story_creation/story_request_draft.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

const _school = StoryMemory(
  event: 'The first day of school',
  object: 'A red backpack',
  people: [StoryPerson(name: 'Lina', role: StoryPersonRole.sister)],
);

void main() {
  group('StoryMemory', () {
    test('trims, bounds and drops what cannot be kept', () {
      final memory = StoryMemory.cleaned(
        event: '  first \n school   day ${'x' * 200}',
        object: '  ',
        people: [
          const StoryPerson(name: '   ', role: StoryPersonRole.friend),
          for (var i = 0; i < 5; i++)
            StoryPerson(name: 'Kid $i', role: StoryPersonRole.brother),
        ],
      );
      expect(memory.event, startsWith('first school day xxx'));
      expect(memory.event.length, StoryMemory.maximumEventLength);
      expect(memory.object, isEmpty);
      // A person needs a role, not a name.
      expect(memory.people.map((p) => p.name), ['', 'Kid 0', 'Kid 1', 'Kid 2']);
      expect(StoryMemory.cleaned(event: ' ').isEmpty, isTrue);
    });

    test('round-trips, and a blank memory writes nothing', () {
      expect(StoryMemory.fromJson(_school.toJson()), _school);
      expect(StoryMemory.none.toJson(), isEmpty);
      const unnamed = StoryMemory(
        people: [StoryPerson(role: StoryPersonRole.grandmother)],
      );
      expect(unnamed.toJson(), {
        'people': [
          {'role': 'grandmother'},
        ],
      });
      expect(StoryMemory.fromJson(unnamed.toJson()), unnamed);
      expect(StoryMemory.fromJson(null).isEmpty, isTrue);
      for (final bad in <Object>[
        'text',
        {'event': 3},
        {'people': 'Lina'},
        {
          'people': ['Lina'],
        },
        {
          'people': [
            {'name': 'Lina', 'role': 'boss'},
          ],
        },
      ]) {
        expect(() => StoryMemory.fromJson(bad), throwsFormatException);
      }
    });

    test('a saved person keeps an id that stays on this device', () {
      const saved = StoryMemory(
        people: [
          StoryPerson(
            role: StoryPersonRole.grandmother,
            name: 'Nana',
            memberId: 'person-1',
          ),
          StoryPerson(role: StoryPersonRole.sister, name: 'Lina'),
          StoryPerson(role: StoryPersonRole.sister, name: 'Maya'),
        ],
      );
      // Two sisters are two people, and the id survives cleaning and storage.
      expect(StoryMemory.cleaned(people: saved.people), saved);
      expect(StoryMemory.fromJson(saved.toJson()), saved);
      expect(saved.toJson().toString(), contains('person-1'));
      // What the Worker receives never holds it.
      expect(saved.toRequestJson().toString(), isNot(contains('person-1')));
      expect(
        saved.toRequestJson(looks: {'person-1': 'grey hair'})['people'],
        anyElement(containsPair('looks', 'grey hair')),
      );
      expect(
        saved.withoutLocalIds().toJson().toString(),
        isNot(contains('person-1')),
      );
      // A malformed id is dropped, not an error.
      final odd = StoryMemory.fromJson({
        'people': [
          {'role': 'friend', 'memberId': 7},
          {'role': 'friend', 'memberId': 'x' * 200},
        ],
      });
      expect(odd.people.map((p) => p.memberId), [null, null]);
    });

    test('a request saved before memories existed still loads', () {
      final saved = _request(StoryMemory.none).toJson();
      expect((saved['prompt']! as Map).containsKey('memory'), isFalse);
      expect(StoryRequest.fromJson(saved).prompt.memory.isEmpty, isTrue);
      final withMemory = StoryRequest.fromJson(
        jsonDecode(jsonEncode(_request(_school).toJson()))
            as Map<String, Object?>,
      );
      expect(withMemory.prompt.memory, _school);
      expect(withMemory.withProfileId('other').prompt.memory, _school);
    });
  });

  group('draft', () {
    test('a request carries the details; blank ones change nothing', () {
      final plain = _draft().toRequest();
      expect(plain.prompt.memory.isEmpty, isTrue);
      expect(
        plain.toJson(),
        _draft().withMemory(StoryMemory.none).toRequest().toJson(),
      );
      expect(_draft().withMemory(_school).toRequest().prompt.memory, _school);
    });

    test(
      'another child never starts from the details, the same one keeps them',
      () {
        final withMemory = _draft().withMemory(_school);
        final sameChild = withMemory.withHero(_profile('miko'));
        final otherChild = withMemory.withHero(_profile('abbas'));
        expect(sameChild.memory, _school);
        expect(otherChild.memory.isEmpty, isTrue);
        expect(otherChild.toRequest().prompt.memory.isEmpty, isTrue);
        expect(withMemory.withRefreshedHero(_profile('miko')).memory, _school);
      },
    );
  });

  group('cloud request', () {
    test(
      'sends the same details on every attempt, and none when blank',
      () async {
        final bodies = <Map<String, Object?>>[];
        final generator = CloudStoryGenerator(
          client: MockClient((request) async {
            final payload = jsonDecode(request.body) as Map<String, Object?>;
            if (request.url.path == '/api/story') {
              bodies.add(payload);
              return http.Response(
                jsonEncode({
                  'title': 'HERO sings',
                  'pages': List.filled(6, {
                    'scene': 'a garden',
                    'text': 'HERO sang.',
                  }),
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
        final request = _request(_school);
        await generator.generate(request);
        await generator.generate(StoryRequest.fromJson(request.toJson()));
        await generator.generate(_request(StoryMemory.none));

        expect(bodies[0]['memory'], {
          'event': 'The first day of school',
          'object': 'A red backpack',
          'people': [
            {'name': 'Lina', 'role': 'sister'},
          ],
        });
        expect(bodies[1]['memory'], bodies[0]['memory']);
        expect(bodies[2].containsKey('memory'), isFalse);
        // The hero's own fields are the same with or without the details.
        for (final key in ['photo', 'gender', 'age', 'exclude']) {
          expect(bodies[0][key], bodies[2][key]);
        }
      },
    );
  });
}

StoryRequest _request(StoryMemory memory) {
  final base = book(profileId: 'miko').content.request;
  return StoryRequest(
    hero: base.hero,
    prompt: StoryPrompt(
      theme: base.theme,
      moral: base.moral,
      preferences: base.prompt.preferences,
      memory: memory,
    ),
    presentation: base.presentation,
  );
}

StoryRequestDraft _draft() => const StoryRequestDraft(
  language: AppLanguage.english,
).withHero(_profile('miko')).withTheme('a moon garden').withMoral('kindness');

ChildProfile _profile(String id) =>
    child(id: id, name: id == 'miko' ? 'Miko' : 'Abbas');
