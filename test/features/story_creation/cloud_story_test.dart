import 'dart:convert';

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/story_models.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

/// Exercises the reference, story, cache and print path with no network.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final limited in [false, true]) {
    test(
      limited
          ? 'quota failure keeps the finished drawings for resuming'
          : 'each page uses the portrait and the approved book prints',
      () async {
        final store = InMemoryIllustrationStore();
        final request = book(profileId: 'miko').content.request;
        final calls = <String>[];
        var profile = child();
        var portraits = 0;
        var covers = 0;
        final pageReferences = <String>[];

        final client = MockClient((request) async {
          expect(request.url.origin, 'https://fiction.test');
          expect(request.headers['X-Hero-Consent'], 'portrait-v1');
          expect(request.body, isNot(contains('Miko')));
          final payload = jsonDecode(request.body) as Map<String, Object?>;
          final references = (payload['references'] as List?)
              ?.cast<Map<String, Object?>>();
          // A hero is drawn from the face first; a page sends the drawn hero last.
          final sent = references == null
              ? payload['photo']! as String
              : (request.url.path == '/api/hero'
                    ? references.first['image']! as String
                    : references.last['image']! as String);
          calls.add(sent);
          if (request.url.path == '/api/story') {
            expect(payload['textAmount'], 'some');
            expect(payload.containsKey('mood'), isFalse);
            expect(payload.containsKey('memory'), isFalse);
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
          if (request.url.path == '/api/hero') {
            portraits++;
            return http.Response(jsonEncode({'image': calls.last}), 200);
          }
          if (request.url.path == '/api/cover') {
            // The cover is drawn from the same two references as the pages.
            expect(references, hasLength(2));
            expect(payload['scene'], 'a garden');
            covers++;
            return http.Response(
              jsonEncode({'image': transparentPixelPhoto}),
              200,
            );
          }
          pageReferences.add(calls.last);
          if (limited && calls.length == 4) return http.Response('', 429);
          return http.Response(
            jsonEncode({'image': transparentPixelPhoto}),
            200,
          );
        });
        final generator = CloudStoryGenerator(
          client: client,
          store: store,
          profileFor: (_) => profile,
          origin: Uri.parse('https://fiction.test'),
          onPicture: (_, _) {},
        );
        if (limited) {
          await expectLater(
            generator.generate(request),
            throwsA(CloudFailure.quota),
          );
          expect(store.illustrationIds, hasLength(2));
          expect(store.illustrationIds.first, startsWith('hero-'));
          return;
        }
        final draft = await generator.generate(request);
        expect(calls, hasLength(9));
        expect(covers, 1);
        expect(pageReferences.toSet(), hasLength(1));
        expect(calls.first, startsWith('iVBOR'));
        expect(draft.content.title, 'Miko sings');
        expect(draft.reviewStatus, StoryReviewStatus.draft);
        expect(BridgeStoryProvenance.storyIdOf(draft), isNull);
        final ids = BridgeStoryProvenance.illustrationIdsOf(draft);
        // Six pages, then the cover under its own key.
        expect(ids, hasLength(7));
        expect(ids.last, endsWith('-cover'));
        expect(draft.content.coverId, ids.last);
        final images = <String, Uint8List>{
          for (final id in ids) id: (await store.read(id))!.bytes,
        };
        final pdf = await StoryPdfService().build(
          draft.withReviewStatus(StoryReviewStatus.approved),
          illustrationBytesById: images,
        );
        expect(ascii.decode(pdf.take(4).toList()), '%PDF');
        await generator.generate(request);
        expect(portraits, 1);
        expect(pageReferences.toSet(), hasLength(1));
        final newPhoto = await rootBundle.load(
          'assets/brand/generated/brand_logo.png',
        );
        profile = child(
          photoBase64: base64Encode(newPhoto.buffer.asUint8List()),
        );
        await generator.generate(request);
        expect(portraits, 2);
        expect(pageReferences.last, isNot(pageReferences.first));
        expect(pageReferences.skip(12).toSet(), hasLength(1));
        expect(
          store.illustrationIds.where((id) => id.startsWith('hero-')),
          hasLength(1),
        );
      },
    );
  }
}
