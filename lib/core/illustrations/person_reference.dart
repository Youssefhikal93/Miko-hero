import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';

/// Most reference pictures one drawing request can carry.
///
/// FLUX.2 klein on Workers AI accepts `input_image_0` to `input_image_3`.
const maximumReferenceImages = 4;

/// What one reference picture is for; the names are the Worker's own.
enum ReferenceRole {
  /// A real close-up of the face, cut from the photo. Decides the likeness.
  face,

  /// The drawn hero. Decides outfit, accessories and drawing proportions.
  drawn,

  /// The whole real photo. Used only when the drawn hero is made.
  photo,
}

/// One picture attached to a drawing request, with the job it does.
class ReferenceImage {
  /// Creates a reference from PNG [base64] and its [role].
  const ReferenceImage({required this.role, required this.base64, this.who});

  /// The job this picture does.
  final ReferenceRole role;

  /// PNG bytes, base64, no larger than the model's 512 by 512 input.
  final String base64;

  /// A relationship word such as "the grandmother" when several people share
  /// one picture; absent for the child the book is about.
  final String? who;

  /// The request body entry the Worker reads.
  Map<String, Object> toJson() => <String, Object>{
    'role': role.name,
    'image': base64,
    'who': ?who,
  };
}

/// Fills the model's reference slots for one picture, person by person.
///
/// [ranked] holds one list per person, best reference first. Every person gets
/// their first reference before anyone gets a second, so a crowd is never
/// drawn with a famous face and a stranger. Stops at [slots] pictures.
List<ReferenceImage> allocateReferences(
  List<List<ReferenceImage>> ranked, {
  int slots = maximumReferenceImages,
}) {
  final chosen = <ReferenceImage>[];
  for (var rank = 0; chosen.length < slots; rank++) {
    var any = false;
    for (final person in ranked) {
      if (rank >= person.length) continue;
      any = true;
      if (chosen.length < slots) chosen.add(person[rank]);
    }
    if (!any) break;
  }
  return chosen;
}

/// Everything needed to draw one person recognisably, independent of whether
/// that person is the child a book is about or a family member.
class PersonReference {
  /// Creates the look of one person.
  const PersonReference({
    required this.id,
    required this.photoBase64,
    required this.gender,
    this.faceFrame,
    this.appearance = '',
  });

  /// Stable local identity; the cache slot is derived from it.
  final String id;

  /// The stored photo.
  final String photoBase64;

  /// `girl` or `boy`, as the Worker expects it.
  final String gender;

  /// The square the parent framed around the face, if they did.
  final FaceFrame? faceFrame;

  /// The visible features in words, as the parent last confirmed them.
  final String appearance;

  /// Cache slot of this person's illustrated hero.
  ///
  /// Matches `heroIllustrationKey` of ticket 103, which moves this derivation
  /// into `lib/core/illustrations/hero_illustration_key.dart`; the body here
  /// becomes a call to it once that has merged.
  Future<String> heroKey() async {
    final hash = await Sha256().hash(utf8.encode(id));
    final hex = hash.bytes
        .take(24)
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'hero-$hex';
  }

  /// Tag a stored hero carries. A different photo, frame, gender or words
  /// give a different tag, which is what makes an older hero get replaced.
  Future<String> heroVersion() async {
    final hash = await Sha256().hash(<int>[
      ...base64Decode(photoBase64),
      0,
      ...utf8.encode(jsonEncode(faceFrame?.toJson())),
      0,
      ...utf8.encode(appearance.trim()),
    ]);
    return 'v2-$gender-${base64Url.encode(hash.bytes)}';
  }
}
