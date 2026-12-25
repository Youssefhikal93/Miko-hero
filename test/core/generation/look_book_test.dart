import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_models.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

const _look = <String, Object>{
  'places': ['a mossy garden'],
  'light': 'soft dawn',
  'props': ['red kite'],
  'people': [
    {'who': "the hero's grandmother", 'looks': 'grey bun, green shawl'},
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StoryLookBook', () {
    test('keeps what is valid and round-trips', () {
      final book = StoryLookBook.tryParse(_look)!;
      expect(book.places, ['a mossy garden']);
      expect(book.people.single.who, "the hero's grandmother");
      expect(StoryLookBook.tryParse(book.toJson())!.toJson(), book.toJson());
    });

    test('keeps the subject and the cover moment, bounded and optional', () {
      final book = StoryLookBook.tryParse({
        'subject': ' a trip to the moon ',
        'cover': 'HERO plants a flag',
      })!;
      expect(book.subject, 'a trip to the moon');
      expect(StoryLookBook.tryParse(book.toJson())!.cover, book.cover);
      final bad = StoryLookBook.tryParse({
        ..._look,
        'subject': 'x' * 121,
        'cover': 7,
      })!;
      expect(bad.toJson(), StoryLookBook.tryParse(_look)!.toJson());
      expect(bad.toJson().keys, isNot(contains('subject')));
      // A sequel takes the looks along, never what this book was about.
      expect(book.forNextVolume, isNull);
      final next = StoryLookBook.tryParse({
        ..._look,
        'subject': 'a kite',
        'cover': 'HERO',
      })!.forNextVolume!;
      expect(next.toJson(), StoryLookBook.tryParse(_look)!.toJson());
    });

    test('drops anything malformed instead of failing', () {
      for (final bad in <Object?>[
        null,
        'x',
        7,
        <Object>[],
        <String, Object>{},
      ]) {
        expect(StoryLookBook.tryParse(bad), isNull);
      }
      final partial = StoryLookBook.tryParse({
        'places': [1, 'a garden', 'x' * 200],
        'props': 'no',
        'people': [
          {'who': 'Lina'},
          {'who': 'Omar', 'looks': 'blue cap'},
        ],
      })!;
      expect(partial.places, ['a garden']);
      expect(partial.props, isEmpty);
      expect(partial.people.single.who, 'Omar');
    });
  });

  group('stored books', () {
    test('an old draft and an old story load without a look book', () {
      final draft = CloudBookDraft(
        id: 'cloud-1',
        createdAt: DateTime.utc(2026),
        title: 'HERO sings',
        pages: const [CloudDraftPage(text: 'HERO sang.', scene: 'a garden')],
      );
      final json = draft.toJson();
      expect(json.containsKey('lookBook'), isFalse);
      expect(CloudBookDraft.fromJson(json).lookBook, isNull);
      json['lookBook'] = 'garbage';
      expect(CloudBookDraft.fromJson(json).lookBook, isNull);
      final story = book(profileId: 'miko');
      expect(story.content.lookBook, isNull);
      expect(story.content.toJson().containsKey('lookBook'), isFalse);
    });

    test('a long name never leaves a lesson the next edit would refuse', () {
      StoryBook written(String text, String name) => CloudBookDraft(
        id: 'cloud-1',
        createdAt: DateTime.utc(2026),
        title: 'HERO sings',
        pages: const [CloudDraftPage(text: 'HERO sang.', scene: 'a garden')],
        lesson: StoryLesson(text: text, question: 'Why?'),
      ).toBook(book(profileId: 'miko').content.request, name);

      final sentence = 'HERO ${'a' * 235}';
      final kept = written(sentence, 'Abdurrahman Muhammad').content.lesson!;
      expect(kept.text, startsWith('Abdurrahman Muhammad'));
      expect(StoryLesson.tryParse(kept.toJson()), kept);
      final dropped = written(sentence, 'x' * 100).content.lesson!;
      expect(dropped, const StoryLesson(question: 'Why?'));
    });

    test('the look book stays with the draft, the story and its edits', () {
      final draft = CloudBookDraft(
        id: 'cloud-1',
        createdAt: DateTime.utc(2026),
        title: 'HERO sings',
        pages: const [CloudDraftPage(text: 'HERO sang.', scene: 'a garden')],
        lookBook: StoryLookBook.tryParse(_look),
      );
      final restored = CloudBookDraft.fromJson(
        jsonDecode(jsonEncode(draft.toJson())) as Map<String, Object?>,
      );
      expect(restored.lookBook!.toJson(), draft.lookBook!.toJson());
      final story = restored.toBook(
        book(profileId: 'miko').content.request,
        'Miko',
      );
      expect(story.content.lookBook!.light, 'soft dawn');
      final saved = StoryBook.fromJson(
        jsonDecode(jsonEncode(story.toJson())) as Map<String, Object?>,
      );
      expect(saved.content.lookBook!.light, 'soft dawn');
      final edited = saved.withPictureConfirmed(0);
      expect(edited.content.lookBook!.light, 'soft dawn');
    });
  });

  test(
    'every picture request carries its page, the count and the look',
    () async {
      final pictures = <Map<String, Object?>>[];
      final covers = <Map<String, Object?>>[];
      final client = MockClient((request) async {
        final payload = jsonDecode(request.body) as Map<String, Object?>;
        if (request.url.path == '/api/story') {
          return http.Response(
            jsonEncode({
              'title': 'HERO sings',
              'pages': List.filled(6, {
                'scene': 'a garden',
                'text': 'HERO sang.',
              }),
              'look': {
                ..._look,
                'subject': 'flying a kite',
                'cover': 'HERO flies a red kite',
              },
              'lesson': {
                'text': 'HERO found out that waiting helps.',
                'question': 'When did you wait?',
              },
            }),
            200,
          );
        }
        if (request.url.path == '/api/picture') pictures.add(payload);
        if (request.url.path == '/api/cover') covers.add(payload);
        return http.Response(jsonEncode({'image': transparentPixelPhoto}), 200);
      });
      final saved = <CloudBookDraft>[];
      final generator = CloudStoryGenerator(
        client: client,
        store: InMemoryIllustrationStore(),
        profileFor: (_) => child(),
        origin: Uri.parse('https://fiction.test'),
        onPicture: (_, _) {},
      );
      final request = book(profileId: 'miko').content.request;
      final story = await generator.resume(
        request,
        onDraft: (draft) async => saved.add(draft),
      );
      expect(pictures.map((p) => p['page']), [0, 1, 2, 3, 4, 5]);
      expect(pictures.every((p) => p['pages'] == 6), isTrue);
      expect(pictures.every((p) => p['look'] != null), isTrue);
      expect(
        pictures.every(
          (p) => (p['look']! as Map)['subject'] == 'flying a kite',
        ),
        isTrue,
      );
      expect((covers.single['look']! as Map)['cover'], 'HERO flies a red kite');
      expect(saved.single.lookBook, isNotNull);
      // The draft keeps the placeholder; only the finished book has the name.
      expect(saved.single.lesson!.text, startsWith('HERO'));
      expect(
        CloudBookDraft.fromJson(saved.single.toJson()).lesson,
        saved.single.lesson,
      );
      expect(
        story.content.lesson,
        const StoryLesson(
          text: 'Miko found out that waiting helps.',
          question: 'When did you wait?',
        ),
      );
      expect(story.content.lookBook!.places, ['a mossy garden']);

      // A stopped book resumed from its draft keeps using the same look book.
      pictures.clear();
      await generator.resume(
        request,
        draft: CloudBookDraft.fromJson(saved.single.toJson()),
        onDraft: (_) async {},
      );
      expect(pictures, isEmpty, reason: 'every picture was already kept');
      await generator.drawPage(
        request,
        key: 'cloud-x-2',
        scene: 'a garden',
        page: 2,
        pages: 6,
        lookBook: story.content.lookBook,
      );
      expect(pictures.single['page'], 2);
      expect((pictures.single['look']! as Map)['light'], 'soft dawn');
    },
  );

  test('a story without a look book sends no look and still works', () async {
    final pictures = <Map<String, Object?>>[];
    final client = MockClient((request) async {
      if (request.url.path == '/api/story') {
        return http.Response(
          jsonEncode({
            'title': 'HERO sings',
            'pages': List.filled(6, {
              'scene': 'a garden',
              'text': 'HERO sang.',
            }),
            'look': 'nonsense',
          }),
          200,
        );
      }
      if (request.url.path == '/api/picture') {
        pictures.add(jsonDecode(request.body) as Map<String, Object?>);
      }
      return http.Response(jsonEncode({'image': transparentPixelPhoto}), 200);
    });
    final generator = CloudStoryGenerator(
      client: client,
      store: InMemoryIllustrationStore(),
      profileFor: (_) => child(),
      origin: Uri.parse('https://fiction.test'),
      onPicture: (_, _) {},
    );
    final story = await generator.generate(
      book(profileId: 'miko').content.request,
    );
    expect(story.content.lookBook, isNull);
    expect(pictures, hasLength(6));
    expect(pictures.any((p) => p.containsKey('look')), isFalse);
  });
}
