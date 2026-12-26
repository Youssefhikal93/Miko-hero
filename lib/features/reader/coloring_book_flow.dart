import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/export/line_art.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/reader/coloring_book_controller.dart';
import 'package:miko_hero/features/reader/story_export_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/parent_gated_action.dart';
import 'package:miko_hero/shared/pdf_preview_page.dart';

/// Makes a coloring book of [story] behind the parent gate.
///
/// Sequence: parent PIN, one question (print the words too?), drawing with
/// progress and a way to stop, then the shared PDF preview, which lists any
/// page that could not be drawn and lets the parent decide whether to save.
/// Stopping, or leaving the preview, writes nothing.
Future<void> startColoringBook(
  BuildContext context,
  WidgetRef ref,
  StoryBook story,
) {
  return runParentGatedAction<bool, bool>(
    context,
    ref,
    confirm: _askOptions,
    run: (context, captions) => _makeAndPreview(context, ref, story, captions),
    report: (text, saved) => saved ? text.pdfSaved : text.pdfSaveCancelled,
    onFailure: (text, failure) => text.coloringBookFailed,
  );
}

Future<bool?> _askOptions(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (_) => const _ColoringOptionsDialog(),
  );
}

Future<bool> _makeAndPreview(
  BuildContext context,
  WidgetRef ref,
  StoryBook story,
  bool captions,
) async {
  final text = AppLocalizations.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final token = LineArtToken();
  final progress = ValueNotifier<_Progress>(const _Progress(1, 1, 0));
  var progressOpen = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog(progress: progress, onCancel: token.cancel),
  ).whenComplete(() => progressOpen = false);
  final PreparedPdf pdf;
  try {
    pdf = await ref
        .read(coloringBookControllerProvider)
        .prepare(
          story,
          captions: captions,
          token: token,
          onProgress: (page, total, fraction) =>
              progress.value = _Progress(page, total, fraction),
        );
  } on LineArtCancelled {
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

class _Progress {
  const _Progress(this.page, this.total, this.fraction);

  final int page;
  final int total;
  final double fraction;
}

/// Asks whether the story's words are printed under each picture.
class _ColoringOptionsDialog extends StatefulWidget {
  const _ColoringOptionsDialog();

  @override
  State<_ColoringOptionsDialog> createState() => _ColoringOptionsDialogState();
}

class _ColoringOptionsDialogState extends State<_ColoringOptionsDialog> {
  bool _captions = true;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(text.coloringBookDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(text.coloringBookExplain),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _captions,
            title: Text(text.coloringBookCaptions),
            onChanged: (value) => setState(() => _captions = value ?? true),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(text.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_captions),
          child: Text(text.coloringBookMake),
        ),
      ],
    );
  }
}

/// Shows how far the drawing has got and lets the parent stop it.
class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog({required this.progress, required this.onCancel});

  final ValueListenable<_Progress> progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: AlertDialog(
        content: ValueListenableBuilder<_Progress>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(text.coloringBookWorking(value.page, value.total)),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: value.fraction),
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
