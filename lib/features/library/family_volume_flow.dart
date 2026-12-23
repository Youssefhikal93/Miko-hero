import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/export/family_volume_service.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/features/library/family_volume_controller.dart';
import 'package:miko_hero/features/library/family_volume_page.dart';
import 'package:miko_hero/features/reader/story_export_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/parent_gated_action.dart';
import 'package:miko_hero/shared/pdf_preview_page.dart';

/// Makes a family book from approved books, behind the parent gate.
///
/// Sequence: parent PIN, choosing and ordering the books, building with
/// progress and a working Cancel, then the shared PDF preview, which lists the
/// missing pictures book by book. Cancelling or leaving the preview writes
/// nothing, and no choice made here is stored.
Future<void> startFamilyVolume(BuildContext context, WidgetRef ref) {
  return runParentGatedAction<FamilyVolumeRequest, bool>(
    context,
    ref,
    confirm: (context) {
      final text = AppLocalizations.of(context);
      return Navigator.of(context).push<FamilyVolumeRequest>(
        MaterialPageRoute<FamilyVolumeRequest>(
          fullscreenDialog: true,
          builder: (_) => FamilyVolumePage(
            candidates: ref.read(familyVolumeControllerProvider).candidates(),
            defaultTitle: text.familyBookDefaultTitle,
          ),
        ),
      );
    },
    run: (context, request) => _makeAndPreview(context, ref, request),
    report: (text, saved) => saved ? text.pdfSaved : text.pdfSaveCancelled,
    onFailure: (text, failure) =>
        failure is FamilyVolumeException &&
            failure.reason != FamilyVolumeFailure.empty
        ? switch (failure.reason) {
            FamilyVolumeFailure.tooManyBooks ||
            FamilyVolumeFailure.tooManyStoryPages => text.familyBookTooLong(
              maxVolumeStoryPages,
            ),
            FamilyVolumeFailure.tooManySheets => text.familyBookTooBig,
            _ => text.familyBookFailed,
          }
        : text.familyBookFailed,
  );
}

Future<bool> _makeAndPreview(
  BuildContext context,
  WidgetRef ref,
  FamilyVolumeRequest request,
) async {
  final text = AppLocalizations.of(context);
  final language = AppLanguage.fromCode(
    Localizations.localeOf(context).languageCode,
  );
  final navigator = Navigator.of(context, rootNavigator: true);
  final token = LineArtToken();
  final progress = ValueNotifier<(int, int)>((1, request.stories.length));
  var progressOpen = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog(progress: progress, onCancel: token.cancel),
  ).whenComplete(() => progressOpen = false);
  final PreparedPdf pdf;
  try {
    pdf = await ref
        .read(familyVolumeControllerProvider)
        .prepare(
          request,
          language: language,
          fallbackTitle: text.familyBookDefaultTitle,
          token: token,
          onProgress: (book, total) => progress.value = (book, total),
        );
  } on FamilyVolumeCancelled {
    return false;
  } finally {
    if (progressOpen) navigator.pop();
    progress.dispose();
  }
  if (!context.mounted) return false;
  final exporter = ref.read(storyExportControllerProvider);
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      fullscreenDialog: true,
      builder: (_) => PdfPreviewPage(
        pdf: pdf,
        onSave: (prepared) =>
            exporter.save(prepared, text.exportPdfDialogTitle),
      ),
    ),
  );
  return saved ?? false;
}

/// Shows which book is being added and lets the parent stop.
class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog({required this.progress, required this.onCancel});

  final ValueListenable<(int, int)> progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: ValueListenableBuilder<(int, int)>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(text.familyBookWorking(value.$1, value.$2)),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: value.$2 == 0 ? null : value.$1 / value.$2,
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(onPressed: onCancel, child: Text(text.cancel)),
        ],
      ),
    );
  }
}
