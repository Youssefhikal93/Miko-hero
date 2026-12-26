import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/features/reader/pdf_layout_choices.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_language_dropdown.dart';

/// Asks how one PDF should look before it is rendered and previewed.
///
/// A value in, a value out, like the reader's other dialogs: [current] is what
/// the sheet starts on, [heroName] names the hero in the questions, and
/// [canIncludePhoto] says whether the hero still has a saved photo to offer.
/// Returns the confirmed [StoryPdfOptions], or null when the parent cancelled
/// and nothing should be rendered. The choices belong to this one export and
/// are never written back to the story or the profile.
///
/// [secondLanguages] are the languages the book holds a reviewed translation
/// into; the two-language choice is offered only when there are any, beside
/// the book's own [originalLanguage].
Future<StoryPdfOptions?> showPdfOptionsSheet(
  BuildContext context, {
  required StoryPdfOptions current,
  required String heroName,
  required bool canIncludePhoto,
  AppLanguage? originalLanguage,
  List<AppLanguage> secondLanguages = const <AppLanguage>[],
}) {
  return showModalBottomSheet<StoryPdfOptions>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _PdfOptionsSheet(
      current: current,
      heroName: heroName,
      canIncludePhoto: canIncludePhoto,
      originalLanguage: originalLanguage,
      secondLanguages: secondLanguages,
    ),
  );
}

/// The scrollable form behind [showPdfOptionsSheet].
class _PdfOptionsSheet extends StatefulWidget {
  /// Creates the form starting from [current].
  const _PdfOptionsSheet({
    required this.current,
    required this.heroName,
    required this.canIncludePhoto,
    required this.originalLanguage,
    required this.secondLanguages,
  });

  final StoryPdfOptions current;
  final String heroName;
  final bool canIncludePhoto;
  final AppLanguage? originalLanguage;
  final List<AppLanguage> secondLanguages;

  @override
  /// Creates the edit buffer the confirm button hands back.
  State<_PdfOptionsSheet> createState() => _PdfOptionsSheetState();
}

/// Holds the choices until the parent confirms or cancels.
class _PdfOptionsSheetState extends State<_PdfOptionsSheet> {
  late StoryPdfOptions _options;
  late final TextEditingController _message;

  @override
  /// Copies the incoming choices so cancelling changes nothing.
  void initState() {
    super.initState();
    _options = widget.current;
    _message = TextEditingController(text: widget.current.dedication);
  }

