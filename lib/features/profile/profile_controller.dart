import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_reading_settings.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/core/models/kingdom_theme.dart';
import 'package:miko_hero/core/models/local_identity.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/core/models/unknown_entity_exception.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';

/// Supplies profile commands without exposing persistence details to widgets.
final profileControllerProvider = Provider<ProfileController>(
  ProfileController.new,
);

/// Owns child identity, active profile, gender, and per-child theme commands.
class ProfileController {
  /// Retains the provider scope used to access the shared state and repository.
  ProfileController(this._ref);

  final Ref _ref;

  /// Adds a child or updates one while preserving an explicitly chosen color.
  Future<void> saveProfile({
    required String? profileId,
    required ChildProfileDraft draft,
  }) async {
    if (!draft.gender.isSpecified) {
      throw ArgumentError.value(draft.gender, 'gender');
    }
    final savedProfile = _profileFromDraft(_currentState, profileId, draft);
    await _library.mutateProfiles(
      (profiles) => _upsertProfile(profiles, savedProfile),
      activeProfileId: savedProfile.id,
    );
  }

  /// Makes one existing child active without modifying their saved settings.
  Future<void> activateProfile(String profileId) async {
    _requireProfile(_currentState, profileId);
    // Returning the very list it was handed is how the transaction is told to
    // write the active identity alone and leave the profiles untouched.
    await _library.mutateProfiles(
      (profiles) => profiles,
      activeProfileId: profileId,
    );
  }

  /// Saves the face frame and the words that describe how the hero looks.
  Future<void> setHeroLook(
    String profileId, {
    FaceFrame? frame,
    required String appearance,
  }) async {
    final profile = _requireProfile(_currentState, profileId);
    await _saveProfile(
      profile.withHeroLook(frame: frame, appearance: appearance),
    );
  }

  /// Saves an opaque application color only for the identified child.
  Future<void> setThemeColor(String profileId, int themeColorValue) async {
    if (!isValidProfileThemeColorValue(themeColorValue)) {
      throw ArgumentError.value(themeColorValue, 'themeColorValue');
    }
    final profile = _requireProfile(_currentState, profileId);
    await _saveProfile(profile.withThemeColor(themeColorValue));
  }

  /// Saves story defaults and safety boundaries only for one child profile.
  Future<void> setStoryPreferences(
    String profileId,
    ChildStoryPreferences preferences,
  ) async {
    final profile = _requireProfile(_currentState, profileId);
    final validatedPreferences = ChildStoryPreferences.fromJson(
      preferences.toJson(),
    );
    await _saveProfile(profile.withStoryPreferences(validatedPreferences));
  }

  /// Saves the prose size and easy-reading font of one child's reader.
  Future<void> setReadingSettings(
    String profileId,
    ChildReadingSettings settings,
  ) async {
    final profile = _requireProfile(_currentState, profileId);
    final validatedSettings = ChildReadingSettings.fromJson(settings.toJson());
    await _saveProfile(profile.withReadingSettings(validatedSettings));
  }

  /// Stores the last open page with the same child as the reading rewards.
  Future<void> saveBookmark(String profileId, String storyId, int page) async {
    final profile = _requireProfile(_currentState, profileId);
    final next = profile.withBookmark(storyId, page);
    if (!identical(next, profile)) await _saveProfile(next);
  }

  /// Counts one story as finished and reports a badge earned by doing so.
  ///
  /// Returns the badge the child just reached, or null when the story was
  /// already counted or no threshold was crossed, so the reader can celebrate
  /// exactly once. Distinct stories only: re-reading changes nothing.
  Future<ReadingBadge?> recordFinishedStory(
    String profileId,
    String storyId,
  ) async {
    return (await completeStory(profileId, storyId))?.badge;
  }

  /// Counts one story as finished and describes what the child just won.
  ///
  /// Null when the story was already counted, so a reread can never award
  /// anything twice.
  Future<StoryFinishOutcome?> completeStory(
    String profileId,
    String storyId,
  ) async {
    final profile = _requireProfile(_currentState, profileId);
    final savedProfile = profile.withFinishedStory(storyId);
    if (savedProfile.finishedStoryCount == profile.finishedStoryCount) {
      return null;
    }
    await _saveProfile(savedProfile);
    final count = savedProfile.finishedStoryCount;
    return StoryFinishOutcome(
      badge: ReadingBadge.reachedAt(count),
      scenery: KingdomScenery.wonAt(count),
    );
  }

  /// Drops one story from every child's reward history after it is deleted.
  ///
  /// Keeps badges honest: a story that no longer exists on this device stops
  /// counting for every profile that had finished it.
  Future<void> forgetFinishedStory(String storyId) async {
    final hadFinished = _currentState.profiles.any(
      (profile) => !identical(profile.withoutFinishedStory(storyId), profile),
    );
    // A story no child ever finished changes no profile, so the whole
    // transaction is skipped rather than rewriting the family unchanged.
    if (!hadFinished) return;
    await _library.mutateProfiles(
      (profiles) => profiles
          .map((profile) => profile.withoutFinishedStory(storyId))
          .toList(growable: false),
    );
  }

  /// Saves the castle, frame, backdrop, and symbol of one child's kingdom.
  Future<void> setKingdomTheme(String profileId, KingdomTheme theme) async {
    final profile = _requireProfile(_currentState, profileId);
    final validatedTheme = KingdomTheme.fromJson(theme.toJson());
    await _saveProfile(profile.withKingdomTheme(validatedTheme));
  }

