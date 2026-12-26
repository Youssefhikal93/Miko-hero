import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';

/// Supplies the parent commands that decide how a child's hero looks.
final heroLookControllerProvider = Provider<HeroLookController>(
  HeroLookController.new,
);

/// Shows, redraws and keeps one child's illustrated hero, and the words that
/// describe how the child looks.
///
/// Mirrors the pictures controller: a candidate is only ever held by the
/// caller, so abandoning the screen leaves nothing in storage; the kept hero
/// replaces the stored one only when the parent chooses it, and is then used
/// by every book until the photo, the face frame or the words change. A book
/// started without this step draws its hero by itself, as it always did.
///
/// Every command that sends the photo takes a [CloudConsent], which is single
/// use: the caller asks the parent (PIN and photo consent) once per request.
/// The commands work on a profile id and nothing else, so the same controller
/// serves a family member's reference.
class HeroLookController {
  /// Retains access to the generator, store and profiles.
  HeroLookController(this._ref);

  final Ref _ref;

  /// Whether the cloud generator, the only one that draws heroes, is in use.
  bool get isAvailable =>
      _ref.read(storyGeneratorProvider) is CloudStoryGenerator;

  /// The hero stored for the child's present photo, frame and words, or null.
  Future<Uint8List?> kept(String profileId) async {
    try {
      return await _generator().keptHero(_profile(profileId));
    } on Object {
      return null;
    }
  }

  /// Asks for another version of the hero without touching the kept one.
  Future<Uint8List> drawAnother(String profileId, CloudConsent consent) async {
    final profile = _profile(profileId);
    final generator = _generator();
    if (!consent.consume(profileId)) throw CloudFailure.cancelled;
    return generator.drawHeroCandidate(profile);
  }

  /// Makes [bytes] the hero of every later book of this child.
  Future<void> keep(String profileId, Uint8List bytes) async {
    await _generator().keepHero(_profile(profileId), bytes);
  }

  /// Reads the visible features out of the framed face, for the parent to edit.
  Future<String> describe(String profileId, CloudConsent consent) async {
    final profile = _profile(profileId);
    final generator = _generator();
    if (!consent.consume(profileId)) throw CloudFailure.cancelled;
    return generator.describeAppearance(profile);
  }

  /// Saves the words the parent confirmed, keeping the face frame.
  ///
  /// New words give the hero a new version, so the next book draws it again.
  Future<void> saveWords(String profileId, String appearance) async {
    final profile = _profile(profileId);
    await _ref
        .read(profileControllerProvider)
        .setHeroLook(
          profileId,
          frame: profile.faceFrame,
          appearance: appearance,
        );
  }

  /// Stops a request that is waiting for the hero.
  Future<void> cancel() async {
    final generator = _ref.read(storyGeneratorProvider);
    if (generator is CloudStoryGenerator) {
      await generator.cancelActiveGeneration();
    }
  }

  CloudStoryGenerator _generator() {
    final generator = _ref.read(storyGeneratorProvider);
    if (generator is! CloudStoryGenerator) throw CloudFailure.unavailable;
    return generator;
  }

  ChildProfile _profile(String profileId) {
    final profile = _ref
        .read(appControllerProvider)
        .requireValue
        .profileById(profileId);
    if (profile == null) throw const UnknownEntityException('child profile');
    return profile;
  }
}
