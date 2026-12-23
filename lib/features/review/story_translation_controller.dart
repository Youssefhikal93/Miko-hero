import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_translation.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';

/// Supplies the parent commands that translate an approved book.
final storyTranslationControllerProvider = Provider<StoryTranslationController>(
  StoryTranslationController.new,
);

/// Asks the cloud writer for a draft translation of a whole approved book.
///
/// A suggestion is only a value held by the caller: nothing is stored until
/// the parent saves it through [StoryController.saveTranslation], and a saved
/// translation is never printable until the parent has reviewed it. Typing a
/// translation by hand needs none of this and works without the cloud.
///
/// [suggest] takes a [CloudConsent], which is single use: the caller asks the
/// parent once per request.
class StoryTranslationController {
  /// Retains access to the generator.
  StoryTranslationController(this._ref);

  final Ref _ref;

  /// Whether the cloud can translate [story] on this device.
  ///
  /// Only an approved book, and only while the cloud writer is the app's
  /// generator.
  bool canAsk(StoryBook story) =>
      story.reviewStatus == StoryReviewStatus.approved &&
      _ref.read(storyGeneratorProvider) is CloudStoryGenerator;

  /// Languages [story] can be translated into: every one except its own.
  List<AppLanguage> languagesFor(StoryBook story) => <AppLanguage>[
    for (final language in AppLanguage.values)
      if (language != story.content.request.presentation.language) language,
  ];

  /// Asks for the whole book in [to] without touching [story].
  ///
  /// Returns an unreviewed draft, or throws a [CloudFailure]: a wrong number of
  /// pages, a lost name placeholder or an over-long answer is
  /// [CloudFailure.unavailable], never a quiet gap.
  Future<StoryTranslation> suggest(
    StoryBook story,
    AppLanguage to,
    CloudConsent consent,
  ) async {
    final generator = _ref.read(storyGeneratorProvider);
    if (!canAsk(story) || generator is! CloudStoryGenerator) {
      throw CloudFailure.unavailable;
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
    return generator.translateBook(story, to);
  }

  /// Stops a request that is waiting for the writer.
  Future<void> cancel() async {
    final generator = _ref.read(storyGeneratorProvider);
    if (generator is CloudStoryGenerator) {
      await generator.cancelActiveGeneration();
    }
  }
}
