import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/shared/app_icons.dart';

import '../../support/seeded_device.dart';

/// What the Cloudflare edition leaves out, beside the PC edition that keeps it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Settings leaves the PC out and keeps a quiet way to About', (
    tester,
  ) async {
    await _storeFamily();
    await _pump(tester, '/settings');

    for (final group in <String>[
      'family',
      'reading',
      'safety',
      'data',
      'apps',
    ]) {
      expect(_row(group), findsOneWidget, reason: '$group stays');
    }
    for (final group in <String>['pc', 'cloud', 'about']) {
      expect(_row(group), findsNothing, reason: '$group is not a row');
    }
    expect(tester.takeException(), isNull);

    final about = find.byKey(const ValueKey<String>('settings-about-link'));
    await tester.ensureVisible(about);
    await tester.pumpAndSettle();
    await tester.tap(about);
    await tester.pumpAndSettle();

    expect(find.textContaining('Fluent Emoji'), findsOneWidget);
  });

  for (final status in <GenerationJobStatus>[
    GenerationJobStatus.queued,
    GenerationJobStatus.failed,
  ]) {
    testWidgets('a ${status.name} story adds the row until it is gone', (
      tester,
    ) async {
      await _storeFamily();
      await (await LocalRepository.open()).saveGenerationJobs(<GenerationJob>[
        _job(status),
      ]);
      await _pump(tester, '/settings');

      expect(_row('cloud'), findsOneWidget);
      await tester.tap(_row('cloud'));
      await tester.pumpAndSettle();
      expect(_row('cloud'), findsNothing, reason: 'the retry page opened');

      final remove = find.byTooltip('Remove from queue');
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove from queue').last);
      await tester.pumpAndSettle();
      appRouter.go('/settings');
      await tester.pumpAndSettle();

      expect(_row('family'), findsOneWidget);
      expect(_row('cloud'), findsNothing);
    });
  }

  for (final isCloud in <bool>[true, false]) {
    final edition = isCloud ? 'Cloudflare' : 'PC';

    testWidgets('the Reading page on the $edition edition', (tester) async {
      await _storeFamily();
      await _pump(tester, '/settings/reading', isCloud: isCloud);

      expect(
        find.byIcon(AppIcons.narrationPlay),
        isCloud ? findsNothing : findsOneWidget,
      );
      expect(find.byType(SwitchListTile), findsOneWidget);
    });
  }

  testWidgets('books still travel between devices as files', (tester) async {
    await _storeFamily();
    await _pump(tester, '/settings/data');

    expect(
      find.byKey(const ValueKey<String>('settings-import-story')),
      findsOneWidget,
    );

    appRouter.go('/library');
    await tester.pumpAndSettle();
    final menu = find.byIcon(AppIcons.moreActions).first;
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();

    expect(find.text('Save story file'), findsOneWidget);
  });
}

/// The Settings root's row for [group].
Finder _row(String group) {
  return find.byKey(ValueKey<String>('settings-group-$group'));
}

/// Opens [route] on a phone in the requested edition, whatever the build says.
Future<void> _pump(
  WidgetTester tester,
  String route, {
  bool isCloud = true,
}) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpApp(
    tester,
    route: route,
    overrides: [cloudEditionProvider.overrideWithValue(isCloud)],
  );
}

/// Stores one child with one finished book.
Future<void> _storeFamily() {
  return seedDevice(
    profiles: <ChildProfile>[child()],
    stories: <StoryBook>[book(profileId: 'miko')],
    activeProfileId: 'miko',
  );
}

/// One saved request left at [status].
GenerationJob _job(GenerationJobStatus status) {
  final hero = child();
  return GenerationJob(
    id: 'generation-1',
    createdAt: DateTime.utc(2026, 8, 18),
    status: status,
    request: StoryRequest(
      hero: StoryHero(profileId: hero.id, name: hero.name, gender: hero.gender),
      prompt: const StoryPrompt(
        theme: 'moon garden',
        moral: 'kindness',
        preferences: ChildStoryPreferences(),
      ),
      presentation: const StoryPresentation(
        language: AppLanguage.english,
        length: StoryLength.short,
        style: IllustrationStyle.pictureBook,
      ),
    ),
  );
}
