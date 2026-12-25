import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/review/story_rewrite_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// Longest note a parent can type for their own rewrite; the Worker's limit.
const maximumRewriteNoteLength = 200;

/// Opens the parent-only rewrite sheet for one draft.
///
/// Behind the parent check; every request asks again, with the cloud consent.
/// Never offered from the child's reader controls.
Future<void> showStoryRewrite(
  BuildContext context,
  WidgetRef ref,
  String storyId,
) async {
  if (!await requestParentAccess(context, ref) || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        ParentAccessGate(child: StoryRewriteSheet(storyId: storyId)),
  );
}

/// Lets a parent pick a page, ask for new words, and keep one of the two.
class StoryRewriteSheet extends ConsumerStatefulWidget {
  /// Creates the sheet for the stored draft [storyId].
  const StoryRewriteSheet({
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

  /// Local identity of the draft, resolved fresh from the library each build.
  final String storyId;

  @override
  ConsumerState<StoryRewriteSheet> createState() => _StoryRewriteSheetState();
}

class _StoryRewriteSheetState extends ConsumerState<StoryRewriteSheet> {
  final _note = TextEditingController();
  bool _busy = false;
  bool _own = false;
  int? _page;
  ({int index, String words})? _candidate;
  String? _notice;
  late final StoryRewriteController _controller = ref.read(
    storyRewriteControllerProvider,
  );

  @override
  void dispose() {
    // A closed sheet abandons its request and any unkept suggestion: the
    // suggestion is only ever in memory, so nothing is left in storage.
    if (_busy) unawaited(_controller.cancel());
    _note.dispose();
    super.dispose();
  }

  StoryBook? get _story =>
      ref.read(appControllerProvider).value?.storyById(widget.storyId);

  /// Ends one request with one sentence; nothing was changed.
  String _failure(AppLocalizations text, Object error) {
    return switch (error) {
      CloudFailure.quota => text.rewriteQuota,
      CloudFailure.dailyQuota ||
      CloudFailure.signedOut ||
      CloudFailure.noAddress =>
        cloudFailureMessage(context, text, error) ?? text.rewriteQuota,
      CloudFailure.cancelled => text.rewriteStopped,
      _ => text.rewriteFailed,
    };
  }

  Future<void> _ask(CloudRewriteKind kind) async {
    final story = _story;
    final index = _page;
    if (story == null || index == null || _busy) return;
    final note = _note.text.trim();
    if (kind == CloudRewriteKind.custom && note.isEmpty) return;
    // One request at a time: stopping this one would stop a book as well.
    final jobs = await ref.read(generationQueueControllerProvider.future);
    if (!mounted) return;
    if (jobs.any((job) => job.status == GenerationJobStatus.running)) {
      setState(() => _notice = AppLocalizations.of(context).liveBookInProgress);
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
    final text = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
    });
    String? notice;
    ({int index, String words})? candidate;
    try {
      candidate = (
        index: index,
        words: await _controller.suggest(
          story,
          index,
          kind,
          consent,
          instruction: note,
        ),
      );
    } on Object catch (error) {
      notice = _failure(text, error);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _candidate = candidate;
      _notice = notice;
    });
  }

  Future<void> _keepNew() async {
    final candidate = _candidate;
    if (candidate == null) return;
    final text = AppLocalizations.of(context);
    try {
      await _controller.keep(widget.storyId, candidate.index, candidate.words);
      if (mounted) {
        setState(() {
          _candidate = null;
          _page = null;
          _own = false;
          _note.clear();
          _notice = text.rewriteSaved;
        });
      }
    } on Object {
      if (mounted) setState(() => _notice = text.somethingWentWrong);
    }
  }

  void _keepCurrent() => setState(() {
    _candidate = null;
    _notice = null;
  });

