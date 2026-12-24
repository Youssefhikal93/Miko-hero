import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_reading_settings.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/narration/ambience/ambience_providers.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_providers.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/features/reader/coloring_book_flow.dart';
import 'package:miko_hero/features/reader/narration_controller.dart';
import 'package:miko_hero/features/reader/pdf_options_sheet.dart';
import 'package:miko_hero/features/reader/reader_controls.dart';
import 'package:miko_hero/features/reader/reader_dialogs.dart';
import 'package:miko_hero/features/reader/reader_page_picker.dart';
import 'package:miko_hero/features/reader/reader_spread.dart';
import 'package:miko_hero/features/reader/reader_turn_prompt.dart';
import 'package:miko_hero/features/reader/story_export_controller.dart';
import 'package:miko_hero/features/reader/story_finished_celebration.dart';
import 'package:miko_hero/features/review/story_pictures_sheet.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/parent_gated_action.dart';
import 'package:miko_hero/shared/pdf_preview_page.dart';
import 'package:miko_hero/shared/reading_badge_view.dart';

/// Full-screen illustrated reader with free device narration.
///
/// The page itself only orchestrates: it resolves the route's story, owns the
/// narration session and the page position, answers the reader's three modal
/// questions, and records a finished reading. What a page looks like lives in
/// `reader_spread.dart`, and the chrome around it in `reader_controls.dart`.
class StoryReaderPage extends ConsumerStatefulWidget {
  /// Creates a reader route for one locally persisted story identity.
  const StoryReaderPage({required this.storyId, super.key});

  /// Story identity resolved from the current local library.
  final String storyId;

  @override
  /// Creates page and narration state scoped to this reader session.
  ConsumerState<StoryReaderPage> createState() => _StoryReaderPageState();
}

/// Controls reader page position and active platform narration.
class _StoryReaderPageState extends ConsumerState<StoryReaderPage> {
  PageController? _pageController;
  Future<void> _progress = Future<void>.value();
  late final NarrationController _narration;
  int _pageIndex = 0;
  bool _exporting = false;
  bool _bedtime = false;
  bool _controlsVisible = true;
  bool _sleepTimerChosen = false;
  bool _finishRecorded = false;
  StoryFinishOutcome? _finishOutcome;

  @override
  /// Builds the sentence queue around the provider-owned speech service.
  void initState() {
    super.initState();
    _narration =
        NarrationController(
            ref.read(narrationServiceProvider),
            player: ref.read(clipPlayerFactoryProvider)(),
            clips: ref.read(narrationClipStoreProvider),
            ambience: ref.read(ambiencePlayerFactoryProvider)(),
          )
          ..onPageChanged = _followNarratedPage
          ..onUnavailable = _showNarrationUnavailable
          ..addListener(_narrationChanged);
  }

  @override
  /// Stops speech before releasing the page controller and route state.
  void dispose() {
    _narration
      ..removeListener(_narrationChanged)
      ..dispose();
    _pageController?.dispose();
    super.dispose();
  }

  /// Repaints controls and the sentence highlight as the queue advances.
  void _narrationChanged() {
    if (mounted) setState(() {});
  }

  @override
  /// Resolves the route identity from local state without accepting book payloads.
  ///
  /// A deleted story and one a parent has not approved are the same answer
  /// here: the reader opens neither and offers the shelf instead.
  Widget build(BuildContext context) {
    final state = ref.watch(appControllerProvider);
    return Scaffold(
      body: AppStateBoundary(
        state: state,
        builder: (snapshot) {
          final story = snapshot.storyById(widget.storyId);
          if (story == null ||
              story.reviewStatus != StoryReviewStatus.approved) {
            return const _MissingStory();
          }
          return _reader(snapshot, story);
        },
      ),
    );
  }

