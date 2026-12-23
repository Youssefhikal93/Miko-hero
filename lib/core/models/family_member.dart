import 'dart:convert';

import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_memory.dart';

/// Most family members one household may save.
const maximumFamilyMembers = 12;

/// Longest accepted family member name, in characters.
const maximumFamilyMemberNameLength = 40;

/// Longest accepted description of what a family member looks like.
const maximumFamilyMemberLooksLength = 120;

/// Largest accepted family member photo, after the picker has shrunk it.
///
/// Small on purpose: twelve people share one browser's few megabytes of storage
/// with the children's photos and books, and a face needs few pixels.
const maximumFamilyMemberPhotoBytes = 256 * 1024;

/// Longest side, in pixels, a picked family member photo is shrunk to.
const familyMemberPhotoMaxSide = 640.0;

/// Who a saved person is to the child, in the words a parent would pick.
enum FamilyMemberRole {
  /// The child's mother.
  mother,

  /// The child's father.
  father,

  /// The child's sister.
  sister,

  /// The child's brother.
  brother,

  /// The child's grandmother.
  grandmother,

  /// The child's grandfather.
  grandfather,

  /// A friend of the family.
  friend,

  /// Anybody else.
  other;

  /// Reads a stored role name, or null for anything unknown.
  static FamilyMemberRole? fromName(Object? name) {
    for (final role in values) {
      if (role.name == name) return role;
    }
    return null;
  }
}

/// One person who can appear in a story: a name, a role and maybe a photo.
///
/// Belongs to the household, not to one child, so a grandmother is saved once
/// and can join any child's story. The photo never leaves this device in this
/// model; it is stored the same way a child's reference photo is.
class FamilyMember {
  /// Creates one person after the caller has validated the fields.
  const FamilyMember({
    required this.id,
    required this.name,
    required this.role,
    this.photoBase64,
    this.looks = '',
    this.faceFrame,
  });

  /// Restores one person, refusing anything that is not a valid member.
  factory FamilyMember.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    final role = FamilyMemberRole.fromName(json['role']);
    final photo = json['photoBase64'];
    final looks = json['looks'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        role == null ||
        (photo != null && photo is! String) ||
        (looks != null && looks is! String)) {
      throw const FormatException('Malformed family member.');
    }
    final member = FamilyMember(
      id: id,
      name: name.trim(),
      role: role,
      photoBase64: photo as String?,
      looks: (looks as String?)?.trim() ?? '',
      // A frame that cannot be read is dropped; the photo keeps its automatic one.
      faceFrame: photo == null ? null : FaceFrame.tryParse(json['faceFrame']),
    );
    member.validate();
    return member;
  }

  /// Stable device-local identity.
  final String id;

  /// What the child calls this person, such as "Nana".
  final String name;

  /// Who this person is to the child.
  final FamilyMemberRole role;

  /// Optional photo, base64 encoded like a child's reference photo.
  final String? photoBase64;

  /// Optional short words about what can be seen: hair, glasses, a scarf.
  final String looks;

  /// The square the parent framed around the face, if they did.
  ///
  /// Only meaningful with a photo; a new photo clears it.
  final FaceFrame? faceFrame;

  /// Whether this person has a photo to look like.
  bool get hasPhoto => photoBase64 != null;

  /// Converts the person into a portable JSON object.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'role': role.name,
      if (photoBase64 != null) 'photoBase64': photoBase64,
      if (looks.isNotEmpty) 'looks': looks,
      if (photoBase64 != null && faceFrame != null)
        'faceFrame': faceFrame!.toJson(),
    };
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// [removePhoto] clears the photo; it wins over [photoBase64]. A different
  /// photo clears the frame unless a new [faceFrame] comes with it.
  FamilyMember copyWith({
    String? name,
    FamilyMemberRole? role,
    String? photoBase64,
    bool removePhoto = false,
    String? looks,
    FaceFrame? faceFrame,
  }) {
    final newPhoto = removePhoto ? null : photoBase64 ?? this.photoBase64;
    return FamilyMember(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      photoBase64: newPhoto,
      looks: looks ?? this.looks,
      faceFrame: newPhoto == null
          ? null
          : faceFrame ?? (newPhoto == this.photoBase64 ? this.faceFrame : null),
    );
  }

  /// Throws a [FormatException] when a field is outside its bounds.
  void validate() {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > maximumFamilyMemberNameLength) {
      throw const FormatException('Malformed family member name.');
    }
    if (looks.length > maximumFamilyMemberLooksLength) {
      throw const FormatException('Malformed family member looks.');
    }
    final photo = photoBase64;
    if (photo != null) {
      final bytes = base64Decode(photo);
      if (bytes.isEmpty || bytes.length > maximumFamilyMemberPhotoBytes) {
        throw const FormatException('Malformed family member photo.');
      }
    }
  }
}

