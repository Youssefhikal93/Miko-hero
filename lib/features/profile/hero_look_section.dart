import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/features/profile/hero_look_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// The parent's place to see how a child's hero looks next to the photo.
///
/// Closed until the parent passes the parent check. From there the parent can
/// read the visible features out of the photo and correct them, ask for
/// another version of the hero and keep the one they like. Every request that
/// sends the photo asks for the photo consent again. A drawn version lives in
/// memory until it is kept, so closing the page leaves nothing in storage.
///
/// Standalone on purpose: it needs only a profile id, so Settings and the
/// family pages can offer the same section for another person.
class HeroLookSection extends ConsumerStatefulWidget {
  /// Creates the section for the stored child [profileId].
  const HeroLookSection({
    required this.profileId,
    this.onWordsChanged,
    super.key,
  });

  /// Identity of the child, resolved fresh from the family each build.
  final String profileId;

  /// Told about every change of the words, so a form around this section can
  /// save what was typed here with its own button too.
  final ValueChanged<String>? onWordsChanged;

  @override
  ConsumerState<HeroLookSection> createState() => _HeroLookSectionState();
}

class _HeroLookSectionState extends ConsumerState<HeroLookSection> {
  late final HeroLookController _controller = ref.read(
    heroLookControllerProvider,
  );
  final TextEditingController _words = TextEditingController();
  bool _open = false;
  bool _busy = false;
  Uint8List? _kept;
  Uint8List? _candidate;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _words.text = _profile?.appearance ?? '';
    _words.addListener(() => widget.onWordsChanged?.call(_words.text));
  }

  @override
  void dispose() {
    // A closed page abandons its request; an unkept candidate was only ever
    // in memory.
    if (_busy) unawaited(_controller.cancel());
    _words.dispose();
    super.dispose();
  }

  ChildProfile? get _profile =>
      ref.read(appControllerProvider).value?.profileById(widget.profileId);

  Future<void> _show() async {
    if (!await requestParentAccess(context, ref) || !mounted) return;
    final kept = await _controller.kept(widget.profileId);
    if (!mounted) return;
    setState(() {
      _open = true;
      _kept = kept;
    });
  }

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
    Future<void> Function(CloudConsent consent) work,
  ) async {
    final profile = _profile;
    if (profile == null || _busy) return;
    // One request at a time: stopping this one would stop a book as well.
    final jobs = await ref.read(generationQueueControllerProvider.future);
    if (!mounted) return;
    if (jobs.any((job) => job.status == GenerationJobStatus.running)) {
      setState(() => _notice = AppLocalizations.of(context).liveBookInProgress);
      return;
    }
    final consent = await CloudConsent.ask(
      context,
      ref,
      profile.id,
      profile.heroName,
    );
    if (consent == null || !mounted) return;
    final text = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
    });
    String? notice;
    try {
      await work(consent);
    } on Object catch (error) {
      notice = _failure(text, error);
    }
    if (mounted) {
      setState(() {
        _busy = false;
        if (notice != null) _notice = notice;
      });
    }
  }

  Future<void> _read() {
    final text = AppLocalizations.of(context);
    return _request((consent) async {
      final words = await _controller.describe(widget.profileId, consent);
      if (!mounted) return;
      setState(() {
        _words.text = words;
        _notice = text.heroLookDescribed;
      });
    });
  }

  Future<void> _draw() {
    return _request((consent) async {
      final bytes = await _controller.drawAnother(widget.profileId, consent);
      if (mounted) setState(() => _candidate = bytes);
    });
  }

  Future<void> _saveWords() async {
    final text = AppLocalizations.of(context);
    try {
      await _controller.saveWords(widget.profileId, _words.text);
      final kept = await _controller.kept(widget.profileId);
      if (!mounted) return;
      setState(() {
        _kept = kept;
        _notice = text.heroLookWordsSaved;
      });
    } on Object {
      if (mounted) setState(() => _notice = text.somethingWentWrong);
    }
  }

  Future<void> _keepNew() async {
    final candidate = _candidate;
    if (candidate == null) return;
    final text = AppLocalizations.of(context);
    try {
      await _controller.keep(widget.profileId, candidate);
      if (!mounted) return;
      setState(() {
        _kept = candidate;
        _candidate = null;
        _notice = text.heroLookKept;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _notice = _failure(text, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final profile = _profile;
    if (profile == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          key: const ValueKey<String>('hero-look-open'),
          onPressed: _show,
          icon: const Icon(AppIcons.lock),
          label: Text(text.heroLookOpen),
        ),
      );
    }
    final candidate = _candidate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(text.heroLookTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _Labelled(
              label: text.heroLookPhoto,
              bytes: base64Decode(profile.photoBase64),
            ),
            _Labelled(
              key: const ValueKey<String>('hero-look-kept'),
              label: text.heroLookHero,
              bytes: _kept,
            ),
            if (candidate != null)
              _Labelled(
                key: const ValueKey<String>('hero-look-candidate'),
                label: text.picturesNew,
                bytes: candidate,
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_kept == null && candidate == null) Text(text.heroLookNoHero),
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _notice!,
              key: const ValueKey<String>('hero-look-notice'),
              semanticsLabel: _notice,
            ),
          ),
        const SizedBox(height: 12),
        if (_busy)
          Row(
            children: <Widget>[
              const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text.heroLookDrawing)),
              TextButton(
                key: const ValueKey<String>('hero-look-stop'),
                onPressed: () => unawaited(_controller.cancel()),
                child: Text(text.stopIllustrating),
              ),
            ],
          )
        else if (candidate != null)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton(
                key: const ValueKey<String>('hero-look-keep-new'),
                onPressed: _keepNew,
                child: Text(text.picturesKeepNew),
              ),
              OutlinedButton(
                key: const ValueKey<String>('hero-look-keep-current'),
                onPressed: () => setState(() => _candidate = null),
                child: Text(text.picturesKeepCurrent),
              ),
            ],
          )
        else
          FilledButton.icon(
            key: const ValueKey<String>('hero-look-draw'),
            onPressed: _draw,
            icon: const Icon(AppIcons.illustrate),
            label: Text(
              _kept == null ? text.heroLookDraw : text.heroLookAnother,
            ),
          ),
        const SizedBox(height: 20),
        TextField(
          key: const ValueKey<String>('hero-look-words'),
          controller: _words,
          enabled: !_busy,
          maxLength: maximumChildAppearanceLength,
          maxLines: 3,
          minLines: 2,
          decoration: InputDecoration(labelText: text.heroLookWordsLabel),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            OutlinedButton(
              key: const ValueKey<String>('hero-look-read'),
              onPressed: _busy ? null : _read,
              child: Text(text.heroLookReadPhoto),
            ),
            FilledButton(
              key: const ValueKey<String>('hero-look-save-words'),
              onPressed: _busy ? null : _saveWords,
              child: Text(text.heroLookSaveWords),
            ),
          ],
        ),
      ],
    );
  }
}

/// A square picture with its label, or a plain frame while there is none.
class _Labelled extends StatelessWidget {
  const _Labelled({super.key, required this.label, required this.bytes});

  final String label;
  final Uint8List? bytes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 104,
            child: bytes == null
                ? ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: Icon(AppIcons.hero, color: scheme.outline),
                  )
                : Image.memory(
                    bytes!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                    errorBuilder: (context, error, stackTrace) => ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: Icon(AppIcons.hero, color: scheme.outline),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
