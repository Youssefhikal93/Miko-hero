import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/family_volume_service.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/library/family_volume_controller.dart';
import 'package:miko_hero/features/library/family_volume_page.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

import '../../support/fake_encrypted_file_picker.dart';
import '../../support/in_memory_illustration_store.dart';

StoryBook _story(String id, {String? illustration}) => StoryBook(
  id: id,
  createdAt: DateTime.utc(2026, 8, 18),
  content: StoryContent(
    title: 'Book $id',
    request: StoryRequest(
      hero: const StoryHero(
        profileId: 'profile-nora',
        name: 'Nora',
        gender: ChildGender.girl,
      ),
      prompt: const StoryPrompt(
        theme: 'Stars',
        moral: 'Kindness',
        preferences: ChildStoryPreferences(),
      ),
      presentation: StoryPresentation(
        language: AppLanguage.english,
        length: StoryLength.short,
        style: IllustrationStyle.pictureBook,
      ),
    ),
    pages: <StoryPage>[
      StoryPage(
        number: 1,
        text: 'Nora found a kind dragon.',
        sceneDescription: illustration == null
            ? 'A dragon'
            : BridgeStoryProvenance(
                scene: 'A dragon',
                storyId: 'x',
                illustrationId: illustration,
              ).toSceneDescription(),
      ),
    ],
  ),
);

ProviderContainer _container(FakeEncryptedFilePicker file) {
  final container = ProviderContainer(
    overrides: [
      illustrationStoreProvider.overrideWithValue(InMemoryIllustrationStore()),
      encryptedFilePickerProvider.overrideWithValue(file),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the controller prepares a volume and saves nothing itself', () async {
    final file = FakeEncryptedFilePicker();
    final controller = _container(file).read(familyVolumeControllerProvider);

    final pdf = await controller.prepare(
      FamilyVolumeRequest(
        stories: <StoryBook>[
          _story('a', illustration: 'gone'),
          _story('b'),
        ],
        options: const FamilyVolumeOptions(),
      ),
      language: AppLanguage.english,
      fallbackTitle: 'Our family book',
    );

    expect(pdf.title, 'Our family book');
    expect(pdf.fileName, 'Our family book.pdf');
    expect(pdf.gaps.single.bookTitle, 'Book a');
    expect(file.savedBytes, isNull);
  });

  test('cancelling writes nothing and a draft is refused', () async {
    final file = FakeEncryptedFilePicker();
    final controller = _container(file).read(familyVolumeControllerProvider);
    final token = LineArtToken()..cancel();

    await expectLater(
      controller.prepare(
        FamilyVolumeRequest(
          stories: <StoryBook>[_story('a')],
          options: const FamilyVolumeOptions(),
        ),
        language: AppLanguage.english,
        fallbackTitle: 'x',
        token: token,
      ),
      throwsA(isA<FamilyVolumeCancelled>()),
    );
    await expectLater(
      controller.prepare(
        FamilyVolumeRequest(
          stories: const <StoryBook>[],
          options: const FamilyVolumeOptions(),
        ),
        language: AppLanguage.english,
        fallbackTitle: 'x',
      ),
      throwsA(isA<FamilyVolumeException>()),
    );
    expect(file.savedBytes, isNull);
  });

  group('chooser', () {
    Future<FamilyVolumeRequest?> open(
      WidgetTester tester,
      List<StoryBook> books,
      Future<void> Function() drive, {
      Locale locale = const Locale('en'),
      double scale = 1,
      Size size = const Size(800, 1600),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      FamilyVolumeRequest? answer;
      var done = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                answer = await Navigator.of(context).push<FamilyVolumeRequest>(
                  MaterialPageRoute<FamilyVolumeRequest>(
                    builder: (_) => FamilyVolumePage(
                      candidates: books,
                      defaultTitle: 'Our family book',
                    ),
                  ),
                );
                done = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await drive();
      await tester.pumpAndSettle();
      return done ? answer : null;
    }

    testWidgets('books are added, ordered and returned with the title', (
      tester,
    ) async {
      final books = <StoryBook>[_story('a'), _story('b'), _story('c')];
      final answer = await open(tester, books, () async {
        final make = find.byKey(const ValueKey<String>('family-book-make'));
        expect(tester.widget<FilledButton>(make).onPressed, isNull);
        for (final id in <String>['c', 'a', 'b']) {
          final add = find.descendant(
            of: find.byKey(ValueKey<String>('available-$id')),
            matching: find.byIcon(Icons.add_circle_rounded),
          );
          await tester.ensureVisible(add);
          await tester.tap(add);
          await tester.pumpAndSettle();
        }
        // The first book chosen (c) moves down one place: c, a, b becomes a, c, b.
        final down = find.descendant(
          of: find.byKey(const ValueKey<String>('chosen-c')),
          matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
        );
        await tester.tap(down);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey<String>('family-book-title')),
          'Our year',
        );
        await tester.ensureVisible(make);
        await tester.tap(make);
      });

      expect(answer!.stories.map((s) => s.id), <String>['a', 'c', 'b']);
      expect(answer.options.title, 'Our year');
      expect(answer.options.includeCoverPhotos, isFalse);
    });

    testWidgets('only the books handed in are offered, and none says so', (
      tester,
    ) async {
      await open(tester, const <StoryBook>[], () async {
        expect(
          find.text(
            'There are no approved books yet. Drafts are never included.',
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('no more than the limit can be added', (tester) async {
      final books = <StoryBook>[
        for (var i = 0; i < maxVolumeBooks + 2; i++) _story('s$i'),
      ];
      await open(tester, books, () async {
        for (var i = 0; i < maxVolumeBooks; i++) {
          final add = find.descendant(
            of: find.byKey(ValueKey<String>('available-s$i')),
            matching: find.byIcon(Icons.add_circle_rounded),
          );
          await tester.ensureVisible(add);
          await tester.tap(add);
          await tester.pumpAndSettle();
        }
        final next = find.descendant(
          of: find.byKey(const ValueKey<String>('available-s$maxVolumeBooks')),
          matching: find.byType(IconButton),
        );
        expect(tester.widget<IconButton>(next).onPressed, isNull);
      });
    });

    testWidgets('fits 375 px wide at text scale 2, right to left', (
      tester,
    ) async {
      await open(
        tester,
        <StoryBook>[_story('a'), _story('b')],
        () async {
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey<String>('available-a')),
            200,
          );
          final add = find.descendant(
            of: find.byKey(const ValueKey<String>('available-a')),
            matching: find.byIcon(Icons.add_circle_rounded),
          );
          await tester.tap(add);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
        locale: const Locale('ar'),
        scale: 2,
        size: const Size(375, 700),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
