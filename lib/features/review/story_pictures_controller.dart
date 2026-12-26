import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';

/// Supplies the parent commands that draw a book's pictures again.
final storyPicturesControllerProvider = Provider<StoryPicturesController>(
  StoryPicturesController.new,
);

/// Draws missing pictures and alternatives for books already on this device.
///
/// A page's picture is stored under the key written into its scene
/// description. Every command here keeps that key: a chosen version replaces
/// the bytes under the same key, so the reader, the PDF, backups, deletion and
/// every restored text version keep pointing at the right picture. A candidate
/// exists only in memory until the parent keeps it, so an abandoned request
/// leaves nothing in storage.
///
/// Each command takes a [CloudConsent], which is single use: the caller asks
/// the parent (PIN and photo consent) once per request. Nothing here is
/// reachable from the child's reader controls.
class StoryPicturesController {
  /// Retains access to the generator, picture store and library.
  StoryPicturesController(this._ref);

  final Ref _ref;
  bool _stopped = false;

  /// Whether pictures can be drawn for [story] at all.
  ///
  /// Only books made by the cloud generator carry a picture key and a scene
  /// that can be drawn again.
  bool canDraw(StoryBook story) => BridgeStoryProvenance.isCloud(story);

  /// Zero-based pages of [story] that have no picture on this device.
  Future<List<int>> missingPages(StoryBook story) async {
    final store = _ref.read(illustrationStoreProvider);
    final missing = <int>[];
    for (final (index, page) in story.content.pages.indexed) {
      final key = _provenance(page).illustrationId;
      try {
        if (await store.read(key) == null) missing.add(index);
      } on Object {
        missing.add(index);
      }
    }
    return missing;
  }

  /// Asks for one more version of page [index] without touching the current.
  ///
  /// Returns the candidate bytes, held only by the caller.
  Future<Uint8List> drawAnother(
    StoryBook story,
    int index,
    CloudConsent consent,
  ) async {
    final page = story.content.pages[index];
    final generator = _generator(story, consent);
    return generator.withPhotoConsent(
      consent.photoPeople,
      () => generator.drawCandidate(
        story.content.request,
        scene: _provenance(page).scene,
        page: index,
        pages: story.content.pages.length,
        lookBook: story.content.lookBook,
      ),
    );
  }

  /// Draws every page of [story] that has no picture, one request each.
  ///
  /// Pages that already have a picture are never asked for again. Pictures
  /// drawn before a stop, a used-up allowance or a failure are kept. Returns
  /// how many were drawn when it finishes.
  Future<int> drawMissing(
    StoryBook story,
    CloudConsent consent, {
    void Function(int done, int total)? onProgress,
  }) async {
    final generator = _generator(story, consent);
    final missing = await missingPages(story);
    var done = 0;
    _stopped = false;
    await generator.withPhotoConsent(consent.photoPeople, () async {
      for (final index in missing) {
        if (_stopped) throw CloudFailure.cancelled;
        onProgress?.call(done, missing.length);
        final provenance = _provenance(story.content.pages[index]);
        await generator.drawPage(
          story.content.request,
          key: provenance.illustrationId,
          scene: provenance.scene,
          page: index,
          pages: story.content.pages.length,
          lookBook: story.content.lookBook,
        );
        done++;
        _refresh(provenance.illustrationId);
      }
    });
    return done;
  }

  /// Asks for another cover without touching the current one.
  ///
  /// Draws a missing cover too: an older book has none until the parent asks.
  /// Returns the candidate bytes, held only by the caller.
  Future<Uint8List> drawCover(StoryBook story, CloudConsent consent) async {
    return _generator(story, consent).drawCoverCandidate(
      story.content.request,
      scene: _provenance(story.content.pages.first).scene,
      lookBook: story.content.lookBook,
    );
  }

  /// Makes [bytes] the book's cover, replacing the old one only now.
  ///
  /// Stored under the book's own cover key, never a page's. A book that had no
  /// cover gets one recorded; a full browser store leaves everything as it was
  /// and reports [CloudFailure.storage].
  Future<void> keepCover(StoryBook story, Uint8List bytes) async {
    final key = story.content.coverId ?? coverKeyFor(story.id);
    try {
      await _ref.read(illustrationStoreProvider).write(key, bytes);
    } on Object {
      throw CloudFailure.storage;
    }
    _refresh(key);
    if (story.content.coverId == key) return;
    await _ref
        .read(libraryTransactionProvider)
        .updateStory(story.id, (current) => current.withCover(key));
  }

  /// Makes [bytes] the picture of page [index], replacing the old one.
  ///
  /// The old picture stays until the new bytes are written; a full browser
  /// store therefore leaves the current picture in place and reports
  /// [CloudFailure.storage]. The page's "may not fit" flag is cleared.
  Future<void> keep(StoryBook story, int index, Uint8List bytes) async {
    final key = _provenance(story.content.pages[index]).illustrationId;
    try {
      await _ref.read(illustrationStoreProvider).write(key, bytes);
    } on Object {
      throw CloudFailure.storage;
    }
    _refresh(key);
    await _ref
        .read(libraryTransactionProvider)
        .updateStory(
          story.id,
          (current) => current.withPictureConfirmed(index),
        );
  }

  /// Stops a request that is waiting for a picture.
  Future<void> cancel() async {
    _stopped = true;
    final generator = _ref.read(storyGeneratorProvider);
    if (generator is CloudStoryGenerator) {
      await generator.cancelActiveGeneration();
    }
  }

  CloudStoryGenerator _generator(StoryBook story, CloudConsent consent) {
    final generator = _ref.read(storyGeneratorProvider);
    if (generator is! CloudStoryGenerator || !canDraw(story)) {
      throw CloudFailure.unavailable;
    }
    final profileId = story.content.request.profileId;
    if (_ref.read(appControllerProvider).requireValue.profileById(profileId) ==
        null) {
      throw const UnknownEntityException('child profile');
    }
    if (!consent.consume(profileId)) throw CloudFailure.cancelled;
    return generator;
  }

  BridgeStoryProvenance _provenance(StoryPage page) {
    final provenance = BridgeStoryProvenance.fromSceneDescription(
      page.sceneDescription,
    );
    if (provenance == null) throw const UnknownEntityException('picture');
    return provenance;
  }

  void _refresh(String key) => invalidateCachedIllustrations(_ref, [key]);
}

/// The store key a cover drawn later for the book [storyId] is kept under.
///
/// The book's own identity when that is a usable key, so one book never shares
/// a cover with another; otherwise a time-based one.
String coverKeyFor(String storyId) {
  final key = '$storyId-cover';
  return isUsableIllustrationId(key)
      ? key
      : 'cover-${DateTime.now().microsecondsSinceEpoch}';
}
