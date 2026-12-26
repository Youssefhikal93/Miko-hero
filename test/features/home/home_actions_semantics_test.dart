import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/l10n/app_localizations_en.dart';

import '../../support/seeded_device.dart';

/// Verifies that Home's two big actions answer a screen reader's tap.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final text = AppLocalizationsEn();

  setUp(() async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: const <StoryBook>[],
      activeProfileId: 'miko',
    );
  });

  for (final (name, label, route) in <(String, Pattern, String)>[
    ('new story', text.newStory, '/create'),
    ('trophies', RegExp('^${text.readingBadgesTitle}:'), '/kingdom'),
  ]) {
    testWidgets('$name can be opened by a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, route: '/');
      final action = find.semantics.byLabel(label);
      expect(action, findsOne);

      tester.semantics.tap(action);
      await tester.pumpAndSettle();
      expect(appRouter.routerDelegate.currentConfiguration.uri.path, route);
      semantics.dispose();
    });
  }
}