  /// Saves an app-wide theme together with the accent colour that suits it.
  ///
  /// One write, so a child is never left between a new world and an old
  /// colour: the surfaces and the accent change on the same published snapshot.
  Future<void> setKingdomLook(
    String profileId, {
    required KingdomTheme theme,
    required int themeColorValue,
  }) async {
    if (!isValidProfileThemeColorValue(themeColorValue)) {
      throw ArgumentError.value(themeColorValue, 'themeColorValue');
    }
    final profile = _requireProfile(_currentState, profileId);
    final validatedTheme = KingdomTheme.fromJson(theme.toJson());
    await _saveProfile(
      profile.withKingdomTheme(validatedTheme).withThemeColor(themeColorValue),
    );
  }

  /// Persists a Girl/Boy choice and activates the selected story hero.
  Future<void> selectProfile(String profileId, ChildGender gender) async {
    if (!gender.isSpecified) throw ArgumentError.value(gender, 'gender');
    final profile = _requireProfile(_currentState, profileId);
    await _library.mutateProfiles(
      // An unchanged Girl/Boy choice leaves the list identical, which is how
      // the transaction is told to persist the activation alone.
      (profiles) => profile.gender == gender
          ? profiles
          : _upsertProfile(profiles, profile.withGender(gender)),
      activeProfileId: profileId,
    );
  }

  /// Reads the loaded snapshot or preserves the provider's loading error.
  AppState get _currentState {
    return _ref.read(appControllerProvider).requireValue;
  }

  /// The one seam that writes the family and then publishes it.
  LibraryTransaction get _library => _ref.read(libraryTransactionProvider);

  /// Rebuilds a profile from validated form input and its existing palette.
  ChildProfile _profileFromDraft(
    AppState current,
    String? profileId,
    ChildProfileDraft draft,
  ) {
    final existingProfile = profileId == null
        ? null
        : current.profileById(profileId);
    final customTheme = existingProfile?.hasCustomThemeColor ?? false;
    final age = _validatedAge(draft, existingProfile);
    return ChildProfile(
      id: profileId ?? _newProfileId(current.profiles),
      name: draft.name,
      legacyAge: age.years,
      birthDate: age.birthDate,
      photoBase64: draft.photoBase64,
      gender: draft.gender,
      nameSpellings: validChildNameSpellings(draft.nameSpellings),
      faceFrame: draft.faceFrame,
      appearance: validChildAppearance(draft.appearance),
      themeColorValue: customTheme
          ? existingProfile!.themeColorValue
          : defaultProfileThemeColorValue(draft.gender),
      hasCustomThemeColor: customTheme,
      storyPreferences:
          existingProfile?.storyPreferences ??
          ChildStoryPreferences(
            defaultLanguage: AppLanguage.fromCode(current.locale.languageCode),
          ),
      bookmarks: existingProfile?.bookmarks ?? const <String, int>{},
      finishedStoryIds: existingProfile?.finishedStoryIds ?? const <String>[],
      readingSettings:
          existingProfile?.readingSettings ?? const ChildReadingSettings(),
      kingdomTheme: existingProfile?.kingdomTheme ?? const KingdomTheme(),
    );
  }

  /// Resolves the saved birth date and its current age snapshot.
  ///
  /// A new profile must carry a birth date. Editing a profile stored before
  /// birth dates existed may keep the legacy age until the parent picks one.
  /// Rejects any resolved age outside the supported child range.
  ({DateTime? birthDate, int years}) _validatedAge(
    ChildProfileDraft draft,
    ChildProfile? existingProfile,
  ) {
    final birthDate = draft.birthDate == null
        ? existingProfile?.birthDate
        : childCalendarDay(draft.birthDate!);
    if (birthDate == null) {
      final legacyAge = existingProfile?.legacyAge;
      if (legacyAge == null || !isValidChildAge(legacyAge)) {
        throw ArgumentError.value(draft.birthDate, 'birthDate');
      }
      return (birthDate: null, years: legacyAge);
    }
    final years = childAgeOn(birthDate, DateTime.now());
    if (!isValidChildAge(years)) {
      throw ArgumentError.value(draft.birthDate, 'birthDate');
    }
    return (birthDate: birthDate, years: years);
  }

  /// Persists one changed profile while keeping the active child unchanged.
  Future<void> _saveProfile(ChildProfile savedProfile) {
    return _library.mutateProfiles(
      (profiles) => _upsertProfile(profiles, savedProfile),
    );
  }

  /// Rejects commands that reference a profile outside the loaded family.
  ///
  /// Recoverable because a parent can reach it, for example by saving an
  /// editor that was opened before the same profile was deleted.
  ChildProfile _requireProfile(AppState current, String profileId) {
    final profile = current.profileById(profileId);
    if (profile == null) throw const UnknownEntityException('child profile');
    return profile;
  }

  /// Replaces a matching identity or appends a newly created profile.
  List<ChildProfile> _upsertProfile(
    List<ChildProfile> profiles,
    ChildProfile savedProfile,
  ) {
    final savedProfiles = profiles
        .map(
          (profile) => profile.id == savedProfile.id ? savedProfile : profile,
        )
        .toList();
    if (!profiles.any((profile) => profile.id == savedProfile.id)) {
      savedProfiles.add(savedProfile);
    }
    return List<ChildProfile>.unmodifiable(savedProfiles);
  }

  /// Creates a collision-free device-local identity at explicit profile save.
  String _newProfileId(List<ChildProfile> profiles) {
    return newLocalId(
      prefix: 'profile',
      createdAt: DateTime.now(),
      takenIds: profiles.map((profile) => profile.id),
    );
  }
}

/// What one newly finished story won for a child.
class StoryFinishOutcome {
  /// Creates the outcome of a first completion.
  const StoryFinishOutcome({this.badge, this.scenery});

  /// Badge reached by this story, if any.
  final ReadingBadge? badge;

  /// Kingdom scenery unlocked by this story, if any.
  final KingdomScenery? scenery;
}
