import 'package:miko_hero/core/generation/story_cast.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/illustrations/person_reference.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';

/// Longest words about one person that go with a picture request.
const maximumCastLooksLength = 240;

/// Most characters of face crops one picture request may carry.
///
/// The Worker refuses a request body over 3.3 million bytes; the hero's own
/// pictures and the text take the rest.
const maximumPeopleReferenceChars = 1500000;

/// Finds the saved person behind a story person, or null when there is none
/// on this device (deleted, or the book came from another device).
typedef CompanionLookup =
    StoryCompanion? Function(String childId, String companionId);

/// What one picture request says about the people on its page.
class PageCastPlan {
  /// Creates a plan; use [planPageCast].
  const PageCastPlan({
    required this.cast,
    required this.references,
    required this.look,
  });

  /// A plan for a page that shows nobody from the memory.
  static const PageCastPlan none = PageCastPlan(
    cast: <Map<String, Object>>[],
    references: <ReferenceImage>[],
    look: null,
  );

  /// The `cast` the Worker reads: one entry per person on the page.
  final List<Map<String, Object>> cast;

  /// Face close-ups, each tied to its person's position in [cast].
  final List<ReferenceImage> references;

  /// The look book to send, without the people [cast] already describes.
  final StoryLookBook? look;
}

/// Decides which saved people appear on one page and what is sent about them.
///
/// Only people the page's [scene] names are included, which is what keeps a
/// photo from leaving the device for a page that does not show its owner.
/// A person gets a face close-up only when they are a saved person with a
/// photo, [photoConsent] names them, and a slot is left: the first
/// [slots] such people in the order the parent chose them. Everybody else on
/// the page is drawn from words: what the parent wrote about them and what the
/// story's look book says.
Future<PageCastPlan> planPageCast({
  required String childId,
  required String scene,
  required List<StoryPerson> chosen,
  required StoryLookBook? lookBook,
  required CompanionLookup companionOf,
  required Set<String> photoConsent,
  required int slots,
  required Future<String> Function(String photoBase64, FaceFrame? frame)
  cropFace,
}) async {
  if (chosen.isEmpty) {
    return PageCastPlan(
      cast: const <Map<String, Object>>[],
      references: const <ReferenceImage>[],
      look: lookBook,
    );
  }
  final page = castForPage(scene: scene, chosen: chosen, lookBook: lookBook);
  if (page.present.isEmpty) {
    return PageCastPlan(
      cast: const <Map<String, Object>>[],
      references: const <ReferenceImage>[],
      look: page.look,
    );
  }
  final cast = <Map<String, Object>>[];
  final ranked = <List<ReferenceImage>>[];
  for (final index in page.present) {
    final person = chosen[index];
    final companion = person.memberId == null
        ? null
        : companionOf(childId, person.memberId!);
    final position = cast.length;
    final looks = _cut(
      <String>[
        companion?.looks ?? '',
        page.lookBookLooks[index] ?? '',
      ].where((words) => words.trim().isNotEmpty).join('. '),
      maximumCastLooksLength,
    );
    cast.add(<String, Object>{
      'role': person.role.name,
      if (person.name.isNotEmpty) 'name': person.name,
      if (looks.isNotEmpty) 'appearance': looks,
    });
    final photo = companion?.photoBase64;
    if (photo == null || !photoConsent.contains(person.memberId)) {
      ranked.add(const <ReferenceImage>[]);
      continue;
    }
    try {
      final face = await cropFace(photo, companion!.faceFrame);
      ranked.add(<ReferenceImage>[
        ReferenceImage(
          role: ReferenceRole.face,
          base64: face,
          person: position,
        ),
      ]);
    } on Object {
      // A photo that cannot be read leaves the person drawn from words.
      ranked.add(const <ReferenceImage>[]);
    }
  }
  var references = allocateReferences(ranked, slots: slots);
  // Never let the faces make the request too large: the last chosen go first.
  while (references.length > 1 &&
      references.fold<int>(0, (sum, r) => sum + r.base64.length) >
          maximumPeopleReferenceChars) {
    references = references.sublist(0, references.length - 1);
  }
  return PageCastPlan(cast: cast, references: references, look: page.look);
}

String _cut(String value, int most) {
  final one = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  return one.length <= most
      ? one
      : String.fromCharCodes(one.runes.take(most)).trimRight();
}
