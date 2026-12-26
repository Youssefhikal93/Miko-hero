import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_providers.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/features/settings/cloud_access_controller.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';

/// Supplies application-wide preference and deletion commands to settings.
final settingsControllerProvider = Provider<SettingsController>(
  SettingsController.new,
);

/// Owns locale persistence and deliberate deletion of all family data.
class SettingsController {
  /// Retains access to the shared snapshot and local repository.
  SettingsController(this._ref);

  final Ref _ref;

  /// Persists an interface locale before rebuilding localized widgets.
  Future<void> setLocale(Locale locale) {
    return _ref.read(libraryTransactionProvider).setLocale(locale);
  }

  /// Deletes all family content, and the family password an app keeps, while
  /// preserving the interface locale.
  Future<void> clearFamilyData() async {
    await _ref.read(libraryTransactionProvider).clearFamilyData();
    if (cloudBooks) await _ref.read(illustrationStoreProvider).clear();
    try {
      await _ref.read(narrationClipStoreProvider).clear();
    } on Exception {
      // Recordings belong to deleted stories and are never played again.
    }
    _ref.invalidate(generationQueueControllerProvider);
    // Last, and never silently: a password that stayed behind must not be
    // reported as deleted.
    if (_ref.read(nativeCloudProvider)) {
      await _ref.read(cloudAccessControllerProvider.notifier).forget();
    }
  }
}
