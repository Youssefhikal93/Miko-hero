import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/review/story_pictures_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/features/story_creation/story_people_consent.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';
import 'package:miko_hero/shared/story_artwork.dart';

/// Opens the parent-only pictures sheet for one draft or approved book.
///
/// Behind the parent check; every drawing request asks again, with the photo
/// consent. Never offered from the child's reader controls.
Future<void> showStoryPictures(
  BuildContext context,
  WidgetRef ref,
  String storyId,
) async {
  if (!await requestParentAccess(context, ref) || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        ParentAccessGate(child: StoryPicturesSheet(storyId: storyId)),
  );
}

/// Lists a book's pages with their pictures and the commands to redraw them.
class StoryPicturesSheet extends ConsumerStatefulWidget {
  /// Creates the sheet for the stored book [storyId].
  const StoryPicturesSheet({required this.storyId, super.key});

  /// Local identity of the book, resolved fresh from the library each build.
  final String storyId;

  @override
  ConsumerState<StoryPicturesSheet> createState() => _StoryPicturesSheetState();
}

class _StoryPicturesSheetState extends ConsumerState<StoryPicturesSheet> {
  bool _busy = false;
  int? _page;
  ({int index, Uint8List bytes})? _candidate;
  List<int> _missing = const <int>[];
  String? _notice;
  late final StoryPicturesController _controller = ref.read(
    storyPicturesControllerProvider,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_loadMissing());
  }

  @override
  void dispose() {
    // A closed sheet abandons its request and its unkept candidate: the
    // candidate is only ever in memory, so nothing is left in storage.
    if (_busy) unawaited(_controller.cancel());
    super.dispose();
  }

  StoryBook? get _story =>
      ref.read(appControllerProvider).value?.storyById(widget.storyId);

  Future<void> _loadMissing() async {
    final story = _story;
    if (story == null) return;
    final missing = await _controller.missingPages(story);
    if (mounted) setState(() => _missing = missing);
  }

  /// Ends one request with one sentence; nothing was changed unless saved.
  String _failure(AppLocalizations text, Object error) {
    return switch (error) {
      CloudFailure.quota => text.picturesQuota,
      CloudFailure.dailyQuota ||
      CloudFailure.signedOut ||
      CloudFailure.noAddress =>
        cloudFailureMessage(context, text, error) ?? text.picturesQuota,
      CloudFailure.storage => text.picturesNoRoom,
      CloudFailure.cancelled => text.picturesStopped,
      _ => text.picturesFailed,
    };
  }

  /// Asks the parent, then runs [work] while showing that it is waiting.
  Future<void> _request(
    Future<void> Function(StoryBook story, CloudConsent consent) work, {
    int? page,
  }) async {
    final story = _story;
    if (story == null || _busy) return;
    // One request at a time: stopping this one would stop a book as well.
    final jobs = await ref.read(generationQueueControllerProvider.future);
    if (!mounted) return;
    if (jobs.any((job) => job.status == GenerationJobStatus.running)) {
      setState(() => _notice = AppLocalizations.of(context).liveBookInProgress);
      return;
    }
    final request = story.content.request;
    final consent = await CloudConsent.ask(
      context,
      ref,
      request.profileId,
      request.heroName,
      people: photoPeopleOf(
        ref.read(appControllerProvider).requireValue,
        request.profileId,
        request.prompt.memory,
      ),
    );
    if (consent == null || !mounted) return;
    final text = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _page = page;
      _notice = null;
    });
    String? notice;
    try {
      await work(story, consent);
    } on Object catch (error) {
      notice = _failure(text, error);
    }
    if (!mounted) return;
    await _loadMissing();
    if (mounted) {
      setState(() {
        _busy = false;
        _page = null;
        _notice = notice;
      });
    }
  }

  Future<void> _drawMissing() {
    final text = AppLocalizations.of(context);
    return _request((story, consent) async {
      final count = await _controller.drawMissing(story, consent);
      if (mounted) {
        setState(() => _notice = text.picturesDrawn(count));
      }
    });
  }

  Future<void> _drawAnother(int index) {
    return _request((story, consent) async {
      final bytes = await _controller.drawAnother(story, index, consent);
      if (mounted) setState(() => _candidate = (index: index, bytes: bytes));
    }, page: index);
  }

  Future<void> _drawCover() {
    return _request((story, consent) async {
      final bytes = await _controller.drawCover(story, consent);
      if (mounted) {
        setState(() => _candidate = (index: coverCandidate, bytes: bytes));
      }
    }, page: coverCandidate);
  }

  Future<void> _keepNew() async {
    final story = _story;
    final candidate = _candidate;
    if (story == null || candidate == null) return;
    final text = AppLocalizations.of(context);
    try {
      if (candidate.index == coverCandidate) {
        await _controller.keepCover(story, candidate.bytes);
      } else {
        await _controller.keep(story, candidate.index, candidate.bytes);
      }
      if (mounted) {
        setState(() {
          _candidate = null;
          _notice = text.picturesSaved;
        });
      }
    } on Object catch (error) {
      if (mounted) setState(() => _notice = _failure(text, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    ref.watch(appControllerProvider);
    final story = _story;
    if (story == null) return const SizedBox.shrink();
    final candidate = _candidate;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        shrinkWrap: true,
        children: <Widget>[
          Text(
            text.picturesTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (_notice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _notice!,
                key: const ValueKey<String>('pictures-notice'),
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
                Expanded(child: Text(text.picturesDrawing)),
                TextButton(
                  key: const ValueKey<String>('pictures-stop'),
                  onPressed: () => unawaited(_controller.cancel()),
                  child: Text(text.stopIllustrating),
                ),
              ],
            )
          else if (_missing.isNotEmpty && candidate == null)
            FilledButton.icon(
              key: const ValueKey<String>('pictures-draw-missing'),
              onPressed: _drawMissing,
              icon: const Icon(AppIcons.illustrate),
              label: Text(text.picturesDrawMissing(_missing.length)),
            ),
          const SizedBox(height: 12),
          if (candidate != null)
            _Compare(
              current: candidate.index == coverCandidate
                  ? StoryArtwork.ownCoverOf(ref, story)
                  : StoryArtwork.pageOf(
                      ref,
                      story.content.pages[candidate.index],
                    ),
              candidate: candidate.bytes,
              portrait: candidate.index == coverCandidate,
              onKeepNew: _keepNew,
              onKeepCurrent: () => setState(() => _candidate = null),
            )
          else ...<Widget>[
            _CoverRow(
              picture: StoryArtwork.ownCoverOf(ref, story),
              waiting: _busy && _page == coverCandidate,
              onDraw: _busy ? null : _drawCover,
            ),
            for (final (index, page) in story.content.pages.indexed)
              _PageRow(
                number: page.number,
                picture: StoryArtwork.pageOf(ref, page),
                waiting: _busy && _page == index,
                onAnother: _busy ? null : () => _drawAnother(index),
              ),
          ],
        ],
      ),
    );
  }
}