/// Reads a stored list of family members, treating absence as nobody.
///
/// Older saves have no such field. A present but malformed list is an error,
/// never silently emptied, so a bad file cannot erase the people.
List<FamilyMember> readFamilyMembers(Object? stored) {
  if (stored == null) return const <FamilyMember>[];
  if (stored is! List || stored.length > maximumFamilyMembers) {
    throw const FormatException('Malformed family member list.');
  }
  final members = stored.map((entry) {
    if (entry is! Map<String, Object?>) {
      throw const FormatException('Malformed family member entry.');
    }
    return FamilyMember.fromJson(entry);
  }).toList();
  if (members.map((member) => member.id).toSet().length != members.length) {
    throw const FormatException('Family member identities must be unique.');
  }
  return List<FamilyMember>.unmodifiable(members);
}

/// One person who can join a story, whether saved as a family member or
/// already a child with a profile in the app.
class StoryCompanion {
  /// Creates a companion entry.
  const StoryCompanion({
    required this.id,
    required this.name,
    required this.role,
    required this.isChildProfile,
    this.photoBase64,
    this.looks = '',
    this.faceFrame,
  });

  /// The id of the saved member or of the child profile.
  final String id;

  /// Display name.
  final String name;

  /// Role, or null for another child, whose sibling role depends on gender.
  final FamilyMemberRole? role;

  /// True when this is another child's profile rather than a saved member.
  final bool isChildProfile;

  /// Photo to look like, when there is one.
  final String? photoBase64;

  /// Words about what can be seen: a saved person's, or a child's confirmed look.
  final String looks;

  /// The framed face of [photoBase64], if a parent framed it.
  final FaceFrame? faceFrame;

  /// The role a story gives this person.
  StoryPersonRole get storyRole => switch (role) {
    FamilyMemberRole.mother => StoryPersonRole.mother,
    FamilyMemberRole.father => StoryPersonRole.father,
    FamilyMemberRole.sister => StoryPersonRole.sister,
    FamilyMemberRole.brother => StoryPersonRole.brother,
    FamilyMemberRole.grandmother => StoryPersonRole.grandmother,
    FamilyMemberRole.grandfather => StoryPersonRole.grandfather,
    FamilyMemberRole.friend => StoryPersonRole.friend,
    FamilyMemberRole.other || null => StoryPersonRole.other,
  };
}

/// Lists the people who can join a story of [childId].
///
/// Saved family members come first, then every other child's profile with its
/// photo, so a sibling who already has a profile is never entered twice. The
/// child the story is about is never in the list: they are the hero.
List<StoryCompanion> peopleWhoCanJoinStory({
  required String childId,
  required List<FamilyMember> members,
  required List<ChildProfile> profiles,
}) {
  return <StoryCompanion>[
    for (final member in members)
      StoryCompanion(
        id: member.id,
        name: member.name,
        role: member.role,
        isChildProfile: false,
        photoBase64: member.photoBase64,
        looks: member.looks,
        faceFrame: member.faceFrame,
      ),
    for (final profile in profiles)
      if (profile.id != childId)
        StoryCompanion(
          id: profile.id,
          name: profile.name,
          role: switch (profile.gender) {
            ChildGender.girl => FamilyMemberRole.sister,
            ChildGender.boy => FamilyMemberRole.brother,
            _ => null,
          },
          isChildProfile: true,
          photoBase64: profile.photoBase64.isEmpty ? null : profile.photoBase64,
          looks: profile.appearance,
          faceFrame: profile.faceFrame,
        ),
  ];
}

/// Finds one person who can join [childId]'s stories by [companionId], or null
/// when this device has nobody with that id (deleted, or from another device).
StoryCompanion? findStoryCompanion({
  required String childId,
  required String companionId,
  required List<FamilyMember> members,
  required List<ChildProfile> profiles,
}) {
  for (final companion in peopleWhoCanJoinStory(
    childId: childId,
    members: members,
    profiles: profiles,
  )) {
    if (companion.id == companionId) return companion;
  }
  return null;
}
