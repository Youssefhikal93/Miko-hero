import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/illustrations/person_reference.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Map<String, Object?>> posts;
  late List<String> routes;
  late InMemoryIllustrationStore store;

  CloudStoryGenerator generator(
    ChildProfile Function() profile, {
    PageReferenceMode mode = PageReferenceMode.faceAndDrawn,
  }) {
    final client = MockClient((request) async {
      final payload = jsonDecode(request.body) as Map<String, Object?>;
      posts.add(payload);
      routes.add(request.url.path);
      if (request.url.path == '/api/appearance') {
        return http.Response(jsonEncode({'appearance': 'curly hair'}), 200);
      }
      return http.Response(jsonEncode({'image': transparentPixelPhoto}), 200);
    });
    return CloudStoryGenerator(
      client: client,
      store: store,
      profileFor: (_) => profile(),
      origin: Uri.parse('https://fiction.test'),
      onPicture: (_, _) {},
      referenceMode: mode,
    );
  }

  setUp(() {
    posts = <Map<String, Object?>>[];
    routes = <String>[];
    store = InMemoryIllustrationStore();
  });

  test('a hero is drawn from the framed face and the whole photo', () async {
    final profile = child().withHeroLook(
      frame: const FaceFrame(x: 0, y: 0, size: 1),
      appearance: 'round glasses',
    );
    final bytes = await generator(() => profile).drawHeroCandidate(profile);
    expect(bytes, isNotEmpty);
    expect(routes, ['/api/hero']);
    final refs = (posts.single['references']! as List)
        .cast<Map<String, Object?>>();
    expect(refs.map((r) => r['role']), ['face', 'photo']);
    expect(posts.single['appearance'], 'round glasses');
    expect(posts.single.containsKey('photo'), isFalse);
    // A candidate stays in memory until it is kept.
    expect(store.illustrationIds, isEmpty);
  });

  test(
    'keeping a hero stores it for this photo, frame and words only',
    () async {
      var profile = child();
      final made = generator(() => profile);
      expect(await made.keptHero(profile), isNull);
      final candidate = await made.drawHeroCandidate(profile);
      await made.keepHero(profile, candidate);
      expect(await made.keptHero(profile), candidate);
      profile = profile.withHeroLook(appearance: 'freckles');
      expect(await made.keptHero(profile), isNull);
    },
  );

  test('a kept hero is used by every book without drawing again', () async {
    final profile = child();
    final made = generator(() => profile);
    await made.keepHero(profile, await made.drawHeroCandidate(profile));
    posts.clear();
    routes.clear();
    await made.drawCandidate(_request(), scene: 'a garden');
    expect(routes, ['/api/picture']);
  });

  test(
    'a hero from an older version is replaced once, not for every page',
    () async {
      final profile = child();
      final key = await PersonReference(
        id: profile.id,
        photoBase64: profile.photoBase64,
        gender: 'girl',
      ).heroKey();
      await store.write(key, Uint8List.fromList(<int>[1]), eTag: 'v1-girl-old');
      final made = generator(() => profile);
      await made.drawCandidate(_request(), scene: 'one');
      await made.drawCandidate(_request(), scene: 'two');
      expect(routes.where((r) => r == '/api/hero'), hasLength(1));
      expect(routes.where((r) => r == '/api/picture'), hasLength(2));
    },
  );

  test(
    'every page sends the face, then the drawn hero, and the words',
    () async {
      final profile = child().withHeroLook(appearance: 'short black hair');
      await generator(() => profile).drawCandidate(_request(), scene: 'a hill');
      final page = posts.last;
      final refs = (page['references']! as List).cast<Map<String, Object?>>();
      expect(refs.map((r) => r['role']), ['face', 'drawn']);
      expect(page['appearance'], 'short black hair');
      expect(page.containsKey('photo'), isFalse);
    },
  );

  test('drawn-only mode keeps the old cost of one reference', () async {
    final profile = child();
    await generator(
      () => profile,
      mode: PageReferenceMode.drawnOnly,
    ).drawCandidate(_request(), scene: 'a hill');
    final refs = (posts.last['references']! as List);
    expect(refs, hasLength(1));
    expect(posts.last.containsKey('appearance'), isFalse);
  });

  test(
    'the look is read from the framed face and returned for editing',
    () async {
      final profile = child();
      final words = await generator(() => profile).describeAppearance(profile);
      expect(words, 'curly hair');
      expect(routes, ['/api/appearance']);
      expect(posts.single['gender'], 'girl');
    },
  );
}

StoryRequest _request() => book(profileId: 'miko').content.request;
