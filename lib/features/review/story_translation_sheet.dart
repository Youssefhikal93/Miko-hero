import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_revision.dart';
import 'package:miko_hero/core/models/story_translation.dart';
import 'package:miko_hero/features/review/story_translation_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_language_dropdown.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// Width from which the original and the translation sit side by side.
const _sideBySideWidth = 600.0;

/// Opens the parent-only "Two languages" sheet for one approved book.
///
/// Behind the parent check; a cloud translation asks again, with the cloud
/// consent. Never offered from the child's reader controls.
Future<void> showStoryTranslation(
  BuildContext context,
  WidgetRef ref,
  String storyId,
) async {
  if (!await requestParentAccess(context, ref) || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // A swipe would close the sheet past the unsaved-words question.
    enableDrag: false,
    builder: (context) =>
        ParentAccessGate(child: StoryTranslationSheet(storyId: storyId)),
  );
}

/// Lets a parent type or request a second-language version, correct it page
/// by page beside the original, and mark it as reviewed.
class StoryTranslationSheet extends ConsumerStatefulWidget {
  /// Creates the sheet for the stored approved book [storyId].
  const StoryTranslationSheet({
    required this.storyId,
    this.askConsent = CloudConsent.askWords,
    super.key,
  });

  /// Asks the parent for the cloud consent; tests hand in a stand-in.
  final Future<CloudConsent?> Function(
    BuildContext context,
    WidgetRef ref,
    String profileId,
    String heroName,
  )
  askConsent;

  /// Local identity of the book, resolved fresh from the library each build.
  final String storyId;

  @override
  ConsumerState<StoryTranslationSheet> createState() =>
      _StoryTranslationSheetState();
}

class _StoryTranslationSheetState extends ConsumerState<StoryTranslationSheet> {
  late AppLanguage _language;
  final _title = TextEditingController();
  final List<TextEditingController> _pages = <TextEditingController>[];
  bool _dirty = false;
  bool _busy = false;
  String? _notice;
  late final StoryTranslationController _controller = ref.read(
    storyTranslationControllerProvider,
  );

  StoryBook? get _story =>
      ref.read(appControllerProvider).value?.storyById(widget.storyId);

  @override
  void initState() {
    super.initState();
    final story = _story;
    final languages = story == null
        ? AppLanguage.values
        : _controller.languagesFor(story);
    _language =
        story?.content.translations.firstOrNull?.language ?? languages.first;
    if (story != null) _load(story);
  }

  @override
  void dispose() {
    if (_busy) unawaited(_controller.cancel());
    _title.dispose();
    for (final page in _pages) {
      page.dispose();
    }
    super.dispose();
  }

  /// Fills the boxes from the saved translation into [_language], or blanks.
  void _load(StoryBook story) {
    final saved = story.content.translationFor(_language);
    final count = story.content.pages.length;
    for (final page in _pages) {
      page.dispose();
    }
    _pages
      ..clear()
      ..addAll(<TextEditingController>[
        for (var i = 0; i < count; i++)
          TextEditingController(
            text: saved != null && i < saved.pages.length ? saved.pages[i] : '',
          ),
      ]);
    _title.text = saved?.title ?? '';
    _dirty = false;
  }

  void _edited() => setState(() {
    _dirty = true;
    _notice = null;
  });

  void _choose(StoryBook story, AppLanguage language) => setState(() {
    _language = language;
    _notice = null;
    _load(story);
  });

  String _failure(AppLocalizations text, Object error) {
    return switch (error) {
      CloudFailure.quota => text.translateQuota,
      CloudFailure.dailyQuota ||
      CloudFailure.signedOut ||
      CloudFailure.noAddress =>
        cloudFailureMessage(context, text, error) ?? text.translateQuota,
      CloudFailure.cancelled => text.translateStopped,
      _ => text.translateFailed,
    };
  }

  bool get _anyText =>
      _title.text.trim().isNotEmpty ||
      _pages.any((page) => page.text.trim().isNotEmpty);

