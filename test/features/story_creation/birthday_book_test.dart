import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/backup/story_share_codec.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_service.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/birthday_book.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/shared_story.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/story_creation/birthday_book_section.dart';
import 'package:miko_hero/features/story_creation/story_request_draft.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

import '../../support/in_memory_illustration_store.dart';
import '../../support/seeded_device.dart';

final _party = BirthdayBook.cleaned(
  age: 7,
  highlights: const ['Learned to swim', 'A trip to the sea'],
  dedication: 'Love, Nana',
);

void main() {
  group('BirthdayBook', () {
    test('clamps the age and bounds, drops blanks, keeps five', () {
      final book = BirthdayBook.cleaned(
        age: 40,
        highlights: [
          '  swam \n far ${'x' * 200}',
          ' ',
          for (var i = 0; i < 8; i++) 'Moment $i',
        ],
        dedication: '  ${'😀' * 300}  ',
      );
      expect(book.age, BirthdayBook.maximumAge);
      expect(book.highlights, hasLength(BirthdayBook.maximumHighlights));
      expect(book.highlights.first, startsWith('swam far xxx'));
      expect(book.highlights.first.length, BirthdayBook.maximumHighlightLength);
      expect(
        book.dedication.runes.length,
        BirthdayBook.maximumDedicationLength,
      );
      expect(BirthdayBook.cleaned(age: 0).age, BirthdayBook.minimumAge);
    });

    test('round-trips; the Worker is told only the age and highlights', () {
      expect(BirthdayBook.fromJson(_party.toJson()), _party);
      expect(BirthdayBook.fromJson(null), isNull);
      expect(_party.toWorkerJson(), {
        'age': 7,
        'highlights': ['Learned to swim', 'A trip to the sea'],
      });
      expect(BirthdayBook.cleaned(age: 5).toJson(), {'age': 5});
      for (final bad in <Object>[
        'text',
        {'highlights': []},
        {'age': '7'},
        {
          'age': 7,
          'highlights': [3],
        },
        {'age': 7, 'dedication': 4},
      ]) {
        expect(() => BirthdayBook.fromJson(bad), throwsFormatException);
      }
    });

    test('edits re-apply the bounds', () {
      expect(_party.withAge(99).age, BirthdayBook.maximumAge);
      expect(_party.withHighlights(['one']).highlights, ['one']);
      expect(_party.withHighlights(const []).highlights, isEmpty);
      expect(_party.withDedication('').dedication, isEmpty);
      expect(_party.withAge(7), _party);
    });
  });

  group('request and draft', () {
    test('a request saved before birthday books still loads, without one', () {
      final saved = _request(null).toJson();
      expect((saved['prompt']! as Map).containsKey('birthday'), isFalse);
      expect(StoryRequest.fromJson(saved).prompt.birthday, isNull);
      final back = StoryRequest.fromJson(
        jsonDecode(jsonEncode(_request(_party).toJson()))
            as Map<String, Object?>,
      );
      expect(back.prompt.birthday, _party);
      expect(back.withProfileId('other').prompt.birthday, _party);
    });

    test('a child with no birth date still gets a book; a dated one leaks '
        'no date into the request', () {
      final undated = _draft(child(legacyAge: 6)).withBirthday(_party);
      expect(undated.toRequest().prompt.birthday, _party);
      final dated = _draft(
        child(birthDate: DateTime(2019, 3, 4)),
      ).withBirthday(_party);
      final json = jsonEncode(dated.toRequest().toJson());
      expect(json, isNot(contains('2019')));
      expect(json, isNot(contains('03-04')));
      expect(json, isNot(contains('birthDate')));
    });

    test('another child never starts from it, the same child keeps it', () {
      final draft = _draft(child()).withBirthday(_party);
      expect(draft.withHero(child()).birthday, _party);
      expect(
        draft.withHero(child(id: 'abbas', name: 'Abbas')).birthday,
        isNull,
      );
      expect(draft.withRefreshedHero(child()).birthday, _party);
      expect(draft.withBirthday(null).toRequest().prompt.birthday, isNull);
    });
  });

  test('the age offered is the birthday just had or coming up', () {
    final hero = child(birthDate: DateTime(2019, 3, 4));
    expect(birthdayAgeFor(hero, DateTime(2026, 2, 20)), 7);
    expect(birthdayAgeFor(hero, DateTime(2026, 3, 10)), 7);
    expect(birthdayAgeFor(hero, DateTime(2026, 10)), 7);
    expect(birthdayAgeFor(child(legacyAge: 6), DateTime(2026)), 6);
  });

  group('suggestions', () {
    test('come only from this child\'s own approved books, once each', () {
      final mine = _bookWith(
        'a',
        'miko',
        title: 'The moon garden',
        memory: const StoryMemory(
          event: 'First day of school',
          object: 'Red bag',
        ),
      );
      final again = _bookWith('b', 'miko', title: 'the moon garden');
      final sibling = _bookWith(
        'c',
        'abbas',
        title: 'Abbas and the sea',
        memory: const StoryMemory(event: 'Sibling secret'),
      );
      final draft = _bookWith(
        'd',
        'miko',
        title: 'Unapproved',
        status: StoryReviewStatus.draft,
      );
      expect(
        birthdayHighlightSuggestions([mine, again, sibling, draft], 'miko'),
        ['First day of school', 'Red bag', 'The moon garden'],
      );
      expect(birthdayHighlightSuggestions([mine], null), isEmpty);
      expect(birthdayHighlightSuggestions(const [], 'miko'), isEmpty);
    });
  });

  group('section', () {
    testWidgets(
      'typed, picked, edited and removed highlights are what is sent',
      (tester) async {
        BirthdayBook? latest;
        var calls = 0;
        await tester.pumpWidget(
          _host(
            BirthdayBookSection(
              defaultAge: 6,
              suggestions: const ['Learned to swim', 'A trip to the sea'],
              onChanged: (b) {
                latest = b;
                calls++;
              },
            ),
          ),
        );
        expect(find.byKey(const ValueKey('birthday-age')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('birthday-book-switch')));
        await tester.pump();
        expect(latest, BirthdayBook.cleaned(age: 6));

        await tester.tap(find.byKey(const ValueKey('birthday-age-up')));
        await tester.pump();
        expect(latest!.age, 7);

        await tester.tap(find.byKey(const ValueKey('birthday-suggestion-0')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('birthday-highlight-add')));
        await tester.pump();
        await tester.enterText(
          find.byKey(const ValueKey('birthday-highlight-1')),
          'New bike',
        );
        expect(latest!.highlights, ['Learned to swim', 'New bike']);

        await tester.enterText(
          find.byKey(const ValueKey('birthday-highlight-0')),
          'Learned to dive',
        );
        expect(latest!.highlights, ['Learned to dive', 'New bike']);

        await tester.tap(
          find.byKey(const ValueKey('birthday-highlight-remove-0')),
        );
        await tester.pump();
        expect(latest!.highlights, ['New bike']);

        await tester.enterText(
          find.byKey(const ValueKey('birthday-dedication')),
          'Love, Nana',
        );
        expect(latest!.dedication, 'Love, Nana');

        for (var i = 1; i < BirthdayBook.maximumHighlights; i++) {
          final add = find.byKey(const ValueKey('birthday-highlight-add'));
          await tester.ensureVisible(add);
          await tester.tap(add);
          await tester.pump();
          await tester.enterText(
            find.byKey(ValueKey('birthday-highlight-$i')),
            'Moment $i',
          );
        }
        expect(latest!.highlights, hasLength(BirthdayBook.maximumHighlights));
        expect(
          find.byKey(const ValueKey('birthday-highlight-add')),
          findsNothing,
        );

        await tester.ensureVisible(
          find.byKey(const ValueKey('birthday-book-switch')),
        );
        await tester.tap(find.byKey(const ValueKey('birthday-book-switch')));
        await tester.pump();
        expect(latest, isNull);
        expect(calls, greaterThan(5));
      },
    );

    testWidgets('fits 375 px, large text and right-to-left', (tester) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: BirthdayBookSection(
                defaultAge: 6,
                birthday: _party,
                suggestions: const ['A long earlier title about the moon'],
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('birthday-age')), findsOneWidget);
    });

    testWidgets('the preview lists exactly what is sent', (tester) async {
      late AppLocalizations t;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) {
              t = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(birthdayPreviewLines(t, null), isEmpty);
      final lines = birthdayPreviewLines(t, _party);
      expect(lines, hasLength(4));
      expect(lines.join('\n'), contains('7'));
      expect(lines.join('\n'), contains('Learned to swim'));
      expect(lines.last, contains('Love, Nana'));
    });
  });

  group('cloud request', () {
    test('sends the same age and highlights on every attempt', () async {
      final bodies = <Map<String, Object?>>[];
      final generator = CloudStoryGenerator(
        client: MockClient((request) async {
          final payload = jsonDecode(request.body) as Map<String, Object?>;
          if (request.url.path == '/api/story') {
            bodies.add(payload);
            return http.Response(
              jsonEncode({
                'title': 'HERO turns seven',
                'pages': List.filled(6, {
                  'scene': 'a cake',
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
        profileFor: (_) => child(birthDate: DateTime(2019, 3, 4)),
        origin: Uri.parse('https://fiction.test'),
        onPicture: (_, _) {},
      );
      final request = _request(_party);
      await generator.generate(request);
      await generator.generate(StoryRequest.fromJson(request.toJson()));
      await generator.generate(_request(null));
      await generator.generate(
        _request(_party.withHighlights(['Miko and the kite'])),
      );

      expect(bodies[0]['birthday'], {
        'age': 7,
        'highlights': ['Learned to swim', 'A trip to the sea'],
      });
      expect(bodies[1]['birthday'], bodies[0]['birthday']);
      expect(bodies[2].containsKey('birthday'), isFalse);
      // An earlier title offered as a highlight never carries the name along.
      expect((bodies[3]['birthday']! as Map)['highlights'], [
        'HERO and the kite',
      ]);
      for (final body in bodies) {
        final text = jsonEncode(body);
        expect(text, isNot(contains('Nana')));
        expect(text, isNot(contains('2019-03-04')));
      }
    });
  });

  group('keeping the book', () {
    test('a story file and a backup carry the birthday choices', () async {
      final story = _bookWith('s', 'miko', birthday: _party);
      final shared = SharedStory(story: story, heroName: 'Miko');
      final restored = await StoryShareCodec().decode(
        await StoryShareCodec().encode(shared, 'family-safe-password'),
        'family-safe-password',
      );
      expect(restored.story.content.request.prompt.birthday, _party);
      expect(restored.toJson(), shared.toJson());

      final profile = child(birthDate: DateTime(2019, 3, 4));
      final state = AppState.validated(
        locale: const Locale('en'),
        profiles: [profile],
        stories: [story],
        activeProfileId: profile.id,
      );
      final backup = EncryptedBackupCodec();
      final again = await backup.decode(
        await backup.encode(state, 'family-safe-password'),
        'family-safe-password',
      );
      expect(again.stories.single.content.request.prompt.birthday, _party);
      expect(again.toJson(), state.toJson());
      // The story file never names the birth date, only the age.
      expect(jsonEncode(shared.toJson()), isNot(contains('2019')));
    });

    test('the PDF sheet starts on the dedication with the date off', () async {
      final options = StoryPdfOptions.forBook(_party);
      expect(options.dedication, 'Love, Nana');
      expect(options.showDate, isFalse);
      expect(StoryPdfOptions.forBook(null), const StoryPdfOptions());

      final story = _bookWith('s', 'miko', birthday: _party);
      // Everything the printed pages are made from holds no birth date.
      expect(jsonEncode(story.toJson()), isNot(contains('2019')));
      final dated = await StoryPdfService().build(story);
      final birthdayPdf = await StoryPdfService().build(
        story,
        options: options,
      );
      expect(birthdayPdf, isNot(dated));
    });
  });
}

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

StoryRequestDraft _draft(ChildProfile hero) => const StoryRequestDraft(
  language: AppLanguage.english,
).withHero(hero).withTheme('a moon garden').withMoral('kindness');

StoryRequest _request(BirthdayBook? birthday) {
  final base = book(profileId: 'miko').content.request;
  return StoryRequest(
    hero: base.hero,
    prompt: StoryPrompt(
      theme: base.theme,
      moral: base.moral,
      preferences: base.prompt.preferences,
      birthday: birthday,
    ),
    presentation: base.presentation,
  );
}

StoryBook _bookWith(
  String id,
  String profileId, {
  String title = 'The moon garden',
  StoryMemory memory = StoryMemory.none,
  BirthdayBook? birthday,
  StoryReviewStatus status = StoryReviewStatus.approved,
}) {
  final base = book(
    profileId: profileId,
    id: id,
    title: title,
    reviewStatus: status,
  );
  final request = base.content.request;
  return StoryBook(
    id: base.id,
    createdAt: base.createdAt,
    reviewStatus: status,
    content: StoryContent(
      title: title,
      request: StoryRequest(
        hero: request.hero,
        prompt: StoryPrompt(
          theme: request.theme,
          moral: request.moral,
          preferences: request.prompt.preferences,
          memory: memory,
          birthday: birthday,
        ),
        presentation: request.presentation,
      ),
      pages: base.content.pages,
    ),
  );
}