  void _choosePage(int? index) => setState(() {
    _page = index;
    _own = false;
    _note.clear();
    _notice = null;
  });

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    ref.watch(appControllerProvider);
    final story = _story;
    if (story == null) return const SizedBox.shrink();
    final pages = story.content.pages;
    final direction =
        story.content.request.presentation.language == AppLanguage.arabic
        ? TextDirection.rtl
        : TextDirection.ltr;
    final candidate = _candidate;
    final page = _page;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        shrinkWrap: true,
        children: <Widget>[
          Text(
            text.rewriteTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (_notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _notice!,
                key: const ValueKey<String>('rewrite-notice'),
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
                Expanded(child: Text(text.rewriteWorking)),
                TextButton(
                  key: const ValueKey<String>('rewrite-stop'),
                  onPressed: () => unawaited(_controller.cancel()),
                  child: Text(text.cancel),
                ),
              ],
            )
          else if (candidate != null)
            _Compare(
              label: _label(text, pages, candidate.index),
              current: pages[candidate.index].text,
              candidate: candidate.words,
              direction: direction,
              onKeepNew: _keepNew,
              onKeepCurrent: _keepCurrent,
            )
          else if (page == null) ...<Widget>[
            Text(text.rewriteChoosePage),
            const SizedBox(height: 8),
            for (final (index, entry) in pages.indexed)
              Card(
                child: ListTile(
                  key: ValueKey<String>('rewrite-page-${entry.number}'),
                  title: Text(_label(text, pages, index)),
                  subtitle: Text(
                    entry.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: direction,
                  ),
                  onTap: () => _choosePage(index),
                ),
              ),
          ] else
            _Options(
              label: _label(text, pages, page),
              words: pages[page].text,
              direction: direction,
              own: _own,
              note: _note,
              onKind: _ask,
              onOwn: () => setState(() => _own = true),
              onOtherPage: () => _choosePage(null),
            ),
        ],
      ),
    );
  }

  /// "Page 3", or "Page 6, the ending" for the last page.
  String _label(AppLocalizations text, List<StoryPage> pages, int index) =>
      index == pages.length - 1
      ? text.rewriteEndingPage(pages[index].number)
      : text.reviewPageNumber(pages[index].number);
}

/// The chosen page's words and the four ways to ask for new ones.
class _Options extends StatelessWidget {
  const _Options({
    required this.label,
    required this.words,
    required this.direction,
    required this.own,
    required this.note,
    required this.onKind,
    required this.onOwn,
    required this.onOtherPage,
  });

  final String label;
  final String words;
  final TextDirection direction;
  final bool own;
  final TextEditingController note;
  final void Function(CloudRewriteKind) onKind;
  final VoidCallback onOwn;
  final VoidCallback onOtherPage;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(words, textDirection: direction),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final (kind, name) in <(CloudRewriteKind, String)>[
              (CloudRewriteKind.shorter, text.rewriteShorter),
              (CloudRewriteKind.simpler, text.rewriteSimpler),
              (CloudRewriteKind.funnier, text.rewriteFunnier),
            ])
              FilledButton.tonal(
                key: ValueKey<String>('rewrite-${kind.name}'),
                onPressed: () => onKind(kind),
                child: Text(name),
              ),
            OutlinedButton(
              key: const ValueKey<String>('rewrite-own'),
              onPressed: onOwn,
              child: Text(text.rewriteOwn),
            ),
          ],
        ),
        if (own) ...<Widget>[
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey<String>('rewrite-note'),
            controller: note,
            minLines: 1,
            maxLines: 3,
            inputFormatters: <TextInputFormatter>[
              LengthLimitingTextInputFormatter(maximumRewriteNoteLength),
            ],
            decoration: InputDecoration(labelText: text.rewriteOwnLabel),
          ),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: note,
            builder: (context, _) => FilledButton.icon(
              key: const ValueKey<String>('rewrite-go'),
              onPressed: note.text.trim().isEmpty
                  ? null
                  : () => onKind(CloudRewriteKind.custom),
              icon: const Icon(AppIcons.suggest),
              label: Text(text.rewriteGo),
            ),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          key: const ValueKey<String>('rewrite-other-page'),
          onPressed: onOtherPage,
          child: Text(text.rewriteOtherPage),
        ),
      ],
    );
  }
}

/// The current and the new words one above the other, then asks which to keep.
class _Compare extends StatelessWidget {
  const _Compare({
    required this.label,
    required this.current,
    required this.candidate,
    required this.direction,
    required this.onKeepNew,
    required this.onKeepCurrent,
  });

  final String label;
  final String current;
  final String candidate;
  final TextDirection direction;
  final VoidCallback onKeepNew;
  final VoidCallback onKeepCurrent;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget block(String title, String words, Key key, Color color) => Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(words, key: key, textDirection: direction),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        block(
          text.rewriteCurrent,
          current,
          const ValueKey<String>('rewrite-current-words'),
          scheme.surfaceContainerHighest,
        ),
        block(
          text.rewriteNew,
          candidate,
          const ValueKey<String>('rewrite-new-words'),
          scheme.primaryContainer,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton(
              key: const ValueKey<String>('rewrite-keep-new'),
              onPressed: onKeepNew,
              child: Text(text.rewriteKeepNew),
            ),
            OutlinedButton(
              key: const ValueKey<String>('rewrite-keep-current'),
              onPressed: onKeepCurrent,
              child: Text(text.rewriteKeepCurrent),
            ),
          ],
        ),
      ],
    );
  }
}
