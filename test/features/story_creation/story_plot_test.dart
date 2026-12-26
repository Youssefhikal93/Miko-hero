import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_plot.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

const _plot = StoryPlot(
  opening: 'sound',
  problem: 'lostThing',
  ending: 'thanks',
);

void main() {
  group('StoryPlot', () {
    test('round-trips and ignores anything malformed', () {
      expect(StoryPlot.tryParse(_plot.toJson()), _plot);
      for (final bad in <Object?>[
        null,
        'x',
        {'opening': 'sound'},
        {'opening': 'a b', 'problem': 'x', 'ending': 'y'},
        {'opening': 'x' * 40, 'problem': 'x', 'ending': 'y'},
        {'opening': 1, 'problem': 'x', 'ending': 'y'},
      ]) {
        expect(StoryPlot.tryParse(bad), isNull);
      }
    });

    test('a book keeps its plot through storage, edits and re-homing', () {
      final plain = book(profileId: 'miko', pageCount: 2);
      final withPlot = StoryBook(
        id: plain.id,
        createdAt: plain.createdAt,
        content: StoryContent(
          title: plain.content.title,
          request: plain.content.request,
          pages: plain.content.pages,
          plot: _plot,
        ),
      );
      expect(plain.toJson()['content'] as Map, isNot(contains('plot')));
      expect(StoryBook.fromJson(plain.toJson()).content.plot, isNull);
      final restored = StoryBook.fromJson(
        jsonDecode(jsonEncode(withPlot.toJson())) as Map<String, Object?>,
      );
      expect(restored.content.plot, _plot);
      expect(restored.content.withProfileId('abbas').plot, _plot);
      final edited = restored.withEditedText(
        title: 'New title',
        pageTexts: [for (final p in restored.content.pages) '${p.text}!'],
        now: DateTime.utc(2026),
      );
      expect(edited.content.plot, _plot);
      expect(edited.withPictureConfirmed(0).content.plot, _plot);
    });

    test('an unfinished book keeps the plot and old drafts still load', () {
      final draft = CloudBookDraft(
        id: 'cloud-1',
        createdAt: DateTime.utc(2026),
        title: 'HERO',
        pages: const [CloudDraftPage(text: 'HERO', scene: 's')],
        plot: _plot,
      );
      expect(CloudBookDraft.fromJson(draft.toJson()).plot, _plot);
      final old = draft.toJson()..remove('plot');
      expect(CloudBookDraft.fromJson(old).plot, isNull);
    });
  });

  group('cloud request', () {
    test(
      'sends only this child\'s last five books and saves the plot',
      () async {
        final bodies = <Map<String, Object?>>[];
        final generator = CloudStoryGenerator(
          client: MockClient((request) async {
            if (request.url.path == '/api/story') {
              bodies.add(jsonDecode(request.body) as Map<String, Object?>);
              return http.Response(
                jsonEncode({
                  'title': 'HERO sings',
                  'plot': _plot.toJson(),
                  'pages': List.filled(6, {
                    'scene': 'a garden',
                    'text': 'HERO.',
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
          plotSeed: 5,
          recentBooks: (_) => [
            for (var i = 0; i < 7; i++)
              book(
                profileId: 'miko',
                id: 's$i',
                title: 'Title $i ${'x' * 200}',
                theme: 'theme $i',
              ),
            book(profileId: 'abbas', id: 'other', title: 'Not mine'),
          ],
        );
        final request = book(profileId: 'miko').content.request;
        final result = await generator.generate(request);
        final history = bodies.single['history']! as List;
        expect(bodies.single['seed'], 5);
        expect(history, hasLength(maximumHistoryBooks));
        expect(
          (history.first as Map)['title'],
          hasLength(lessThanOrEqualTo(80)),
        );
        expect(jsonEncode(history), isNot(contains('Not mine')));
        expect(result.content.plot, _plot);

        // No earlier books: nothing is sent.
        bodies.clear();
        final first = CloudStoryGenerator(
          client: MockClient(
            (r) async => r.url.path == '/api/story'
                ? (() {
                    bodies.add(jsonDecode(r.body) as Map<String, Object?>);
                    return http.Response(
                      jsonEncode({
                        'title': 'HERO',
                        'pages': List.filled(6, {
                          'scene': 's',
                          'text': 'HERO.',
                        }),
                      }),
                      200,
                    );
                  })()
                : http.Response(
                    jsonEncode({'image': transparentPixelPhoto}),
                    200,
                  ),
          ),
          store: InMemoryIllustrationStore(),
          profileFor: (_) => child(),
          origin: Uri.parse('https://fiction.test'),
          onPicture: (_, _) {},
        );
        final plain = await first.generate(request);
        expect(bodies.single.containsKey('history'), isFalse);
        expect(plain.content.plot, isNull);
      },
    );
  });
}
