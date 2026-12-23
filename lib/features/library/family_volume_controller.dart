import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/export/family_volume_service.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/files/encrypted_file_picker.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/reader/story_export_controller.dart';

/// Supplies the on-device family volume builder.
final familyVolumeServiceProvider = Provider<FamilyVolumeService>((ref) {
  return FamilyVolumeService(stories: ref.read(storyPdfServiceProvider));
});

/// Supplies the family volume command to the shelf.
final familyVolumeControllerProvider = Provider<FamilyVolumeController>(
  FamilyVolumeController.new,
);

/// The books and choices a parent settled on for one volume.
class FamilyVolumeRequest {
  /// Creates the request, with [stories] already in printing order.
  const FamilyVolumeRequest({required this.stories, required this.options});

  /// Approved books, first to last.
  final List<StoryBook> stories;

  /// Title, dedication and photo choice; used for this export only.
  final FamilyVolumeOptions options;
}

/// Reads each chosen book's pictures in turn and hands them to the builder.
class FamilyVolumeController {
  /// Retains the provider scope for service composition.
  const FamilyVolumeController(this._ref);

  final Ref _ref;

  /// Every approved book of every child, newest first; drafts are never here.
  List<StoryBook> candidates() {
    final state = _ref.read(appControllerProvider).value;
    return state?.approvedStories ?? const <StoryBook>[];
  }

  /// Builds the volume, ready to preview. Nothing is saved.
  ///
  /// Pictures are read one book at a time and dropped once that book is on its
  /// pages. A hero's photo is read only when the options switch photos on.
  /// Throws [FamilyVolumeCancelled] when [token] is cancelled, and
  /// [FamilyVolumeException] when the selection is refused.
  Future<PreparedPdf> prepare(
    FamilyVolumeRequest request, {
    required AppLanguage language,
    required String fallbackTitle,
    LineArtToken? token,
    FamilyVolumeProgress? onProgress,
  }) async {
    final exporter = _ref.read(storyExportControllerProvider);
    final state = _ref.read(appControllerProvider).value;
    final options = request.options.printableTitle.isEmpty
        ? FamilyVolumeOptions(
            title: fallbackTitle,
            dedication: request.options.dedication,
            includeCoverPhotos: request.options.includeCoverPhotos,
          )
        : request.options;
    final volume = await _ref
        .read(familyVolumeServiceProvider)
        .build(
          request.stories,
          language: language,
          options: options,
          token: token,
          onProgress: onProgress,
          materialFor: (story) async {
            final profile = state?.profileById(story.content.request.profileId);
            final photo = profile?.photoBase64;
            return FamilyVolumeMaterial(
              illustrations: await exporter.illustrations(story),
              coverPhotoBase64:
                  options.includeCoverPhotos &&
                      photo != null &&
                      photo.isNotEmpty
                  ? photo
                  : null,
              kingdomSymbol: profile?.kingdomTheme.symbol,
            );
          },
        );
    final title = options.printableTitle;
    return PreparedPdf(
      bytes: volume.bytes,
      fileName: '${safeFileStem(title, fallback: 'family-book')}.pdf',
      title: title,
      gaps: volume.gaps,
    );
  }
}
