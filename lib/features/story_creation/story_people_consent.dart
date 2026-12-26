import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';

/// The people a story would send photos of, for the consent dialog.
///
/// A person is listed only when they stand for a saved person (or a sibling's
/// profile) on this device that really has a photo. People described in words,
/// and ids that find nobody, send nothing and are not listed. This is the one
/// list both the dialog and the generator's consent are made from.
List<ConsentPerson> photoPeopleOf(
  AppState state,
  String childId,
  StoryMemory memory,
) {
  if (memory.people.isEmpty) return const <ConsentPerson>[];
  final companions = <String, StoryCompanion>{
    for (final companion in peopleWhoCanJoinStory(
      childId: childId,
      members: state.familyMembers,
      profiles: state.profiles,
    ))
      companion.id: companion,
  };
  final seen = <String>{};
  return <ConsentPerson>[
    for (final person in memory.people)
      if (person.memberId case final id? when seen.add(id))
        if (companions[id] case final companion?
            when companion.photoBase64 != null)
          ConsentPerson(
            id: id,
            name: person.name.isNotEmpty ? person.name : companion.name,
          ),
  ];
}