  Future<void> _ask(StoryBook story) async {
    if (_busy) return;
    final text = AppLocalizations.of(context);
    if (_anyText) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(text.translateReplaceQuestion),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(text.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(text.translateReplace),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    // One request at a time: stopping this one would stop a book as well.
    final jobs = await ref.read(generationQueueControllerProvider.future);
    if (!mounted) return;
    if (jobs.any((job) => job.status == GenerationJobStatus.running)) {
      setState(() => _notice = text.liveBookInProgress);
      return;
    }
    final request = story.content.request;
    final consent = await widget.askConsent(
      context,
      ref,
      request.profileId,
      request.heroName,
    );
    if (consent == null || !mounted) return;
    setState(() {
      _busy = true;
      _notice = null;
    });
    String? notice;
    StoryTranslation? draft;
    try {
      draft = await _controller.suggest(story, _language, consent);
    } on Object catch (error) {
      notice = _failure(text, error);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = notice;
      if (draft != null) {
        _title.text = draft.title;
        for (final (i, page) in draft.pages.indexed) {
          _pages[i].text = page;
        }
        _dirty = true;
      }
    });
  }

  /// Closes the sheet, asking first when typed words would be lost.
  Future<void> _close() async {
    if (_dirty) {
      final text = AppLocalizations.of(context);
      final save = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(text.translateUnsaved),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(text.reviewDiscardChanges),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(text.translateSave),
            ),
          ],
        ),
      );
      if (save == null || !mounted) return;
      if (save) await _save();
      // Words that could not be saved stay on screen with the reason.
      if (!mounted || (save && _dirty)) return;
    }
    Navigator.pop(context);
  }

  Future<void> _save() async {
    final text = AppLocalizations.of(context);
    try {
      await ref
          .read(storyControllerProvider)
          .saveTranslation(
            widget.storyId,
            _language,
            title: _title.text,
            pages: <String>[for (final page in _pages) page.text],
          );
      if (mounted) {
        setState(() {
          _dirty = false;
          _notice = text.translateSaved;
        });
      }
    } on Object {
      if (mounted) setState(() => _notice = text.somethingWentWrong);
    }
  }

  Future<void> _review() async {
    final text = AppLocalizations.of(context);
    try {
      await ref
          .read(storyControllerProvider)
          .reviewTranslation(widget.storyId, _language);
      if (mounted) setState(() => _notice = text.translateReviewedSaved);
    } on Object {
      if (mounted) setState(() => _notice = text.somethingWentWrong);
    }
  }

  Future<void> _remove() async {
    final text = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.translateRemoveQuestion),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(text.cancel),
          ),
          FilledButton(
            key: const ValueKey<String>('translation-remove-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(text.translateRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(storyControllerProvider)
          .removeTranslation(widget.storyId, _language);
      // Read again: the copy from before still holds the removed words.
      final story = _story;
      if (mounted && story != null) {
        setState(() {
          _load(story);
          _notice = null;
        });
      }
    } on Object {
      if (mounted) setState(() => _notice = text.somethingWentWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    ref.watch(appControllerProvider);
    final story = _story;
    if (story == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final original = story.content.request.presentation.language;
    final originalDirection = _direction(original);
    final direction = _direction(_language);
    final saved = story.content.translationFor(_language);
    final originalWords = <String>[
      for (final page in story.content.pages) page.text,
    ];
    final empty = <int>[
      for (final (i, page) in _pages.indexed)
        if (page.text.trim().isEmpty) i,
    ];
    final complete = empty.isEmpty && _title.text.trim().isNotEmpty;
    final reviewedNow =
        saved != null &&
        saved.isReviewedFor(story.content.title, originalWords);
    final changedSince =
        saved != null && saved.reviewed && !reviewedNow && !_dirty;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) unawaited(_close());
      },
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          shrinkWrap: true,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    text.translateStoryAction,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  key: const ValueKey<String>('translation-close'),
                  tooltip: text.close,
                  onPressed: () => unawaited(_close()),
                  icon: const Icon(AppIcons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(text.translateIntro),
            const SizedBox(height: 12),
            Text(
              text.translateLanguageLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final language in _controller.languagesFor(story))
                  ChoiceChip(
                    key: ValueKey<String>('translation-lang-${language.code}'),
                    label: Text(appLanguageName(text, language)),
                    selected: language == _language,
                    onSelected: _dirty || _busy
                        ? null
                        : (_) => _choose(story, language),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_notice != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _notice!,
                  key: const ValueKey<String>('translation-notice'),
                  semanticsLabel: _notice,
                ),
              ),
            if (_busy)
              Row(
                children: <Widget>[
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(text.translateWorking)),
                  TextButton(
                    key: const ValueKey<String>('translation-stop'),
                    onPressed: () => unawaited(_controller.cancel()),
                    child: Text(text.cancel),
                  ),
                ],
              )
            else ...<Widget>[
              _Status(
                key: const ValueKey<String>('translation-status'),
                label: _dirty
                    ? text.translateUnsaved
                    : changedSince
                    ? text.translateOriginalChanged
                    : reviewedNow
                    ? text.translateReviewedState
                    : text.translateNeedsReview,
                good: reviewedNow && !_dirty,
              ),
              if (!reviewedNow) ...<Widget>[
                const SizedBox(height: 6),
                Text(text.translateDraftNote),
              ],
              if (empty.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    text.translateMissingPages(empty.length),
                    key: const ValueKey<String>('translation-missing'),
                  ),
                ),
              if (_title.text.trim().isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(text.translateTitleMissing),
                ),
              if (_controller.canAsk(story)) ...<Widget>[
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    key: const ValueKey<String>('translation-ask'),
                    onPressed: () => _ask(story),
                    icon: const Icon(AppIcons.suggest),
                    label: Text(text.translateAsk),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _Pair(
                originalLabel: text.translateOriginal(
                  appLanguageName(text, original),
                ),
                original: story.content.title,
                originalDirection: originalDirection,
                field: TextField(
                  key: const ValueKey<String>('translation-title'),
                  controller: _title,
                  textDirection: direction,
                  maxLength: maximumStoryTitleLength,
                  decoration: InputDecoration(
                    labelText: text.translateTitleLabel(
                      appLanguageName(text, _language),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) => _edited(),
                ),
              ),
              for (final (i, entry) in story.content.pages.indexed)
                _Pair(
                  originalLabel: text.translateOriginal(
                    appLanguageName(text, original),
                  ),
                  original: entry.text,
                  originalDirection: originalDirection,
                  field: TextField(
                    key: ValueKey<String>('translation-page-$i'),
                    controller: _pages[i],
                    textDirection: direction,
                    minLines: 2,
                    maxLines: 8,
                    inputFormatters: <TextInputFormatter>[
                      LengthLimitingTextInputFormatter(
                        maximumStoryPageTextLength,
                      ),
                    ],
                    decoration: InputDecoration(
                      labelText: text.translatePageLabel(
                        entry.number,
                        appLanguageName(text, _language),
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => _edited(),
                  ),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton(
                    key: const ValueKey<String>('translation-save'),
                    onPressed: _dirty ? _save : null,
                    child: Text(text.translateSave),
                  ),
                  FilledButton.tonal(
                    key: const ValueKey<String>('translation-review'),
                    onPressed: !_dirty && complete && !reviewedNow
                        ? _review
                        : null,
                    child: Text(text.translateReview),
                  ),
                  if (saved != null)
                    OutlinedButton(
                      key: const ValueKey<String>('translation-remove'),
                      onPressed: _remove,
                      child: Text(text.translateRemove),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  TextDirection _direction(AppLanguage language) =>
      language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr;
}

/// One line saying whether the translation can be printed.
class _Status extends StatelessWidget {
  const _Status({required this.label, required this.good, super.key});

  final String label;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: good ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}

/// The original words and the box for their translation, side by side where
/// there is room and one above the other where there is not.
class _Pair extends StatelessWidget {
  const _Pair({
    required this.originalLabel,
    required this.original,
    required this.originalDirection,
    required this.field,
  });

  final String originalLabel;
  final String original;
  final TextDirection originalDirection;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final source = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(originalLabel, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              original,
              textDirection: originalDirection,
              textAlign: TextAlign.start,
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth >= _sideBySideWidth
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: source),
                  const SizedBox(width: 12),
                  Expanded(child: field),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[source, const SizedBox(height: 8), field],
              ),
      ),
    );
  }
}
