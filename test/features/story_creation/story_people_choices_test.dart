import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/features/story_creation/story_memory_section.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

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
  VoidCallback? onAddPerson,
  Key? key,
}) async {
  final seen = <List<StoryPerson>>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: StoryPeopleChoices(
            key: key,
            companions: companions,
            initial: initial,
            onAddPerson: onAddPerson,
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

  testWidgets('a quiet link adds a person', (tester) async {
    var opened = 0;
    await _pump(tester, onAddPerson: () => opened++);
    await tester.tap(find.byKey(const ValueKey<String>('story-person-add')));
    expect(opened, 1);
    await _pump(tester);
    expect(
      find.byKey(const ValueKey<String>('story-person-add')),
      findsNothing,
    );
  });

  testWidgets('fits a phone at double text size with a full table', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, onAddPerson: () {});
    for (final id in ['person-nana', 'sam', 'person-kit']) {
      await tester.tap(_saved(id));
    }
    await tester.tap(_chip('sister'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
