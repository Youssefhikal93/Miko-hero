import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_revision.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';

/// Supplies the parent commands that write one draft page again.
final storyRewriteControllerProvider = Provider<StoryRewriteController>(
  StoryRewriteController.new,
);

/// Asks the cloud writer for new words for one page of a draft.
///
/// A suggestion is only a string held by the caller: nothing is stored until
/// [keep], which goes through [StoryController.saveDraftEdit]. That is the
/// same path a hand edit takes, so the earlier version stays restorable, the
/// page may be flagged as no longer matching its picture, and every other
/// page, the title, numbering, hero and lesson are written back exactly as
/// they were. A cancelled, rejected or failed request changes nothing.
///
/// [suggest] takes a [CloudConsent], which is single use: the caller asks the
/// parent once per request. Nothing here is reachable from the reader.
class StoryRewriteController {
  /// Retains access to the generator and the draft controller.
  StoryRewriteController(this._ref);

  final Ref _ref;

  /// Whether a draft's pages can be written again on this device.
  ///
  /// Only a draft, and only while the cloud writer is the app's generator.
  bool canRewrite(StoryBook story) =>
      story.reviewStatus == StoryReviewStatus.draft &&
      _ref.read(storyGeneratorProvider) is CloudStoryGenerator;

  /// Asks for new words for zero-based page [index] without touching [story].
  ///
  /// Returns the suggestion, or throws [CloudFailure.unavailable] when the
  /// writer sent back nothing new or too much to keep.
  Future<String> suggest(
    StoryBook story,
    int index,
    CloudRewriteKind kind,
    CloudConsent consent, {
    String instruction = '',
  }) async {
    final generator = _ref.read(storyGeneratorProvider);
    if (!canRewrite(story) || generator is! CloudStoryGenerator) {
      throw CloudFailure.unavailable;
    }
    final pages = story.content.pages;
    if (index < 0 || index >= pages.length) {
      throw RangeError.index(index, pages, 'index');
    }
    final request = story.content.request;
    if (_ref
            .read(appControllerProvider)
            .requireValue
            .profileById(request.profileId) ==
        null) {
      throw const UnknownEntityException('child profile');
    }
    if (!consent.consume(request.profileId)) throw CloudFailure.cancelled;
    final words = await generator.rewritePage(
      request,
      pages: pages.map((page) => page.text).toList(growable: false),
      index: index,
      kind: kind,
      instruction: instruction,
    );
    if (words.length > maximumStoryPageTextLength ||
        words == pages[index].text.trim()) {
      throw CloudFailure.unavailable;
    }
    return words;
  }

  /// Makes [words] the text of page [index], saving a restorable version.
  ///
  /// Reads the draft as it is now, so a page changed meanwhile is not undone.
  /// Refused as [UnknownEntityException] when the book is no longer a draft.
  Future<void> keep(String storyId, int index, String words) async {
    final story = _ref
        .read(appControllerProvider)
        .requireValue
        .storyById(storyId);
    if (story == null) throw const UnknownEntityException('draft');
    final pages = story.content.pages;
    if (index < 0 || index >= pages.length) {
      throw RangeError.index(index, pages, 'index');
    }
    await _ref
        .read(storyControllerProvider)
        .saveDraftEdit(
          storyId,
          title: story.content.title,
          pageTexts: <String>[
            for (final (i, page) in pages.indexed)
              i == index ? words : page.text,
          ],
        );
  }

  /// Stops a request that is waiting for the writer.
  Future<void> cancel() async {
    final generator = _ref.read(storyGeneratorProvider);
    if (generator is CloudStoryGenerator) {
      await generator.cancelActiveGeneration();
    }
  }
}
