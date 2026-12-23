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

/// Gives every page of an imported [story] a new, unguessable picture identity.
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
  final json = story.toJson();
  final content = Map<String, Object?>.of(
    json['content']! as Map<String, Object?>,
  );
  final pages = <Object?>[];
  for (final (index, page) in story.content.pages.indexed) {
    final provenance = BridgeStoryProvenance.fromSceneDescription(
      page.sceneDescription,
    );
    if (provenance == null) {
      pages.add(page.toJson());
      continue;
    }
    final fresh = 'imp-$prefix-$index';
    renamed[provenance.illustrationId] = fresh;
    pages.add(
      StoryPage(
        number: page.number,
        text: page.text,
        sceneDescription: BridgeStoryProvenance(
          scene: provenance.scene,
          storyId: provenance.storyId,
          illustrationId: fresh,
        ).toSceneDescription(),
      ).toJson(),
    );
  }
  content['pages'] = pages;
  json['content'] = content;
  return RemappedStory(story: StoryBook.fromJson(json), renamed: renamed);
}
