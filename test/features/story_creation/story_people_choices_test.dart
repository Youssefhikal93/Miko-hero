import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/features/story_creation/story_memory_section.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/l10n/somali_platform_localizations.dart';

import '../../support/seeded_device.dart';

const _nana = StoryCompanion(
  id: 'person-nana',
  name: 'Nana',
  role: FamilyMemberRole.grandmother,
  isChildProfile: false,
  photoBase64: transparentPixelPhoto,
);
const _sam = StoryCompanion(
  id: 'sam',
  name: 'Sam',
  role: FamilyMemberRole.brother,
  isChildProfile: true,
  photoBase64: transparentPixelPhoto,
);
const _kit = StoryCompanion(
  id: 'person-kit',
  name: 'Kit',
  role: null,
  isChildProfile: true,
);

Future<List<List<StoryPerson>>> _pump(
  WidgetTester tester, {
  List<StoryCompanion> companions = const [_nana, _sam, _kit],
  List<StoryPerson> initial = const [],
  EditStoryPerson? onEditPerson,
  Locale? locale,
  Key? key,
}) async {
  final seen = <List<StoryPerson>>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        SomaliMaterialLocalizationsDelegate(),
        SomaliCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: StoryPeopleChoices(
            key: key,
            companions: companions,
            initial: initial,
            onEditPerson: onEditPerson,
            onChanged: seen.add,
          ),
        ),
      ),
    ),
  );
  return seen;
}

Finder _saved(String id) =>
    find.byKey(ValueKey<String>('story-person-saved-$id'));
Finder _chip(String role) => find.byKey(ValueKey<String>('story-person-$role'));

