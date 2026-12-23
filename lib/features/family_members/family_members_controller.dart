import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/local_identity.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';

/// Supplies family member commands without exposing persistence to widgets.
final familyMembersControllerProvider = Provider<FamilyMembersController>(
  FamilyMembersController.new,
);

/// Reports that the household already saved as many people as it may.
class FamilyMemberLimitException implements Exception {
  /// Creates the stable limit error.
  const FamilyMemberLimitException();
}

/// Adds, edits and removes the household's saved people.
class FamilyMembersController {
  /// Retains the provider scope used to reach state and storage.
  FamilyMembersController(this._ref);

  final Ref _ref;

  /// Adds a person, or updates the one named by [memberId].
  ///
  /// Passing a null [photoBase64] removes the photo. [faceFrame] is the
  /// square the parent framed around the face; it is kept only with a photo.
  /// Throws a
  /// [FamilyMemberLimitException] past [maximumFamilyMembers], a
  /// [FormatException] for an empty or over-long field, and an
  /// [UnknownEntityException] when the person was deleted meanwhile.
  Future<FamilyMember> save({
    String? memberId,
    required String name,
    required FamilyMemberRole role,
    String? photoBase64,
    String looks = '',
    FaceFrame? faceFrame,
  }) async {
    final current = _ref.read(appControllerProvider).requireValue;
    if (memberId == null &&
        current.familyMembers.length >= maximumFamilyMembers) {
      throw const FamilyMemberLimitException();
    }
    final member = FamilyMember(
      id:
          memberId ??
          newLocalId(
            prefix: 'person',
            createdAt: DateTime.now(),
            takenIds: current.familyMembers.map((member) => member.id),
          ),
      name: name.trim(),
      role: role,
      photoBase64: photoBase64,
      looks: looks.trim(),
      faceFrame: photoBase64 == null ? null : faceFrame,
    )..validate();
    await _ref.read(libraryTransactionProvider).mutateFamilyMembers((members) {
      if (memberId == null) return <FamilyMember>[...members, member];
      if (!members.any((existing) => existing.id == memberId)) {
        throw const UnknownEntityException('family member');
      }
      return <FamilyMember>[
        for (final existing in members)
          if (existing.id == memberId) member else existing,
      ];
    });
    return member;
  }

  /// Deletes one person and their photo from this device.
  Future<void> delete(String memberId) async {
    await _ref
        .read(libraryTransactionProvider)
        .mutateFamilyMembers(
          (members) => <FamilyMember>[
            for (final member in members)
              if (member.id != memberId) member,
          ],
        );
  }
}