/// Marks the cover as the thing a candidate replaces; pages are zero or more.
const coverCandidate = -1;

/// The cover: its picture, or a note that it has none, and the draw command.
class _CoverRow extends StatelessWidget {
  const _CoverRow({
    required this.picture,
    required this.waiting,
    required this.onDraw,
  });

  final Uint8List? picture;
  final bool waiting;
  final VoidCallback? onDraw;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          _Thumb(bytes: picture, size: 108, portrait: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  text.picturesCoverTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (picture == null) Text(text.picturesCoverAbsent),
                const SizedBox(height: 6),
                OutlinedButton(
                  key: const ValueKey<String>('pictures-cover'),
                  onPressed: onDraw,
                  child: Text(
                    picture == null
                        ? text.picturesCoverDraw
                        : text.picturesCoverAnother,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One page: its picture, or a note that it has none, and the redraw command.
class _PageRow extends StatelessWidget {
  const _PageRow({
    required this.number,
    required this.picture,
    required this.waiting,
    required this.onAnother,
  });

  final int number;
  final Uint8List? picture;
  final bool waiting;
  final VoidCallback? onAnother;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          _Thumb(bytes: picture, size: 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(text.reviewPageNumber(number)),
                if (picture == null) Text(text.picturesAbsent),
                const SizedBox(height: 6),
                OutlinedButton(
                  key: ValueKey<String>('pictures-another-$number'),
                  onPressed: onAnother,
                  child: Text(text.picturesAnother),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows the current and the new picture side by side, then asks which to keep.
class _Compare extends StatelessWidget {
  const _Compare({
    required this.current,
    required this.candidate,
    required this.portrait,
    required this.onKeepNew,
    required this.onKeepCurrent,
  });

  final Uint8List? current;
  final Uint8List candidate;
  final bool portrait;
  final VoidCallback onKeepNew;
  final VoidCallback onKeepCurrent;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    Widget labelled(String label, Uint8List? bytes) => Expanded(
      child: Column(
        children: <Widget>[
          Text(label),
          const SizedBox(height: 6),
          _Thumb(bytes: bytes, size: 160, portrait: portrait),
        ],
      ),
    );
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            labelled(text.picturesCurrent, current),
            const SizedBox(width: 12),
            labelled(text.picturesNew, candidate),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            FilledButton(
              key: const ValueKey<String>('pictures-keep-new'),
              onPressed: onKeepNew,
              child: Text(text.picturesKeepNew),
            ),
            OutlinedButton(
              key: const ValueKey<String>('pictures-keep-current'),
              onPressed: onKeepCurrent,
              child: Text(text.picturesKeepCurrent),
            ),
          ],
        ),
      ],
    );
  }
}

/// A square picture, or a plain frame while there is none.
class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.bytes,
    required this.size,
    this.portrait = false,
  });

  final Uint8List? bytes;
  final double size;

  /// Whether the frame is 2:3 (a cover) rather than square (a page).
  final bool portrait;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: portrait ? size * 2 / 3 : size,
        height: size,
        child: bytes == null
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(AppIcons.pictureMayNotFit, color: scheme.outline),
              )
            : Image.memory(
                bytes!,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: Icon(AppIcons.pictureMayNotFit, color: scheme.outline),
                ),
                excludeFromSemantics: true,
              ),
      ),
    );
  }
}
