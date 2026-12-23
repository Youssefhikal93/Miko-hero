import 'package:miko_hero/core/illustrations/picture_slot.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Reports an imported story whose identity already exists on this device.
///
/// Recoverable: the parent picked a file the family already has, so the import
/// screen explains it instead of creating a second copy.
class DuplicateStoryException implements Exception {
  /// Creates the stable duplicate-story error.
  const DuplicateStoryException();
}

/// [story] (a book's JSON) with the local id of every saved person removed.
///
/// The id names somebody on this device only. A story file must neither carry
/// it out nor trust one that comes in, so both directions pass through here.
/// Anything that does not look like a book with a memory is left as it is.
Map<String, Object?> withoutLocalPeopleIds(Map<String, Object?> story) {
  final content = story['content'];
  if (content is! Map<String, Object?>) return story;
  final request = content['request'];
  if (request is! Map<String, Object?>) return story;
  final prompt = request['prompt'];
  if (prompt is! Map<String, Object?>) return story;
  final memory = prompt['memory'];
  if (memory is! Map<String, Object?>) return story;
  final people = memory['people'];
  if (people is! List) return story;
  return <String, Object?>{
    ...story,
    'content': <String, Object?>{
      ...content,
      'request': <String, Object?>{
        ...request,
        'prompt': <String, Object?>{
          ...prompt,
          'memory': <String, Object?>{
            ...memory,
            'people': <Object?>[
              for (final person in people)
                if (person is Map<String, Object?>)
                  <String, Object?>{...person}..remove('memberId')
                else
                  person,
            ],
          },
        },
      },
    },
  };
}

/// One story prepared for, or read back from, an encrypted share file.
///
/// Deliberately narrow: the complete story plus the hero's display name, which
/// only exists so the receiving parent can recognize the file before importing.
/// It never carries the reference photo, the child's birth date, the parent PIN,
/// or any other profile field.
class SharedStory {
  /// Creates a share payload from one locally stored story.
  const SharedStory({
    required this.story,
    required this.heroName,
    this.pictures = const <PictureSlot>[],
  });

  /// The book's own page pictures, carried beside the text in the file.
  ///
  /// Never holds the child's photo or illustrated hero, and is not part of
  /// [toJson]: pictures travel as raw bytes in the file container.
  final List<PictureSlot> pictures;

  /// Complete story exactly as it is stored, including its review status.
  final StoryBook story;

  /// Hero display name shown in the import preview.
  final String heroName;

  /// Number of reader pages announced by the import preview.
  int get pageCount => story.content.pages.length;

  /// Converts the payload into the JSON written inside the encrypted file.
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'schemaVersion': appStateSchemaVersion,
      'heroName': heroName,
      'story': withoutLocalPeopleIds(story.toJson()),
    };
  }

  /// Validates one decrypted share payload before anything is imported.
  ///
  /// A payload from a newer application version is refused with
  /// [UnsupportedSchemaVersionException] instead of partially applied.
  factory SharedStory.fromJson(Map<String, Object?> json) {
    requireSupportedAppStateSchemaVersion(json['schemaVersion']);
    final heroName = json['heroName'];
    final story = json['story'];
    if (heroName is! String ||
        heroName.trim().isEmpty ||
        story is! Map<String, Object?>) {
      throw const FormatException('Malformed shared story.');
    }
    return SharedStory(
      // A file from another device names nobody on this one.
      story: StoryBook.fromJson(withoutLocalPeopleIds(story)),
      heroName: heroName.trim(),
    );
  }

  /// Returns the shared story attached to one existing local child profile.
  StoryBook storyForProfile(String profileId) {
    return story.withProfileId(profileId);
  }
}
