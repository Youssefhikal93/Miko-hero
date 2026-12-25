import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/security/parent_security.dart';
import 'package:miko_hero/core/security/parent_security_service.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/settings/parent_access_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/story_memory_section.dart';
import 'package:miko_hero/features/story_creation/story_people_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

import '../../support/seeded_device.dart';

const _omar = FamilyMember(
  id: 'person-omar',
  name: 'Omar',
  role: FamilyMemberRole.friend,
);

/// Giving a person a photo in the middle of making a story.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = ParentSecurityService(deriver: _fakeDeriver);

  testWidgets('a role becomes a saved person and the form keeps its words', (
    tester,
  ) async {
    _answerPhotoPicks(tester);
    await seedDevice(profiles: <ChildProfile>[child()]);
    await _openPeople(tester);
    await _tap(tester, 'world-1');
    final event = find.byKey(const ValueKey<String>('story-memory-event'));
    await _tap(tester, 'story-memory');
    await tester.enterText(event, 'First day of school');

    await _tap(tester, 'story-person-grandmother');
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-person-name-grandmother')),
      'Nana',
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'story-person-photo-grandmother');

    expect(
      tester.widget<TextField>(_editorName).controller!.text,
      'Nana',
      reason: 'the typed name is not asked for again',
    );
    await _pickPhoto(tester);
    await _tap(tester, 'family-member-save');

    final saved = _state(tester).familyMembers.single;
    expect(saved.name, 'Nana');
    expect(saved.role, FamilyMemberRole.grandmother);
    expect(saved.photoBase64, transparentPixelPhoto);
    // Still on the same step, now as a chosen saved person.
    expect(
      find.byKey(const ValueKey<String>('story-person-name-grandmother')),
      findsNothing,
    );
    expect(_isChosen(tester, saved.id), isTrue);
    expect(
      tester.widget<TextField>(event).controller!.text,
      'First day of school',
    );
    await _tap(tester, 'story-next-step');
    expect(
      find.byKey(const ValueKey<String>('story-moral')),
      findsOneWidget,
      reason: 'the adventure chosen before is still there',
    );
  });

  testWidgets('a locked parent area asks once, and refusing opens nothing', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: const <FamilyMember>[_omar],
    );
    final repository = await LocalRepository.open();
    await repository.saveParentSecurity(await service.createRecord('4729'));
    await _openPeople(
      tester,
      overrides: [parentSecurityServiceProvider.overrideWithValue(service)],
    );

    await _tap(tester, 'story-person-photo-person-omar');
    expect(find.text('Parent area locked'), findsOneWidget);
    expect(_editorName, findsNothing);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(_editorName, findsNothing);
    expect(_isChosen(tester, 'person-omar'), isFalse);

    await _tap(tester, 'story-person-photo-person-omar');
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      '4729',
    );
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(_editorName).controller!.text, 'Omar');
    await _tap(tester, 'family-member-save');
    expect(_isChosen(tester, 'person-omar'), isTrue);

    await _tap(tester, 'story-person-add');
    expect(find.text('Parent area locked'), findsNothing);
    expect(_editorName, findsOneWidget);
  });

  testWidgets('a household that saved twelve people is told so', (
    tester,
  ) async {
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: <FamilyMember>[
        for (var i = 0; i < maximumFamilyMembers; i++)
          FamilyMember(id: 'p$i', name: 'Sam', role: FamilyMemberRole.friend),
      ],
    );
    await _openPeople(tester);

    await _tap(tester, 'story-person-mother');
    await _tap(tester, 'story-person-photo-mother');

    expect(find.text('You can save up to 12 people.'), findsOneWidget);
    expect(_editorName, findsNothing);
    expect(
      find.byKey(const ValueKey<String>('story-person-name-mother')),
      findsOneWidget,
    );
  });

  testWidgets('a photo added here is named in the consent before it is sent', (
    tester,
  ) async {
    _answerPhotoPicks(tester);
    await seedDevice(profiles: <ChildProfile>[child()]);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(appControllerProvider.future);
    var memory = StoryMemory.none;
    CloudConsent? given;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                final state = ref.watch(appControllerProvider).requireValue;
                return ListView(
                  children: <Widget>[
                    StoryPeopleChoices(
                      companions: peopleWhoCanJoinStory(
                        childId: 'miko',
                        members: state.familyMembers,
                        profiles: state.profiles,
                      ),
                      onEditPerson: storyPersonEditor(context, ref, 'miko'),
                      onChanged: (people) => memory = memory.withPeople(people),
                    ),
                    TextButton(
                      onPressed: () async => given = await CloudConsent.ask(
                        context,
                        ref,
                        'miko',
                        'Miko',
                        people: photoPeopleOf(state, 'miko', memory),
                      ),
                      child: const Text('ask'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'story-person-grandmother');
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-person-name-grandmother')),
      'Nana',
    );

    // Words only: there is no photo to ask about yet.
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await _tap(tester, 'story-person-photo-grandmother');
    await _pickPhoto(tester);
    await _tap(tester, 'family-member-save');
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();

    final id = container
        .read(appControllerProvider)
        .requireValue
        .familyMembers
        .single
        .id;
    expect(
      find.descendant(
        of: find.byKey(ValueKey<String>('consent-person-$id')),
        matching: find.text('Nana'),
      ),
      findsOneWidget,
    );
    expect(given, isNull, reason: 'nothing is allowed before the answer');
    await tester.tap(find.text('Allow for this book'));
    await tester.pumpAndSettle();
    expect(given!.photoPeople, <String>{id});
  });

  testWidgets('the editor opens over the story on an Arabic phone, text x2', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seedDevice(
      profiles: <ChildProfile>[child()],
      familyMembers: const <FamilyMember>[_omar],
      locale: const Locale('ar'),
    );
    await pumpApp(tester, route: '/create');
    // The wide test font overflows the first step's header; not this subject.
    tester.takeException();
    await _tap(tester, 'story-hero-miko');
    await _tap(tester, 'story-next-step');
    await _tap(tester, 'story-person-grandmother');
    await _tap(tester, 'story-person-photo-grandmother');
    // Saving without a name brings the parent to the empty field.
    await _tap(tester, 'family-member-save');

    expect(tester.takeException(), isNull);
    expect(tester.widget<TextField>(_editorName).focusNode!.hasFocus, isTrue);
  });
}

