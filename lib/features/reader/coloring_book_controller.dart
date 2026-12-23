import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/export/coloring_book_service.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/files/encrypted_file_picker.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/reader/story_export_controller.dart';

/// Supplies the on-device coloring-book renderer.
final coloringBookServiceProvider = Provider<ColoringBookService>((ref) {
  return ColoringBookService();
});

/// Supplies the coloring-book command to the reader.
final coloringBookControllerProvider = Provider<ColoringBookController>(
  ColoringBookController.new,
);

/// Reads an approved story's stored pictures and hands them to the renderer.
class ColoringBookController {
  /// Retains the provider scope for service composition.
  const ColoringBookController(this._ref);

  final Ref _ref;

  /// Renders the coloring book of one approved story, ready to preview.
  ///
  /// Reads the pictures through the same path the PDF export uses, and never
  /// the hero's reference photo. Pages that cannot be drawn come back as gaps.
  /// Throws [LineArtCancelled] when [token] is cancelled.
  Future<PreparedPdf> prepare(
    StoryBook story, {
    required bool captions,
    LineArtToken? token,
    ColoringProgress? onProgress,
  }) async {
    if (story.reviewStatus != StoryReviewStatus.approved) {
      throw StateError('Only approved stories can be exported.');
    }
    final built = await _ref
        .read(coloringBookServiceProvider)
        .build(
          story,
          illustrationBytesById: await _ref
              .read(storyExportControllerProvider)
              .illustrations(story),
          captions: captions,
          token: token,
          onProgress: onProgress,
        );
    return PreparedPdf(
      bytes: built.bytes,
      fileName:
          '${safeFileStem(story.content.title, fallback: story.id)}-coloring.pdf',
      title: story.content.title,
      gaps: built.gaps,
    );
  }
}
