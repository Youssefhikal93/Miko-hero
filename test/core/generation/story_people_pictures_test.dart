import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/backup/story_share_codec.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/shared_story.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

const _nana = FamilyMember(
  id: 'person-nana',
  name: 'Nana',
  role: FamilyMemberRole.grandmother,
  photoBase64: transparentPixelPhoto,
  looks: 'white hair, round glasses',
);
const _hana = FamilyMember(
  id: 'person-hana',
  name: 'Hana',
  role: FamilyMemberRole.mother,
  photoBase64: transparentPixelPhoto,
);
const _omar = FamilyMember(
  id: 'person-omar',
  name: 'Omar',
  role: FamilyMemberRole.father,
  photoBase64: transparentPixelPhoto,
);
const _sam = FamilyMember(
  id: 'person-sam',
  name: 'Sam',
  role: FamilyMemberRole.friend,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Map<String, Object?>> posts;

  CloudStoryGenerator generator([List<FamilyMember> saved = const []]) {
    return CloudStoryGenerator(
      client: MockClient((request) async {
        posts.add(jsonDecode(request.body) as Map<String, Object?>);
        if (request.url.path == '/api/story') {
          return http.Response(
            jsonEncode({
              'title': 'HERO sings',
              'pages': List.filled(6, {'scene': 'a garden', 'text': 'HERO.'}),
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'image': transparentPixelPhoto}), 200);
      }),
      store: InMemoryIllustrationStore(),
      profileFor: (_) => child(),
      origin: Uri.parse('https://fiction.test'),
      onPicture: (_, _) {},
      companionOf: (childId, id) => findStoryCompanion(
        childId: childId,
        companionId: id,
        members: saved,
        profiles: <ChildProfile>[child()],
      ),
    );
  }

  setUp(() => posts = <Map<String, Object?>>[]);

  Future<Map<String, Object?>> page(
    CloudStoryGenerator made,
    StoryMemory memory,
    String scene, {
    Set<String> consent = const {'person-nana', 'person-hana', 'person-omar'},
    StoryLookBook? look,
  }) async {
    await made.withPhotoConsent(
      consent,
      () => made.drawCandidate(_request(memory), scene: scene, lookBook: look),
    );
    return posts.last;
  }

  List<Map<String, Object?>> refs(Map<String, Object?> body) =>
      (body['references']! as List).cast<Map<String, Object?>>();

  const family = StoryMemory(
    people: [
      StoryPerson(
        role: StoryPersonRole.grandmother,
        name: 'Nana',
        memberId: 'person-nana',
      ),
      StoryPerson(
        role: StoryPersonRole.mother,
        name: 'Hana',
        memberId: 'person-hana',
      ),
      StoryPerson(
        role: StoryPersonRole.father,
        name: 'Omar',
        memberId: 'person-omar',
      ),
      StoryPerson(
        role: StoryPersonRole.friend,
        name: 'Sam',
        memberId: 'person-sam',
      ),
    ],
  );

  test('a page sends only the people its scene shows, hero first', () async {
    final made = generator(<FamilyMember>[_nana, _hana, _omar, _sam]);
    final body = await page(made, family, 'HERO and Nana water the garden');
    expect(refs(body).map((r) => r['role']), ['face', 'drawn', 'face']);
    expect(refs(body).map((r) => r['person']), [null, null, 0]);
    expect(body['cast'], [
      {
        'role': 'grandmother',
        'name': 'Nana',
        'appearance': 'white hair, round glasses',
      },
    ]);
    final alone = await page(made, family, 'HERO sits on a hill');
    expect(refs(alone), hasLength(2));
    expect(alone.containsKey('cast'), isFalse);
  });

  test('the hero keeps both references; people share what is left', () async {
    final made = generator(<FamilyMember>[_nana, _hana, _omar, _sam]);
    final body = await page(
      made,
      family,
      'HERO with Nana, Hana, Omar and Sam on a picnic',
    );
    expect(refs(body), hasLength(4), reason: 'the model takes four images');
    expect(refs(body).map((r) => r['role']), ['face', 'drawn', 'face', 'face']);
    expect((body['cast']! as List), hasLength(4));
    // The last two are drawn from words only: no reference tied to them.
    expect(refs(body).map((r) => r['person']).whereType<int>(), [0, 1]);
    expect((body['cast']! as List).last, {'role': 'friend', 'name': 'Sam'});
  });

  test(
    'words from the look book fill in a person with no room or photo',
    () async {
      final made = generator(<FamilyMember>[_nana, _hana, _omar, _sam]);
      final body = await page(
        made,
        family,
        'HERO with Nana, Hana, Omar and Sam',
        look: const StoryLookBook(
          people: [LookPerson(who: 'Omar', looks: 'green scarf')],
        ),
      );
      final omar = (body['cast']! as List).cast<Map<String, Object?>>()[2];
      expect(omar['appearance'], 'green scarf');
      expect(body['look'], isNull, reason: 'a person is described once');
    },
  );

  test('without consent a saved person is drawn from words only', () async {
    final made = generator(<FamilyMember>[_nana]);
    final body = await page(
      made,
      family,
      'HERO and Nana water the garden',
      consent: const {},
    );
    expect(refs(body), hasLength(2));
    expect((body['cast']! as List).single, containsPair('name', 'Nana'));
    // And outside a consented run, no photo can go at all.
    posts.clear();
    await made.drawCandidate(_request(family), scene: 'HERO and Nana sing');
    expect(refs(posts.last), hasLength(2));
  });

  test(
    'a person who was deleted, or is from another device, is drawn from words',
    () async {
      final body = await page(
        generator(),
        family,
        'HERO and Nana water the garden',
      );
      expect(refs(body), hasLength(2));
      expect(body['cast'], [
        {'role': 'grandmother', 'name': 'Nana'},
      ]);
    },
  );

  test('the local id is never sent, in a story or a picture', () async {
    final made = generator(<FamilyMember>[_nana]);
    await made.resume(_request(family), onDraft: (_) async {});
    expect(posts.map((p) => jsonEncode(p)).join(), isNot(contains('person-')));
    final story = posts.firstWhere((p) => p.containsKey('memory'));
    expect(
      (story['memory']! as Map)['people'],
      anyElement(
        equals({
          'name': 'Nana',
          'role': 'grandmother',
          'looks': 'white hair, round glasses',
        }),
      ),
    );
  });

  test('a story file keeps no local id, going out or coming in', () async {
    final stored = _book(family);
    expect(jsonEncode(stored.toJson()), contains('person-nana'));
    final out = SharedStory(story: stored, heroName: 'Miko').toJson();
    expect(jsonEncode(out), isNot(contains('person-')));
    final codec = StoryShareCodec(deriver: (d) async => Uint8List(32));
    final bytes = await codec.encode(
      SharedStory(story: stored, heroName: 'Miko'),
      'family-safe-password',
    );
    final back = await codec.decode(bytes, 'family-safe-password');
    expect(back.story.content.request.prompt.memory.people, hasLength(4));
    expect(
      back.story.content.request.prompt.memory.people.every(
        (p) => p.memberId == null,
      ),
      isTrue,
    );
    // A file that smuggles an id in is stripped on the way in.
    final forged = SharedStory.fromJson(<String, Object?>{
      'schemaVersion': out['schemaVersion'],
      'heroName': 'Miko',
      'story': stored.toJson(),
    });
    expect(
      forged.story.content.request.prompt.memory.people.first.memberId,
      isNull,
    );
  });
}

StoryRequest _request(StoryMemory memory) => _book(memory).content.request;

StoryBook _book(StoryMemory memory) {
  final base = book(profileId: 'miko');
  final request = base.content.request;
  return StoryBook(
    id: base.id,
    createdAt: base.createdAt,
    reviewStatus: base.reviewStatus,
    content: StoryContent(
      title: base.content.title,
      pages: base.content.pages,
      request: StoryRequest(
        hero: request.hero,
        prompt: StoryPrompt(
          theme: request.prompt.theme,
          moral: request.prompt.moral,
          preferences: request.prompt.preferences,
          memory: memory,
        ),
        presentation: request.presentation,
      ),
    ),
  );
}
