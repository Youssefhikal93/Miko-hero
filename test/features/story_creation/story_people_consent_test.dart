import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/story_people_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/seeded_device.dart';

const _nana = FamilyMember(
  id: 'person-nana',
  name: 'Nana',
  role: FamilyMemberRole.grandmother,
  photoBase64: transparentPixelPhoto,
);
const _sam = FamilyMember(
  id: 'person-sam',
  name: 'Sam',
  role: FamilyMemberRole.friend,
);

AppState _state() => AppState.validated(
  locale: const Locale('en'),
  profiles: <ChildProfile>[
    child(),
    child(id: 'abbas', name: 'Abbas', gender: ChildGender.boy),
  ],
  stories: const [],
  activeProfileId: 'miko',
  familyMembers: const <FamilyMember>[_nana, _sam],
);

/// Lets the parent check (real storage reads) finish before the dialog opens.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  const memory = StoryMemory(
    people: [
      StoryPerson(
        role: StoryPersonRole.grandmother,
        name: 'Nana',
        memberId: 'person-nana',
      ),
      StoryPerson(
        role: StoryPersonRole.friend,
        name: 'Sam',
        memberId: 'person-sam',
      ),
      StoryPerson(
        role: StoryPersonRole.brother,
        name: 'Abbas',
        memberId: 'abbas',
      ),
      StoryPerson(role: StoryPersonRole.sister, name: 'Lina'),
      StoryPerson(
        role: StoryPersonRole.mother,
        name: 'Gone',
        memberId: 'person-gone',
      ),
    ],
  );

  test('only people whose photos would go are named', () {
    final named = photoPeopleOf(_state(), 'miko', memory);
    // Sam has no photo, Lina is words, Gone is not on this device.
    expect(named.map((p) => p.name), ['Nana', 'Abbas']);
    expect(photoPeopleOf(_state(), 'miko', StoryMemory.none), isEmpty);
  });

  testWidgets('the dialog names every person and returns who was allowed', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CloudConsent? given;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () async => given = await CloudConsent.ask(
                context,
                ref,
                'miko',
                'Miko',
                people: photoPeopleOf(_state(), 'miko', memory),
              ),
              child: const Text('ask'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ask'));
    await _settle(tester);
    expect(find.text('Nana'), findsOneWidget);
    expect(find.text('Abbas'), findsOneWidget);
    expect(find.text('Sam'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('consent-person-abbas')),
    );
    await tester.pump();
    await tester.tap(find.text('Allow for this book'));
    await _settle(tester);
    expect(given!.photoPeople, {'person-nana'});
  });

  testWidgets('a request with nobody saved shows no extra question', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => CloudConsent.ask(context, ref, 'miko', 'Miko'),
              child: const Text('ask'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ask'));
    await _settle(tester);
    expect(find.text('Allow for this book'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
  });
}
