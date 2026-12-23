import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/backup/story_share_codec.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/shared_story.dart';
import 'package:miko_hero/core/models/story_models.dart';

import '../../support/seeded_device.dart';

/// The people a household saves: their bounds, their storage and their reach.
void main() {
  const grandma = FamilyMember(
    id: 'person-1',
    name: 'Nana',
    role: FamilyMemberRole.grandmother,
    photoBase64: transparentPixelPhoto,
    looks: 'grey hair, round glasses',
  );

  test('a person survives the JSON round trip, photo and looks included', () {
    final restored = FamilyMember.fromJson(grandma.toJson());

    expect(restored.toJson(), grandma.toJson());
    expect(restored.role, FamilyMemberRole.grandmother);
    expect(restored.hasPhoto, isTrue);
    expect(
      const FamilyMember(
        id: 'p',
        name: 'Sam',
        role: FamilyMemberRole.friend,
      ).toJson().keys,
      isNot(contains('photoBase64')),
      reason: 'a person without a photo stores none',
    );
  });

  test('a framed face is kept, and a new photo clears it', () {
    const frame = FaceFrame(x: 0.1, y: 0.2, size: 0.5);
    final framed = grandma.copyWith(faceFrame: frame);
    expect(FamilyMember.fromJson(framed.toJson()).faceFrame, frame);
    expect(grandma.toJson().keys, isNot(contains('faceFrame')));
    // Same photo keeps the frame; another photo starts again.
    expect(framed.copyWith(name: 'Nanna').faceFrame, frame);
    expect(framed.copyWith(photoBase64: 'AAAA').faceFrame, isNull);
    expect(framed.copyWith(removePhoto: true).faceFrame, isNull);
    // A frame that cannot be read leaves the photo with its automatic one.
    final broken = FamilyMember.fromJson(<String, Object?>{
      ...grandma.toJson(),
      'faceFrame': {'x': 9, 'y': 0, 'size': 1},
    });
    expect(broken.faceFrame, isNull);
  });

  test('fields outside their bounds are refused', () {
    expect(
      () => const FamilyMember(
        id: 'p',
        name: ' ',
        role: FamilyMemberRole.other,
      ).validate(),
      throwsFormatException,
    );
    expect(
      () => FamilyMember(
        id: 'p',
        name: 'x' * (maximumFamilyMemberNameLength + 1),
        role: FamilyMemberRole.other,
      ).validate(),
      throwsFormatException,
    );
    expect(
      () => FamilyMember(
        id: 'p',
        name: 'Sam',
        role: FamilyMemberRole.other,
        looks: 'x' * (maximumFamilyMemberLooksLength + 1),
      ).validate(),
      throwsFormatException,
    );
    expect(
      () => FamilyMember(
        id: 'p',
        name: 'Sam',
        role: FamilyMemberRole.other,
        photoBase64: base64Encode(
          List<int>.filled(maximumFamilyMemberPhotoBytes + 1, 1),
        ),
      ).validate(),
      throwsFormatException,
    );
    expect(
      () => FamilyMember.fromJson(<String, Object?>{
        ...grandma.toJson(),
        'role': 'cousin',
      }),
      throwsFormatException,
    );
  });

  test('a list is bounded and unique, and absence means nobody', () {
    expect(readFamilyMembers(null), isEmpty);
    expect(
      () => readFamilyMembers(<Object?>[
        for (var i = 0; i <= maximumFamilyMembers; i++)
          <String, Object?>{'id': 'p$i', 'name': 'Sam', 'role': 'friend'},
      ]),
      throwsFormatException,
    );
    expect(
      () => readFamilyMembers(<Object?>[grandma.toJson(), grandma.toJson()]),
      throwsFormatException,
    );
    expect(() => readFamilyMembers('nope'), throwsFormatException);
  });

  test('a snapshot from before family members still opens', () {
    final json = _state(<FamilyMember>[grandma]).toJson()
      ..remove('familyMembers')
      ..['schemaVersion'] = 5;

    expect(AppState.fromJson(json).familyMembers, isEmpty);
  });

  test('the family backup carries people and photos, encrypted', () async {
    final codec = EncryptedBackupCodec(deriver: _fastKey);
    final original = _state(<FamilyMember>[grandma]);

    final bytes = await codec.encode(original, 'family-safe-password');
    final restored = await codec.decode(bytes, 'family-safe-password');

    expect(restored.familyMembers.single.toJson(), grandma.toJson());
    expect(utf8.decode(bytes), isNot(contains(transparentPixelPhoto)));
    expect(utf8.decode(bytes), isNot(contains('Nana')));
  });

  test('a single story file never carries the people', () async {
    final codec = StoryShareCodec(deriver: _fastKey);
    final state = _state(<FamilyMember>[grandma]);
    final story = SharedStory(story: state.stories.single, heroName: 'Miko');

    final bytes = await codec.encode(story, 'family-safe-password');
    final decoded = await codec.decode(bytes, 'family-safe-password');

    expect(jsonEncode(decoded.toJson()), isNot(contains('Nana')));
    expect(
      jsonEncode(decoded.toJson()),
      isNot(contains(transparentPixelPhoto)),
    );
    expect(jsonEncode(decoded.toJson()), isNot(contains('familyMembers')));
  });

  test('erasing family data removes the people', () {
    expect(
      _state(<FamilyMember>[grandma]).withoutFamilyData().familyMembers,
      isEmpty,
    );
  });

  test(
    'companions are saved people plus the other children, never the hero',
    () {
      final companions = peopleWhoCanJoinStory(
        childId: 'miko',
        members: const <FamilyMember>[grandma],
        profiles: <ChildProfile>[
          child(),
          child(id: 'sam', name: 'Sam', gender: ChildGender.boy),
          child(id: 'lia', name: 'Lia', photoBase64: ''),
        ],
      );

      expect(companions.map((c) => c.name), <String>['Nana', 'Sam', 'Lia']);
      expect(companions[0].isChildProfile, isFalse);
      expect(companions[0].role, FamilyMemberRole.grandmother);
      expect(companions[1].isChildProfile, isTrue);
      expect(companions[1].role, FamilyMemberRole.brother);
      expect(companions[1].photoBase64, transparentPixelPhoto);
      expect(companions[2].role, FamilyMemberRole.sister);
      expect(companions[2].photoBase64, isNull, reason: 'no photo, words only');
    },
  );
}

AppState _state(List<FamilyMember> members) {
  return AppState.validated(
    locale: const Locale('en'),
    profiles: <ChildProfile>[child()],
    stories: <StoryBook>[book(profileId: 'miko')],
    activeProfileId: 'miko',
    familyMembers: members,
  );
}

Future<Uint8List> _fastKey(BackupKeyDerivation derivation) async {
  return Uint8List.fromList(
    List<int>.generate(32, (i) => (derivation.salt[i % 16] + i) & 0xff),
  );
}
