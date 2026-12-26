import 'package:flutter/material.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:pdfrx/pdfrx.dart';

/// Builds the widget that draws [pdf]'s pages; replaceable so tests need no
/// PDF engine.
///
/// [onLoaded] must be told whether the document opened, so the page can say
/// when the preview is unavailable while saving stays possible.
typedef PdfViewerBuilder =
    Widget Function(
      BuildContext context,
      PreparedPdf pdf,
      ValueChanged<bool> onLoaded,
    );

/// Draws the exact bytes with PDFium, served from this app's own assets.
///
/// Nothing is fetched from another site: on the web the engine is a bundled
/// WebAssembly file, on a phone it is a native library.
Widget defaultPdfViewerBuilder(
  BuildContext context,
  PreparedPdf pdf,
  ValueChanged<bool> onLoaded,
) {
  return PdfViewer.data(
    pdf.bytes,
    sourceName: pdf.fileName,
    params: PdfViewerParams(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      onDocumentLoadFinished: (_, succeeded) => onLoaded(succeeded),
    ),
  );
}

/// Shows a finished PDF before it is saved and returns whether it was saved.
///
/// Every printable edition opens through this page with a [PreparedPdf]. The
/// page shows `pdf.bytes` and [onSave] receives that same value, so the file
/// written is the document the parent looked at. Pages whose pictures are
/// missing or unreadable are listed; saving then reads "save with words only"
/// so the choice is explicit, and cancelling writes nothing.
///
/// [gapActionBuilder] is the place for offering to draw a missing picture:
/// it is built inside the warning and receives the gaps. Absent means the
/// warning only informs.
class PdfPreviewPage extends StatefulWidget {
  /// Creates a preview of [pdf] whose save button calls [onSave].
  const PdfPreviewPage({
    required this.pdf,
    required this.onSave,
    this.viewerBuilder = defaultPdfViewerBuilder,
    this.gapActionBuilder,
    super.key,
  });

  /// The finished document being previewed and saved.
  final PreparedPdf pdf;

  /// Saves [pdf]'s bytes; true when a file was written, false on cancel.
  final Future<bool> Function(PreparedPdf pdf) onSave;

  /// Draws the pages; defaults to the bundled PDFium viewer.
  final PdfViewerBuilder viewerBuilder;

  /// Optional extra action shown with the missing-picture warning.
  final Widget Function(BuildContext context, List<PdfPictureGap> gaps)?
  gapActionBuilder;

  @override
  State<PdfPreviewPage> createState() => _PdfPreviewPageState();
}

class _PdfPreviewPageState extends State<PdfPreviewPage> {
  bool _saving = false;
  bool _viewerFailed = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final saved = await widget.onSave(widget.pdf);
      // A cancelled save dialog leaves the parent on the preview to decide.
      if (saved && mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final gaps = widget.pdf.gaps;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: text.cancel,
          iconSize: 28,
          constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
          icon: const Icon(AppIcons.close),
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        ),
        title: Text(text.pdfPreviewTitle),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: widget.viewerBuilder(context, widget.pdf, (ok) {
                if (_viewerFailed == !ok || !mounted) return;
                setState(() => _viewerFailed = !ok);
              }),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.5,
              ),
              child: Material(
                color: scheme.surface,
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (gaps.isNotEmpty) ...<Widget>[
                                _GapWarning(
                                  gaps: gaps,
                                  action: widget.gapActionBuilder?.call(
                                    context,
                                    gaps,
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (_viewerFailed) ...<Widget>[
                                Text(text.pdfPreviewUnavailable),
                                const SizedBox(height: 12),
                              ],
                              Text(
                                text.exportPdfPhotoNotice,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.end,
                        children: <Widget>[
                          OutlinedButton(
                            style: _buttonStyle,
                            onPressed: _saving
                                ? null
                                : () => Navigator.of(context).pop(false),
                            child: Text(text.cancel),
                          ),
                          FilledButton.icon(
                            style: _buttonStyle,
                            onPressed: _saving ? null : _save,
                            icon: const Icon(AppIcons.export),
                            label: Text(
                              gaps.isEmpty
                                  ? text.exportPdf
                                  : text.pdfPreviewSaveTextOnly,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static final ButtonStyle _buttonStyle = ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size(56, 56)),
  );
}

/// Names the pages that will print without a picture.
class _GapWarning extends StatelessWidget {
  const _GapWarning({required this.gaps, this.action});

  final List<PdfPictureGap> gaps;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final pages = gaps.map((gap) => gap.pageNumber).join(', ');
    // A volume holds several books, so its gaps are listed under each title.
    final perBook = <String, List<int>>{};
    for (final gap in gaps) {
      final title = gap.bookTitle;
      if (title != null) {
        perBook.putIfAbsent(title, () => <int>[]).add(gap.pageNumber);
      }
    }
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    AppIcons.illustration,
                    color: scheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text.pdfPreviewMissing(gaps.length),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (perBook.isEmpty)
                Text(
                  text.pdfPreviewMissingPages(pages),
                  style: TextStyle(color: scheme.onTertiaryContainer),
                )
              else
                for (final book in perBook.entries)
                  Text(
                    text.pdfPreviewMissingInBook(
                      book.key,
                      book.value.join(', '),
                    ),
                    style: TextStyle(color: scheme.onTertiaryContainer),
                  ),
              Text(
                text.pdfPreviewTextOnlyNote,
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
              if (action != null) ...<Widget>[
                const SizedBox(height: 8),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
