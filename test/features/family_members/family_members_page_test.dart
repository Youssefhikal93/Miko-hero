import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/family_members/family_members_controller.dart';

import '../../support/seeded_device.dart';

/// A parent saving, changing and removing the people who can join a story.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const nana = FamilyMember(
    id: 'person-1',
    name: 'Nana',
    role: FamilyMemberRole.grandmother,
    photoBase64: transparentPixelPhoto,
  );

  testWidgets('the family page links to the people and counts them', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: const <FamilyMember>[nana],
    );
    await pumpApp(tester, route: '/settings/family');

    expect(find.text('1 person'), findsOneWidget);
    await _tapKey(tester, 'settings-manage-people');
    await tester.pumpAndSettle();

    expect(find.text('Nana'), findsOneWidget);
    expect(find.text('Grandmother'), findsOneWidget);
  });

  testWidgets('a parent adds a person with a name and a role', (tester) async {
    await seedDevice(profiles: <ChildProfile>[child()]);
    await pumpApp(tester, route: '/settings/family/people');

    expect(find.text('Nobody saved yet'), findsOneWidget);
    await _tapKey(tester, 'family-member-add');
    await tester.pumpAndSettle();
    await _tapKey(tester, 'family-member-save');
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a name.'),
      findsOneWidget,
      reason: 'name is needed',
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('family-member-name')),
      'Uncle Ben',
    );
    await _tapKey(tester, 'family-role-father');
    await tester.pump();
    await _tapKey(tester, 'family-member-save');
    await tester.pumpAndSettle();

    final saved = _state(tester).familyMembers.single;
    expect(saved.name, 'Uncle Ben');
    expect(saved.role, FamilyMemberRole.father);
    expect(saved.hasPhoto, isFalse);
    expect(find.text('Uncle Ben'), findsOneWidget);
    final reopened = await LocalRepository.open();
    expect((await reopened.readState()).familyMembers.single.name, 'Uncle Ben');
  });

  testWidgets('a parent edits and then deletes a person', (tester) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: const <FamilyMember>[nana],
    );
    await pumpApp(tester, route: '/settings/family/people');

    await _tapKey(tester, 'family-member-person-1');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('family-member-name')),
      'Granny',
    );
    await _tapKey(tester, 'family-member-photo-remove');
    await tester.pump();
    await _tapKey(tester, 'family-member-save');
    await tester.pumpAndSettle();

    final edited = _state(tester).familyMembers.single;
    expect(edited.id, 'person-1');
    expect(edited.name, 'Granny');
    expect(edited.hasPhoto, isFalse);

    await _tapKey(tester, 'family-member-person-1');
    await tester.pumpAndSettle();
    await _tapKey(tester, 'family-member-delete');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete permanently'));
    await tester.pumpAndSettle();

    expect(_state(tester).familyMembers, isEmpty);
  });

  testWidgets('the editor fits 375 px wide, at text scale 2, right to left', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 720);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: const <FamilyMember>[nana],
      locale: const Locale('ar'),
    );
    await pumpApp(tester, route: '/settings/family/people');

    await _tapKey(tester, 'family-member-person-1');
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey<String>('family-member-save')),
      findsOneWidget,
    );
    expect(
      Directionality.of(tester.element(find.byType(TextField).first)),
      TextDirection.rtl,
    );
  });

  testWidgets('the controller refuses a thirteenth person', (tester) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: <FamilyMember>[
        for (var i = 0; i < maximumFamilyMembers; i++)
          FamilyMember(id: 'p$i', name: 'Sam', role: FamilyMemberRole.friend),
      ],
    );
    await pumpApp(tester, route: '/settings/family/people');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );

    await expectLater(
      container
          .read(familyMembersControllerProvider)
          .save(name: 'One more', role: FamilyMemberRole.friend),
      throwsA(isA<FamilyMemberLimitException>()),
    );
    expect(_state(tester).familyMembers, hasLength(maximumFamilyMembers));
  });

  testWidgets('erasing family data removes the saved people', (tester) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: const <FamilyMember>[nana],
    );
    await pumpApp(tester, route: '/settings/family/people');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );

    await container.read(libraryTransactionProvider).clearFamilyData();

    expect(_state(tester).familyMembers, isEmpty);
    final reopened = await LocalRepository.open();
    expect((await reopened.readState()).familyMembers, isEmpty);
  });
}

AppState _state(WidgetTester tester) {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  );
  return container.read(appControllerProvider).requireValue;
}

/// Scrolls a control of the editor sheet into view, then taps it.
Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