final Finder _editorName = find.byKey(
  const ValueKey<String>('family-member-name'),
);

AppState _state(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(Scaffold).first),
).read(appControllerProvider).requireValue;

/// Opens the story form on the step that asks who comes along.
Future<void> _openPeople(
  WidgetTester tester, {
  List<Override> overrides = const <Override>[],
}) async {
  await pumpApp(tester, route: '/create', overrides: overrides);
  await _tap(tester, 'story-hero-miko');
  await _tap(tester, 'story-next-step');
}

/// Whether the saved person's tile says they are chosen.
bool _isChosen(WidgetTester tester, String id) =>
    tester
        .widget<Semantics>(
          find
              .descendant(
                of: find.byKey(ValueKey<String>('story-person-saved-$id')),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .properties
        .selected ==
    true;

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Makes the device's gallery answer every pick with a one-pixel photo.
void _answerPhotoPicks(WidgetTester tester) {
  final folder = Directory.systemTemp.createTempSync('miko-photo');
  final photo = File('${folder.path}/photo.png')
    ..writeAsBytesSync(base64Decode(transparentPixelPhoto));
  const channel = MethodChannel('plugins.flutter.io/image_picker');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async => photo.path);
  addTearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    folder.deleteSync(recursive: true);
  });
}

/// Taps Choose photo and lets the real file read finish.
Future<void> _pickPhoto(WidgetTester tester) async {
  await _tap(tester, 'family-member-photo-pick');
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
  }
  expect(
    find.byKey(const ValueKey<String>('family-member-photo-remove')),
    findsOneWidget,
  );
}

/// Stands in for Argon2id, whose real derivation has its own test.
Future<Uint8List> _fakeDeriver(ParentPinDerivation derivation) async {
  final pin = utf8.encode(derivation.pin);
  return Uint8List.fromList(
    List<int>.generate(
      parentSecurityHashLength,
      (i) =>
          (pin[i % pin.length] + derivation.salt[i % derivation.salt.length]) &
          0xFF,
    ),
  );
}