  /// Composes page content and controls from one stable story snapshot.
  Widget _reader(AppState state, StoryBook story) {
    final pages = story.content.pages;
    final lastPage = pages.length - 1;
    final profile = state.profileById(story.content.request.profileId);
    final readingSettings =
        profile?.readingSettings ?? const ChildReadingSettings();
    if (_pageController == null) {
      _pageIndex = profile?.resumeIndex(story.id, pages.length) ?? 0;
      _pageController = PageController(
        initialPage: _pageIndex,
        keepPage: false,
      );
    }
    _scheduleFinishCheck(story);
    unawaited(
      _narration.checkVoice(story.content.request.presentation.language),
    );
    // A page's own recording wins; an edited page's old recording is dropped.
    unawaited(
      _narration.loadClips(
        story.id,
        pages.map((page) => page.text).toList(growable: false),
      ),
    );
    final finishOutcome = _finishOutcome;
    final book = Column(
      children: <Widget>[
        ReaderTopRow(
          profile: profile,
          bedtime: _bedtime,
          onClose: () => context.go('/library'),
          onBedtime: _toggleBedtime,
          controlsVisible: _controlsVisible,
          onToggleControls: _toggleControls,
          onRecordNarration: () => _recordNarration(story),
        ),
        Expanded(
          child: Stack(
            children: <Widget>[
              PageView.builder(
                controller: _pageController,
                itemCount: pages.length,
                onPageChanged: (index) => _changePage(index, story),
                itemBuilder: (context, index) {
                  return ReaderSpread(
                    pageContext: ReaderPageContext(
                      story: story,
                      page: pages[index],
                      profile: profile,
                      readingSettings: readingSettings,
                      bedtime: _bedtime,
                      highlightedSentence: _narration.highlightedSentence(
                        index,
                      ),
                      onToggleControls: _toggleControls,
                    ),
                  );
                },
              ),
              if (finishOutcome != null)
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: StoryFinishedCelebration(
                      badge: finishOutcome.badge,
                      scenery: finishOutcome.scenery,
                      theme: finishOutcome.theme,
                      onDismiss: () => setState(() => _finishOutcome = null),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Under the page, never over it: these are words the child must read.
        if (_narration.playback == NarrationPlayback.yourTurn)
          ReaderTurnPrompt(
            onContinue: _controlsVisible
                ? null
                : () => unawaited(_narration.continueTurn()),
          ),
        if (_controlsVisible)
          ReaderControls(
            status: ReaderStatus(
              pageIndex: _pageIndex,
              pageCount: pages.length,
              playback: _narration.playback,
              exporting: _exporting,
              // Taking turns also works in silence, so it needs its button.
              canNarrate:
                  _narration.voiceAvailable != false ||
                  _narration.hasClips ||
                  _narration.takeTurns,
            ),
            actions: ReaderActions(
              navigation: ReaderNavigation(
                previous: _pageIndex == 0
                    ? null
                    : () => _turnTo(_pageIndex - 1),
                next: _pageIndex == lastPage
                    ? null
                    : () => _turnTo(_pageIndex + 1),
              ),
              narration: () => _toggleNarration(story),
              stopNarration: () => unawaited(_narration.stop()),
              narrationSettings: _changeNarrationSettings,
              textSize: profile == null ? null : () => _changeTextSize(profile),
              export: () => _exportStory(story, profile),
              pages: () => unawaited(_pickPage(story)),
              coloring: () => unawaited(startColoringBook(context, ref, story)),
            ),
          ),
      ],
    );
    final keyed = Focus(
      autofocus: true,
      onKeyEvent: (node, event) => _onKey(event, lastPage),
      child: book,
    );
    // A bedtime session keeps the dark page; by day the book sits in the same
    // world as every other screen.
    if (_bedtime) return keyed;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppSurfaces.of(context).backdrop),
      child: keyed,
    );
  }

  /// Hides or restores the buttons under the book.
  void _toggleControls() =>
      setState(() => _controlsVisible = !_controlsVisible);

  /// Turns pages with the arrow keys and brings hidden buttons back on any key.
  ///
  /// Arrows follow the reading direction, so in a right-to-left interface the
  /// left arrow turns forward. The way out stays on screen, so a keyboard
  /// reader never has to guess how to leave.
  KeyEventResult _onKey(KeyEvent event, int lastPage) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowLeft) {
      final forward = (key == LogicalKeyboardKey.arrowRight) != rtl;
      final target = _pageIndex + (forward ? 1 : -1);
      if (target < 0 || target > lastPage) return KeyEventResult.handled;
      unawaited(_turnTo(target));
      return KeyEventResult.handled;
    }
    if (!_controlsVisible) {
      setState(() => _controlsVisible = true);
    }
    return KeyEventResult.ignored;
  }