void main() {
  testWidgets('saved people come first, nobody is chosen, a tap chooses', (
    tester,
  ) async {
    final seen = await _pump(tester);
    expect(find.text('Nana'), findsOneWidget);
    expect(find.text('Sam'), findsOneWidget);
    expect(seen, isEmpty);
    // The plain role chips stay for anybody not saved.
    expect(_chip('mother'), findsOneWidget);

    await tester.tap(_saved('person-nana'));
    await tester.pump();
    expect(seen.last.single.memberId, 'person-nana');
    expect(seen.last.single.name, 'Nana');
    expect(seen.last.single.role, StoryPersonRole.grandmother);
    // A sibling's role comes from their gender; unknown is "somebody else".
    await tester.tap(_saved('sam'));
    await tester.tap(_saved('person-kit'));
    await tester.pump();
    expect(seen.last.map((p) => p.role), [
      StoryPersonRole.grandmother,
      StoryPersonRole.brother,
      StoryPersonRole.other,
    ]);
    await tester.tap(_saved('person-nana'));
    await tester.pump();
    expect(seen.last.map((p) => p.name), ['Sam', 'Kit']);
  });

  testWidgets('two sisters can come along, each with a name', (tester) async {
    final seen = await _pump(tester);
    await tester.tap(_chip('sister'));
    await tester.pump();
    await tester.tap(_chip('sister'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-person-name-sister')),
      'Lina',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-person-name-sister-2')),
      'Maya',
    );
    expect(seen.last.map((p) => p.name), ['Lina', 'Maya']);
    expect(seen.last.every((p) => p.role == StoryPersonRole.sister), isTrue);
    expect(seen.last.every((p) => p.memberId == null), isTrue);
    await tester.tap(
      find.byKey(const ValueKey<String>('story-person-remove-sister')),
    );
    await tester.pump();
    expect(seen.last.map((p) => p.name), ['Maya']);
  });

  testWidgets('up to four people, then nothing more is accepted', (
    tester,
  ) async {
    final seen = await _pump(tester);
    await tester.tap(_saved('person-nana'));
    await tester.tap(_chip('friend'));
    await tester.tap(_chip('friend'));
    await tester.tap(_chip('mother'));
    await tester.pump();
    expect(seen.last, hasLength(StoryMemory.maximumPeople));
    await tester.tap(_chip('father'));
    await tester.tap(_saved('sam'));
    await tester.pump();
    expect(seen.last, hasLength(4));
    // A chosen person can still be unchosen when full.
    await tester.tap(_saved('person-nana'));
    await tester.pump();
    expect(seen.last, hasLength(3));
  });

  testWidgets('a saved person who is gone comes back as words only', (
    tester,
  ) async {
    await _pump(
      tester,
      initial: const [
        StoryPerson(
          role: StoryPersonRole.grandfather,
          name: 'Baba',
          memberId: 'person-gone',
        ),
      ],
    );
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey<String>('story-person-name-grandfather')),
    );
    expect(field.controller!.text, 'Baba');
  });

  testWidgets('choosing another child starts with nobody', (tester) async {
    await _pump(
      tester,
      key: const ValueKey<String>('story-people-miko'),
      initial: const [
        StoryPerson(
          role: StoryPersonRole.grandmother,
          name: 'Nana',
          memberId: 'person-nana',
        ),
      ],
    );
    expect(
      tester
          .widget<Semantics>(
            find
                .descendant(
                  of: _saved('person-nana'),
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .properties
          .selected,
      isTrue,
    );
    await _pump(tester, key: const ValueKey<String>('story-people-abbas'));
    expect(
      tester
          .widget<Semantics>(
            find
                .descendant(
                  of: _saved('person-nana'),
                  matching: find.byType(Semantics),
                )
                .first,
          )
          .properties
          .selected,
      isFalse,
    );
  });

  testWidgets('a quiet link adds a person, who then comes along', (
    tester,
  ) async {
    final asked = <(String?, StoryPersonRole?, String)>[];
    final seen = await _pump(
      tester,
      companions: const [_sam],
      onEditPerson: ({memberId, role, name = ''}) async {
        asked.add((memberId, role, name));
        return _nana;
      },
    );
    await tester.tap(find.byKey(const ValueKey<String>('story-person-add')));
    await tester.pump();
    expect(asked, [(null, null, '')]);
    expect(seen.last.single.memberId, 'person-nana');

    await _pump(tester);
    expect(
      find.byKey(const ValueKey<String>('story-person-add')),
      findsNothing,
    );
  });

  testWidgets('a role-told person keeps their place when saved with a photo', (
    tester,
  ) async {
    final asked = <(String?, StoryPersonRole?, String)>[];
    StoryCompanion? answer;
    final seen = await _pump(
      tester,
      onEditPerson: ({memberId, role, name = ''}) async {
        asked.add((memberId, role, name));
        return answer;
      },
    );
    await tester.tap(_chip('grandmother'));
    await tester.tap(_chip('friend'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('story-person-name-grandmother')),
      'Nan',
    );
    final addPhoto = find.byKey(
      const ValueKey<String>('story-person-photo-grandmother'),
    );
    // Closing the editor without saving changes nothing.
    await tester.tap(addPhoto);
    await tester.pump();
    expect(asked, [(null, StoryPersonRole.grandmother, 'Nan')]);
    expect(seen.last.map((p) => (p.name, p.memberId)), [
      ('Nan', null),
      ('', null),
    ]);

    answer = _nana;
    await tester.tap(addPhoto);
    await tester.pump();
    expect(seen.last.map((p) => (p.name, p.memberId)), [
      ('Nana', 'person-nana'),
      ('', null),
    ]);
    expect(addPhoto, findsNothing);
  });

  testWidgets('only a saved person without a photo invites one', (
    tester,
  ) async {
    const omar = StoryCompanion(
      id: 'person-omar',
      name: 'Omar',
      role: FamilyMemberRole.friend,
      isChildProfile: false,
    );
    final asked = <String?>[];
    final seen = await _pump(
      tester,
      companions: const [_nana, omar, _sam, _kit],
      onEditPerson: ({memberId, role, name = ''}) async {
        asked.add(memberId);
        return const StoryCompanion(
          id: 'person-omar',
          name: 'Uncle Omar',
          role: FamilyMemberRole.other,
          isChildProfile: false,
          photoBase64: transparentPixelPhoto,
        );
      },
    );
    Finder photo(String id) =>
        find.byKey(ValueKey<String>('story-person-photo-$id'));
    expect(photo('person-nana'), findsNothing);
    // Brothers and sisters have their photo on their own profile.
    expect(photo('sam'), findsNothing);
    expect(photo('person-kit'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('story-person-edit-sam')),
      findsNothing,
    );
    final size = tester.getSize(photo('person-omar'));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(find.bySemanticsLabel('Add photo of Omar'), findsOneWidget);

    // Choosing is a separate target and never opens the editor.
    await tester.tap(_saved('person-omar'));
    await tester.pump();
    expect(asked, isEmpty);
    expect(seen.last.single.name, 'Omar');

    // Already chosen: the new name and role are used, and nobody is doubled.
    await tester.tap(photo('person-omar'));
    await tester.pump();
    expect(asked, ['person-omar']);
    expect(seen.last, [
      const StoryPerson(
        role: StoryPersonRole.other,
        name: 'Uncle Omar',
        memberId: 'person-omar',
      ),
    ]);

    // Somebody who has a photo can still be changed from here.
    await tester.tap(
      find.byKey(const ValueKey<String>('story-person-edit-person-nana')),
    );
    await tester.pump();
    expect(asked.last, 'person-nana');
  });

  testWidgets(
    'a person saved when four are chosen waits, and a message says so',
    (tester) async {
      final seen = await _pump(
        tester,
        onEditPerson: ({memberId, role, name = ''}) async => _nana,
      );
      for (final role in ['friend', 'mother', 'father', 'sister']) {
        await tester.tap(_chip(role));
      }
      await tester.pump();
      final add = find.byKey(const ValueKey<String>('story-person-add'));
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pump();
      expect(seen.last, hasLength(StoryMemory.maximumPeople));
      expect(seen.last.any((p) => p.memberId != null), isFalse);
      expect(
        find.text('4 people can come along. Nana is saved for another story.'),
        findsOneWidget,
      );
    },
  );

  for (final code in ['en', 'ar', 'sv', 'so']) {
    testWidgets('fits a phone at double text size with a full table ($code)', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(375, 812)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        locale: Locale(code),
        companions: const [
          _nana,
          _sam,
          StoryCompanion(
            id: 'person-omar',
            name: 'Omar',
            role: FamilyMemberRole.friend,
            isChildProfile: false,
          ),
        ],
        onEditPerson: ({memberId, role, name = ''}) async => null,
      );
      await tester.tap(_saved('person-nana'));
      for (final role in ['sister', 'grandmother', 'grandfather']) {
        await tester.ensureVisible(_chip(role));
        await tester.tap(_chip(role));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      final button = tester.getRect(
        find.byKey(const ValueKey<String>('story-person-photo-grandmother')),
      );
      expect(button.left, greaterThanOrEqualTo(0));
      expect(button.right, lessThanOrEqualTo(375));
      expect(button.height, greaterThanOrEqualTo(48));
    });
  }
}