  @override
  /// Releases the message field.
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  /// One large on/off row.
  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: (next) => setState(() => onChanged(next)),
    );
  }

  /// A small section label.
  Widget _heading(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(label, style: Theme.of(context).textTheme.titleSmall),
    );
  }

  /// A row of exclusive choices, each a large chip.
  Widget _choices<T>(
    List<(T, String)> items,
    T selected,
    ValueChanged<T> onChanged,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final (value, label) in items)
          ChoiceChip(
            label: Text(label),
            selected: value == selected,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onSelected: (_) => setState(() => onChanged(value)),
          ),
      ],
    );
  }

  /// Paper, text size, booklet and file size, folded away until asked for.
  Widget _morePrintOptions(AppLocalizations text, ThemeData theme) {
    final spread = _options.layout == PdfLayoutStyle.landscapeSpread;
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const ValueKey<String>('pdf-more-options'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          text.pdfOptionsMoreHeading,
          style: theme.textTheme.titleSmall,
        ),
        children: <Widget>[
          if (_options.secondLanguage == null) ...<Widget>[
            _heading(text.pdfOptionsPaperHeading),
            _choices<PdfPaper>(
              <(PdfPaper, String)>[
                (PdfPaper.a4, text.pdfPaperA4),
                (PdfPaper.a5, text.pdfPaperA5),
                (PdfPaper.square, text.pdfPaperSquare),
              ],
              _options.paper,
              (value) => _options = _options.copyWith(paper: value),
            ),
            _heading(text.pdfOptionsTextSizeHeading),
            _choices<PdfTextSize>(
              <(PdfTextSize, String)>[
                (PdfTextSize.small, text.pdfTextSizeSmall),
                (PdfTextSize.medium, text.pdfTextSizeMedium),
                (PdfTextSize.large, text.pdfTextSizeLarge),
              ],
              _options.textSize,
              (value) => _options = _options.copyWith(textSize: value),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const ValueKey<String>('pdf-booklet'),
              contentPadding: EdgeInsets.zero,
              title: Text(text.pdfOptionsBooklet),
              subtitle: Text(
                spread
                    ? text.pdfOptionsBookletNotWithSpread
                    : text.pdfOptionsBookletHint,
              ),
              value: _options.printsBooklet,
              onChanged: spread
                  ? null
                  : (next) => setState(
                      () => _options = _options.copyWith(booklet: next),
                    ),
            ),
          ],
          _heading(text.pdfOptionsFileHeading),
          _choices<PdfFileQuality>(
            <(PdfFileQuality, String)>[
              (PdfFileQuality.bestForPrinting, text.pdfFileBest),
              (PdfFileQuality.smallerFile, text.pdfFileSmaller),
            ],
            _options.fileQuality,
            (value) => _options = _options.copyWith(fileQuality: value),
          ),
        ],
      ),
    );
  }

  @override
  /// Lays out the layout, cover, dedication and extra-page choices.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(text.exportPdfOptionsTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(text.pdfOptionsOnlyThisBook, style: theme.textTheme.bodySmall),
          if (widget.originalLanguage != null &&
              widget.secondLanguages.isNotEmpty) ...<Widget>[
            _heading(text.pdfOptionsTwoLanguagesHeading),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                ChoiceChip(
                  key: const ValueKey<String>('pdf-language-one'),
                  label: Text(
                    text.pdfOptionsOneLanguage(
                      appLanguageName(text, widget.originalLanguage!),
                    ),
                  ),
                  selected: _options.secondLanguage == null,
                  onSelected: (_) => setState(
                    () =>
                        _options = _options.copyWith(clearSecondLanguage: true),
                  ),
                ),
                for (final language in widget.secondLanguages)
                  ChoiceChip(
                    key: ValueKey<String>('pdf-language-${language.code}'),
                    label: Text(
                      text.pdfOptionsTwoLanguages(
                        appLanguageName(text, widget.originalLanguage!),
                        appLanguageName(text, language),
                      ),
                    ),
                    selected: _options.secondLanguage == language,
                    onSelected: (_) => setState(
                      () => _options = _options.copyWith(
                        secondLanguage: language,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (_options.secondLanguage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                text.pdfOptionsTwoLanguagesNote,
                style: theme.textTheme.bodySmall,
              ),
            )
          else ...<Widget>[
            _heading(text.pdfOptionsLayoutHeading),
            PdfLayoutChoices(
              selected: _options.layout,
              onChanged: (value) =>
                  setState(() => _options = _options.copyWith(layout: value)),
            ),
          ],
          _heading(text.pdfOptionsCoverHeading),
          _toggle(
            text.pdfOptionsShowHeroOnCover(widget.heroName),
            _options.showHeroOnCover,
            (value) => _options = _options.copyWith(showHeroOnCover: value),
          ),
          if (widget.canIncludePhoto) ...<Widget>[
            _toggle(
              text.includePhotoOnCover(widget.heroName),
              _options.includeCoverPhoto,
              (value) => _options = _options.copyWith(includeCoverPhoto: value),
            ),
            Text(text.exportPdfPhotoNotice, style: theme.textTheme.bodySmall),
          ],
          _heading(text.pdfOptionsDedicationLabel),
          TextField(
            key: const ValueKey<String>('pdf-dedication'),
            controller: _message,
            maxLength: maxDedicationLength,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: text.pdfOptionsDedicationHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) {
              _options = _options.copyWith(dedication: value);
            },
          ),
          _toggle(
            text.pdfOptionsShowDate,
            _options.showDate,
            (value) => _options = _options.copyWith(showDate: value),
          ),
          _heading(text.pdfOptionsPagesHeading),
          _toggle(
            text.pdfOptionsQuestions,
            _options.reflectionQuestions,
            (value) => _options = _options.copyWith(reflectionQuestions: value),
          ),
          _toggle(
            text.pdfOptionsActivity,
            _options.activityPage,
            (value) => _options = _options.copyWith(activityPage: value),
          ),
          _toggle(
            text.pdfOptionsCertificate,
            _options.certificate,
            (value) => _options = _options.copyWith(certificate: value),
          ),
          _morePrintOptions(text, theme),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(text.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_options),
                child: Text(text.reviewPreview),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