  /// Lets the child jump to a page from its picture.
  Future<void> _pickPage(StoryBook story) async {
    final index = await showReaderPagePicker(
      context,
      story: story,
      currentIndex: _pageIndex,
    );
    if (index == null || index == _pageIndex || !mounted) return;
    await _turnTo(index);
  }

  /// Records the visible page and lets narration decide whether to continue.
  ///
  /// A page turn the sentence queue itself requested keeps narrating; a swipe
  /// or arrow tap by the reader stops it and clears the highlight.
  void _changePage(int pageIndex, StoryBook story) {
    unawaited(_narration.handlePageChange(pageIndex));
    setState(() {
      _pageIndex = pageIndex;
      _finishOutcome = null;
    });
    if (!_finishRecorded && pageIndex < story.content.pages.length - 1) {
      final profiles = ref.read(profileControllerProvider);
      _progress = _progress.then((_) async {
        try {
          await profiles.saveBookmark(
            story.content.request.profileId,
            story.id,
            pageIndex,
          );
        } on Exception {
          // A storage failure must not block reading or later page turns.
        }
      });
    }
    _noteFinishedStory(story, pageIndex);
  }

  /// Counts a story a child opened directly on its last page, once per session.
  void _scheduleFinishCheck(StoryBook story) {
    if (_finishRecorded || _pageIndex != story.content.pages.length - 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _noteFinishedStory(story, _pageIndex);
    });
  }

  /// Records one finished reading when the last page of a story is reached.
  ///
  /// Guarded per reader session so paging back and forth never celebrates
  /// twice; the profile itself keeps distinct identities, so a story read again
  /// tomorrow still counts only once.
  void _noteFinishedStory(StoryBook story, int pageIndex) {
    if (_finishRecorded || pageIndex != story.content.pages.length - 1) return;
    // A parent previewing a draft is not a child finishing a book.
    if (story.reviewStatus == StoryReviewStatus.draft) return;
    _finishRecorded = true;
    final profiles = ref.read(profileControllerProvider);
    _progress = _progress.then((_) => _recordFinishedStory(story, profiles));
  }

  /// Persists the finished story and celebrates a badge the moment it is earned.
  Future<void> _recordFinishedStory(
    StoryBook story,
    ProfileController profiles,
  ) async {
    try {
      final outcome = await profiles.completeStory(
        story.content.request.profileId,
        story.id,
      );
      if (outcome == null || !mounted) return;
      if (!_bedtime) {
        setState(() => _finishOutcome = outcome);
        return;
      }
      // A bouncing picture is the wrong thing to show a child falling asleep.
      final badge = outcome.badge;
      if (badge == null) return;
      final text = AppLocalizations.of(context);
      reportActionOutcome(
        ScaffoldMessenger.of(context),
        text.badgeEarned(readingBadgeName(text, badge)),
      );
    } on Exception {
      // A profile deleted while its story is open must not break reading.
    }
  }

  /// Dims and warms the reader for one bedtime session without persisting it.
  void _toggleBedtime() {
    setState(() => _bedtime = !_bedtime);
    if (_bedtime && (_narration.isActive || _narration.ambienceRunning)) {
      _applyBedtimeSleepTimer();
    }
  }

  /// Selects the ten-minute limit unless a timer was already chosen this session.
  void _applyBedtimeSleepTimer() {
    if (_sleepTimerChosen || _narration.sleepTimer.isActive) return;
    _narration.setSleepTimer(NarrationSleepTimer.tenMinutes);
    final duration = NarrationSleepTimer.tenMinutes.duration!;
    reportActionOutcome(
      ScaffoldMessenger.of(context),
      AppLocalizations.of(context).bedtimeSleepTimerApplied(duration.inMinutes),
    );
  }

  /// Follows the sentence queue into the next page of a rest-of-story reading.
  void _followNarratedPage(int pageIndex) => unawaited(_turnTo(pageIndex));

  /// Turns the book to one page, the single animation every page turn uses.
  Future<void> _turnTo(int pageIndex) async {
    final controller = _pageController;
    if (!mounted || controller == null || !controller.hasClients) return;
    // A neighbouring page glides; a far jump or a reduced-motion setting
    // simply lands, so nothing sweeps past a child who asked for stillness.
    final near = (pageIndex - _pageIndex).abs() <= 1;
    if (!near || MediaQuery.disableAnimationsOf(context)) {
      controller.jumpToPage(pageIndex);
      return;
    }
    await controller.animateToPage(
      pageIndex,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
    );
  }

  /// Plays, pauses, or resumes sentence-by-sentence narration.
  Future<void> _toggleNarration(StoryBook story) async {
    // iPhone Safari only allows sound that starts inside the tap itself.
    _narration.primeAudio();
    switch (_narration.playback) {
      case NarrationPlayback.playing:
        await _narration.pause();
      case NarrationPlayback.paused:
        await _narration.resume();
      case NarrationPlayback.yourTurn:
        await _narration.continueTurn();
      case NarrationPlayback.idle:
        if (_bedtime) _applyBedtimeSleepTimer();
        await _narration.start(
          pageTexts: story.content.pages
              .map((page) => page.text)
              .toList(growable: false),
          pageIndex: _pageIndex,
          language: story.content.request.presentation.language,
        );
    }
  }

  /// Opens the parent-gated recording page, then picks up what was recorded.
  ///
  /// A background sound stops too, or the microphone would record it.
  Future<void> _recordNarration(StoryBook story) async {
    await _narration.stop();
    _narration.suspendAmbience();
    if (!mounted) return;
    await context.push('/narration/${story.id}');
    _narration.invalidateClips();
    if (mounted) setState(() {});
  }

  /// Opens session narration choices and requeues only when the scope changes.
  ///
  /// Pace and sleep timer apply to playback that is already running, so a
  /// bedtime limit never costs the listener their place in the story.
  Future<void> _changeNarrationSettings() async {
    final selected = await showNarrationSettingsDialog(
      context,
      current: _selection,
      onApplyTap: _narration.primeAudio,
    );
    if (selected == null || !mounted) return;
    final requeue =
        selected.scope != _narration.scope ||
        selected.takeTurns != _narration.takeTurns;
    _sleepTimerChosen = _sleepTimerChosen || selected.sleepTimerChosen;
    _narration
      ..setSpeed(selected.speed)
      ..setScope(selected.scope)
      ..setSleepTimer(selected.sleepTimer)
      ..setTakeTurns(value: selected.takeTurns)
      ..setAutoTurn(value: selected.autoTurn)
      ..setAmbience(selected.ambience);
    if (_bedtime && _narration.ambienceRunning) _applyBedtimeSleepTimer();
    if (requeue) await _narration.stop();
  }

  /// Returns the current session choices as one immutable dialog value.
  NarrationSelection get _selection {
    return NarrationSelection(
      speed: _narration.speed,
      scope: _narration.scope,
      sleepTimer: _narration.sleepTimer,
      remainingSleep: _narration.remainingSleep,
      takeTurns: _narration.takeTurns,
      autoTurn: _narration.autoTurn,
      ambience: _narration.ambience,
      ambienceSupported: _narration.ambienceSupported,
    );
  }

  /// Opens the hero's saved prose size without closing the book.
  ///
  /// The choice is the same reading comfort Settings edits, so a size picked
  /// mid-story is the size this child keeps in every later book.
  Future<void> _changeTextSize(ChildProfile profile) async {
    final settings = profile.readingSettings;
    final size = await showTextSizeDialog(context, current: settings.textSize);
    if (size == null || size == settings.textSize || !mounted) return;
    try {
      await ref
          .read(profileControllerProvider)
          .setReadingSettings(profile.id, settings.withTextSize(size));
    } on Exception {
      if (mounted) {
        reportActionOutcome(
          ScaffoldMessenger.of(context),
          AppLocalizations.of(context).somethingWentWrong,
        );
      }
    }
  }

  /// Requests parent access and the cover choice before writing a story file.
  ///
  /// The photo question is only asked when the hero still has a saved photo;
  /// otherwise the photo-free cover is the only possible result.
  Future<void> _exportStory(StoryBook story, ChildProfile? profile) async {
    if (_exporting) return;
    await runParentGatedAction<StoryPdfOptions, bool>(
      context,
      ref,
      confirm: (context) => _chooseOptions(context, story, profile),
      run: (context, options) => _savePdf(story, options: options),
      report: (text, saved) => saved ? text.pdfSaved : text.pdfSaveCancelled,
      onFailure: (text, failure) => text.pdfExportFailed,
    );
  }

  /// Asks how this PDF should look; the photo is offered only while the hero
  /// still has one, and starts off.
  Future<StoryPdfOptions?> _chooseOptions(
    BuildContext context,
    StoryBook story,
    ChildProfile? profile,
  ) {
    return showPdfOptionsSheet(
      context,
      current: StoryPdfOptions.forBook(story.content.request.prompt.birthday),
      heroName: story.content.request.heroName,
      canIncludePhoto: profile != null && profile.photoBase64.isNotEmpty,
      originalLanguage: story.content.request.presentation.language,
      secondLanguages: <AppLanguage>[
        for (final entry in story.content.printableTranslations) entry.language,
      ],
    );
  }

  /// Renders the PDF, previews it, and saves it only if the parent approves.
  ///
  /// The preview and the save use the same prepared bytes. Cancelling at the
  /// preview or at the save dialog is a normal "not saved" answer.
  Future<bool> _savePdf(
    StoryBook story, {
    required StoryPdfOptions options,
  }) async {
    final text = AppLocalizations.of(context);
    final controller = ref.read(storyExportControllerProvider);
    setState(() => _exporting = true);
    final PreparedPdf pdf;
    try {
      pdf = await controller.prepare(story, options: options);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
    if (!mounted) return false;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => PdfPreviewPage(
          pdf: pdf,
          onSave: (prepared) =>
              controller.save(prepared, text.exportPdfDialogTitle),
          gapActionBuilder: cloudBooks && BridgeStoryProvenance.isCloud(story)
              ? (preview, gaps) => OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(preview).pop(false);
                    unawaited(showStoryPictures(context, ref, story.id));
                  },
                  icon: const Icon(AppIcons.illustrate),
                  label: Text(text.picturesDrawMissing(gaps.length)),
                )
              : null,
        ),
      ),
    );
    return saved ?? false;
  }

  /// Explains a missing platform voice without blocking text-based reading.
  void _showNarrationUnavailable() {
    if (!mounted) return;
    final text = AppLocalizations.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.narrationUnavailable)));
  }
}

/// Safe destination when a deep link targets a deleted local story.
class _MissingStory extends StatelessWidget {
  /// Creates a non-sensitive recovery view for an unresolved story identity.
  const _MissingStory();

  @override
  /// Offers a library exit without leaking the missing route identity.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Center(
      child: FilledButton.tonal(
        onPressed: () => context.go('/library'),
        child: Text(text.somethingWentWrong),
      ),
    );
  }
}
