import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_router.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/security/parent_security.dart';
import 'package:miko_hero/core/security/parent_security_service.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/settings/parent_access_controller.dart';

import '../support/seeded_device.dart';

/// The reading limit as a family meets it: Home, Create, the shelf, Settings.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pin = '4729';
  final service = ParentSecurityService(deriver: _fakeDeriver);
  final overrides = [parentSecurityServiceProvider.overrideWithValue(service)];
  const newStory = ValueKey<String>('home-new-story');

  setUp(() => appRouter.go('/'));

  List<StoryBook> books(int count, {StoryReviewStatus? status}) => <StoryBook>[
    for (var index = 0; index < count; index++)
      book(
        id: 'story-$index',
        profileId: 'miko',
        title: 'Book $index',
        createdAt: DateTime.utc(2026, 8, 17, 1 + index),
        reviewStatus: status ?? StoryReviewStatus.approved,
      ),
  ];

  testWidgets('Home keeps New story above Keep reading, as a button', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: books(1),
      activeProfileId: 'miko',
    );
    await pumpApp(tester, overrides: overrides);

    expect(find.text('New story'), findsOneWidget);
    final top = tester.getTopLeft(find.byKey(newStory)).dy;
    final book = tester.getTopLeft(
      find.byKey(const ValueKey<String>('home-keep-reading')),
    );
    expect(top, lessThan(book.dy));
    expect(find.byType(InkWell), findsWidgets);
  });

  testWidgets('at the limit Home invites a read and opens the book', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: books(3),
      activeProfileId: 'miko',
    );
    await pumpApp(tester, overrides: overrides);

    expect(find.text('Read a book first'), findsOneWidget);
    expect(find.text('New story'), findsNothing);
    await tester.tap(find.byKey(newStory));
    await tester.pumpAndSettle();
    expect(find.text('Page 1 of 2'), findsOneWidget);
  });

  testWidgets('with only drafts left Home leads to the parent review', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: books(3, status: StoryReviewStatus.draft),
      activeProfileId: 'miko',
    );
    await pumpApp(tester, overrides: overrides);

    expect(find.text('A grown-up has a story to check'), findsOneWidget);
    await tester.tap(find.byKey(newStory));
    await tester.pumpAndSettle();
    expect(appRouter.state.uri.path, '/review');
  });

  testWidgets('a direct link to Create pauses, and a sibling is free', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[
        child(),
        child(id: 'abbas', name: 'Abbas', gender: ChildGender.boy),
      ],
      stories: books(3),
      activeProfileId: 'miko',
    );
    await pumpApp(tester, route: '/create', overrides: overrides);

    expect(find.byKey(const ValueKey<String>('story-submit')), findsNothing);
    await tester.tap(find.byKey(const ValueKey<String>('story-hero-miko')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('story-read-first')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('story-next-step')), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('story-hero-abbas')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('story-read-first')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('story-next-step')),
      findsOneWidget,
    );
  });

  testWidgets('the paused invitation fits in Arabic at large type', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seedDevice(
      profiles: <ChildProfile>[child()],
      stories: books(3),
      activeProfileId: 'miko',
      locale: const Locale('ar'),
    );
    await pumpApp(tester, overrides: overrides);
    expect(tester.takeException(), isNull);
    appRouter.go('/create');
    await tester.pumpAndSettle();
    // Whatever the plain form already does at this size is not this test's.
    tester.takeException();
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('story-hero-miko')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('story-hero-miko')));
    await tester.pumpAndSettle();
    final overflow = tester.takeException();
    expect(overflow, isNull, reason: '$overflow');
    expect(
      find.byKey(const ValueKey<String>('story-read-first')),
      findsOneWidget,
    );
  });

  testWidgets('without a PIN the limit cannot be changed, and says why', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await seedDevice(profiles: <ChildProfile>[child()]);
    await pumpApp(tester, route: '/settings/safety', overrides: overrides);

    await tester.tap(
      find.byKey(const ValueKey<String>('settings-unread-limit')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Set a parent PIN first'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('unread-limit-5')), findsNothing);
    await tester.tap(
      find.byKey(const ValueKey<String>('unread-limit-pin-first-ok')),
    );
    await tester.pumpAndSettle();
    expect(
      (await (await LocalRepository.open()).readState()).unreadStoryLimit,
      3,
    );
  });

  testWidgets('a wrong PIN keeps Settings closed; the right one changes it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await seedDevice(profiles: <ChildProfile>[child()]);
    final repository = await LocalRepository.open();
    await repository.saveParentSecurity(await service.createRecord(pin));
    await pumpApp(tester, route: '/settings/safety', overrides: overrides);

    await tester.enterText(find.byType(TextField).last, '1111');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('settings-unread-limit')),
      findsNothing,
    );

    await tester.enterText(find.byType(TextField).last, pin);
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('settings-unread-limit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('unread-limit-5')));
    await tester.pumpAndSettle();

    expect((await repository.readState()).unreadStoryLimit, 5);
  });
}

Future<Uint8List> _fakeDeriver(ParentPinDerivation derivation) async {
  final pinBytes = utf8.encode(derivation.pin);
  return Uint8List.fromList(
    List<int>.generate(
      parentSecurityHashLength,
      (index) =>
          (pinBytes[index % pinBytes.length] +
              derivation.salt[index % derivation.salt.length]) &
          0xFF,
    ),
  );
}
