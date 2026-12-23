import 'dart:math';

import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/illustrations/hero_illustration_key.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Page-picture identities of [story], without any illustrated-hero slot.
///
/// A story file must never carry the child's portrait, so a page that somehow
/// names a hero slot is treated as having no picture of its own.
List<String> storyPictureIds(StoryBook story) {
  return BridgeStoryProvenance.illustrationIdsOf(
    story,
  ).where((id) => !isHeroIllustrationKey(id)).toList(growable: false);
}

/// An imported story whose page pictures were given identities of its own.
class RemappedStory {
  /// Creates the result of [remapStoryPictures].
  const RemappedStory({required this.story, required this.renamed});

  /// The story with every page pointing at a fresh picture identity.
  final StoryBook story;

  /// Identity the file used, mapped to the one this device stores it under.
  final Map<String, String> renamed;
}

/// Gives every page, and the cover, of an imported [story] a new, unguessable picture identity.
///
/// A file is untrusted: its page identities could equal those of another book
/// or of a child's hero on this device, and storing under them would overwrite
/// that picture. Fresh identities make that impossible, and renaming pages
/// without bytes too means a page can never display another book's picture.
RemappedStory remapStoryPictures(StoryBook story, {Random? random}) {
  final generator = random ?? Random.secure();
  final prefix = List<String>.generate(
    16,
    (_) => generator.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
  final renamed = <String, String>{};
  // Works on the stored form, so everything else a book carries stays as it
  // was. One picture named twice (an earlier version of a page names the same
  // one) gets one fresh identity.
  List<Object?> remapPages(List<StoryPage> pages) => <Object?>[
    for (final page in pages)
      <String, Object?>{
        ...page.toJson(),
        'sceneDescription': _renamedScene(
          page.sceneDescription,
          (id) =>
              renamed.putIfAbsent(id, () => 'imp-$prefix-${renamed.length}'),
        ),
      },
  ];
  final json = story.toJson();
  final cover = story.content.coverId;
  json['content'] = <String, Object?>{
    ...json['content']! as Map<String, Object?>,
    'pages': remapPages(story.content.pages),
    // The cover is renamed like a page, so it can never show, or overwrite,
    // another book's picture.
    if (cover != null)
      'coverId': renamed.putIfAbsent(
        cover,
        () => 'imp-$prefix-${renamed.length}',
      ),
  };
  if (story.revisions.isNotEmpty) {
    json['revisions'] = <Object?>[
      for (final revision in story.revisions)
        <String, Object?>{
          ...revision.toJson(),
          'pages': remapPages(revision.pages),
        },
    ];
  }
  return RemappedStory(story: StoryBook.fromJson(json), renamed: renamed);
}

/// [description] naming [rename]'s identity, or itself when it names none.
String _renamedScene(String description, String Function(String id) rename) {
  final provenance = BridgeStoryProvenance.fromSceneDescription(description);
  if (provenance == null) return description;
  return BridgeStoryProvenance(
    scene: provenance.scene,
    storyId: provenance.storyId,
    illustrationId: rename(provenance.illustrationId),
  ).toSceneDescription();
}
