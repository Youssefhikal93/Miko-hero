import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/features/reader/narration_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/hero_face.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/reading_badge_view.dart';

/// The reader's chrome above and below the open book.
///
/// Both rows are value in, callback out: [ReaderStatus] says where the child is
/// and what narration is doing, [ReaderActions] says what may be done about it,
/// and nothing here reads a story, a controller, or a provider. The reader page
/// keeps owning every one of those answers.

/// Immutable values needed to render the reader control bar.
class ReaderStatus {
  /// Groups page progress and narration state into one control input.
  const ReaderStatus({
    required this.pageIndex,
    required this.pageCount,
    required this.playback,
    required this.exporting,
    this.canNarrate = true,
  });

  /// Page the child has open, counted from zero.
  final int pageIndex;

  /// Pages the open book has in total.
  final int pageCount;

  /// What the sentence queue is doing right now.
  final NarrationPlayback playback;

  /// Whether a PDF is being written, which disables asking for another.
  final bool exporting;

  /// Whether the device may be able to read this story aloud.
  ///
  /// False only once it is known to have no voice for the story's language.
  final bool canNarrate;
}

/// User commands exposed by the reader control bar.
class ReaderActions {
  /// Groups navigation and narration commands without boolean action flags.
  const ReaderActions({
    required this.navigation,
    required this.narration,
    required this.stopNarration,
    required this.narrationSettings,
    required this.textSize,
    required this.export,
    this.pages,
  });

  /// Page turns, each absent at the end of the book it points past.
  final ReaderNavigation navigation;

  /// Plays, pauses, or resumes narration, following the current playback.
  final VoidCallback narration;

  /// Ends narration and clears the spoken-sentence tint.
  final VoidCallback stopNarration;

  /// Opens the session's pace, spoken scope, and bedtime limit.
  final VoidCallback narrationSettings;

  /// Absent while the story's hero no longer has a local profile to save to.
  final VoidCallback? textSize;

  /// Asks the parent for a PDF of the open book.
  final VoidCallback export;

  /// Opens the page picker, absent where a reader offers none.
  final VoidCallback? pages;
}

/// Optional page movement commands grouped for the reader control bar.
class ReaderNavigation {
  /// Creates movement callbacks disabled at the beginning and end.
  const ReaderNavigation({required this.previous, required this.next});

  /// Turns back one page, absent on the first page.
  final VoidCallback? previous;

  /// Turns on one page, absent on the last page.
  final VoidCallback? next;
}

/// Hero, exit, and bedtime row printed above the open book.
class ReaderTopRow extends StatelessWidget {
  /// Creates the top row for the child whose story is open.
  const ReaderTopRow({
    required this.profile,
    required this.bedtime,
    required this.onClose,
    required this.onBedtime,
    this.controlsVisible = true,
    this.onToggleControls,
    super.key,
  });

  /// Hero of the open story, absent once their profile has left this device.
  final ChildProfile? profile;

  /// Whether the session's bedtime palette is on.
  final bool bedtime;

  /// Leaves the book for the shelf.
  final VoidCallback onClose;

  /// Turns the session's bedtime palette on or off.
  final VoidCallback onBedtime;

  /// Whether the buttons under the book are showing.
  final bool controlsVisible;

  /// Hides or restores the buttons under the book, absent where not offered.
  ///
  /// With the buttons hidden this row stays, so the way out of the book is
  /// always on screen and in the focus order.
  final VoidCallback? onToggleControls;

  @override
  /// Keeps the exit and the bedtime toggle clear of mobile system insets.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
        child: Row(
          children: <Widget>[
            if (controlsVisible) _HeroAvatar(profile: profile),
            const Spacer(),
            if (onToggleControls != null)
              IconButton(
                onPressed: onToggleControls,
                tooltip: controlsVisible
                    ? text.hideReaderControls
                    : text.showReaderControls,
                iconSize: 28,
                color: AppTheme.light,
                icon: Icon(
                  controlsVisible
                      ? AppIcons.hideControls
                      : AppIcons.showControls,
                ),
              ),
            IconButton(
              onPressed: onClose,
              tooltip: text.close,
              iconSize: 28,
              color: AppTheme.light,
              icon: Icon(AppIcons.close, semanticLabel: text.close),
            ),
            IconButton(
              onPressed: onBedtime,
              tooltip: bedtime ? text.turnOffBedtimeMode : text.bedtimeMode,
              isSelected: bedtime,
              style: IconButton.styleFrom(
                backgroundColor: bedtime
                    ? Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.3)
                    : null,
              ),
              icon: const Icon3D(AppIcon3D.themeNight, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}

/// The hero's own face, ringed in their accent, drawn without a photo asset.
class _HeroAvatar extends StatelessWidget {
  /// Creates the avatar of the child this book belongs to.
  const _HeroAvatar({required this.profile});

  /// Face diameter that keeps the ringed circle at its 42 px reference.
  static const _faceSize = 34.0;

  final ChildProfile? profile;

  @override
  /// Falls back to the hero's initial when no reference photo is saved.
  Widget build(BuildContext context) {
    final hero = profile;
    if (hero == null) return const SizedBox.shrink();
    return Semantics(
      label: hero.name,
      child: HeroFace(
        profile: hero,
        size: _faceSize,
        ring: true,
        background: AppSurfaces.of(context).tile,
      ),
    );
  }
}

/// Reader actions kept outside story direction so controls follow app locale.
class ReaderControls extends StatelessWidget {
  /// Creates controls for the current reader position and narration state.
  const ReaderControls({
    required this.status,
    required this.actions,
    super.key,
  });

  /// Where the child is in the book and what narration is doing.
  final ReaderStatus status;

  /// What the child and the parent may ask of the open book.
  final ReaderActions actions;

  @override
  /// Stacks the page turns, the position, and the tools above system insets.
  ///
  /// Three short rows rather than one long one, so the narrowest supported
  /// phone keeps every control at a full touch target without wrapping.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        decoration: BoxDecoration(
          color: AppSurfaces.of(context).sunken,
          border: Border(
            top: BorderSide(color: AppSurfaces.of(context).hairline),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _narrationRow(context, text),
            const SizedBox(height: 12),
            _progressRow(context, text),
            const SizedBox(height: 4),
            _toolRow(context, text),
          ],
        ),
      ),
    );
  }

  /// Page turns around the one control that reads the story aloud.
  ///
  /// The row follows the interface direction, so an Arabic reader turns pages
  /// with previous and next mirrored. Without a voice for the story the two
  /// turns share the whole row instead of standing around a gap.
  Widget _narrationRow(BuildContext context, AppLocalizations text) {
    final previous = _pageTurnButton(
      context: context,
      tooltip: text.previousPage,
      icon: AppIcons.previousPage,
      onPressed: actions.navigation.previous,
    );
    final next = _pageTurnButton(
      context: context,
      tooltip: text.nextPage,
      icon: AppIcons.nextPage,
      onPressed: actions.navigation.next,
    );
    if (!status.canNarrate) {
      return Row(
        children: <Widget>[
          Expanded(child: previous),
          const SizedBox(width: 12),
          Expanded(child: next),
        ],
      );
    }
    return Row(
      children: <Widget>[
        previous,
        const SizedBox(width: 12),
        Expanded(child: _readToMeButton(text)),
        if (status.playback != NarrationPlayback.idle) ...<Widget>[
          const SizedBox(width: 12),
          _pageTurnButton(
            context: context,
            tooltip: text.stopNarration,
            icon: AppIcons.narrationStop,
            onPressed: actions.stopNarration,
          ),
        ],
        const SizedBox(width: 12),
        next,
      ],
    );
  }

  /// The wide primary control that starts, pauses, and resumes narration.
  Widget _readToMeButton(AppLocalizations text) {
    return Tooltip(
      message: _narrationTooltip(text),
      child: FilledButton.icon(
        onPressed: actions.narration,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
        ),
        icon: Icon(_narrationIcon()),
        label: Text(_narrationLabel(text), overflow: TextOverflow.ellipsis),
      ),
    );
  }

  /// One big round control beside the read-aloud button.
  Widget _pageTurnButton({
    required BuildContext context,
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final accent = Theme.of(context).colorScheme.primary;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 30,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: AppTheme.light,
        backgroundColor: accent.withValues(alpha: 0.3),
        disabledForegroundColor: AppTheme.muted.withValues(alpha: 0.4),
        disabledBackgroundColor: AppSurfaces.of(context).tile,
        minimumSize: const Size.square(56),
      ),
    );
  }

  /// Where the child is in the book, in words and on a path to a star.
  Widget _progressRow(BuildContext context, AppLocalizations text) {
    return Row(
      children: <Widget>[
        // At large text the words may shrink to share the row with the path.
        Flexible(
          child: Text(
            text.pageProgress(status.pageIndex + 1, status.pageCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: AppTheme.light),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _PageDots(
            pageIndex: status.pageIndex,
            pageCount: status.pageCount,
          ),
        ),
        const SizedBox(width: 8),
        Icon3D(
          AppIcon3D.star,
          size: 28,
          dimmed: status.pageIndex < status.pageCount - 1,
        ),
      ],
    );
  }

  /// Pace, bedtime limit, prose size, and the PDF the parent can save.
  ///
  /// The first two only serve narration, so they leave together with it.
  Widget _toolRow(BuildContext context, AppLocalizations text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: <Widget>[
        if (status.canNarrate) ...<Widget>[
          _toolButton(
            context: context,
            tooltip: text.narrationSpeed,
            icon: AppIcon3D.speed,
            onPressed: actions.narrationSettings,
          ),
          _toolButton(
            context: context,
            tooltip: text.sleepTimer,
            icon: AppIcon3D.timer,
            onPressed: actions.narrationSettings,
          ),
        ],
        if (actions.pages != null)
          _toolButton(
            context: context,
            tooltip: text.choosePage,
            icon: AppIcon3D.book,
            onPressed: actions.pages,
          ),
        _toolButton(
          context: context,
          tooltip: text.readerTextSize,
          icon: AppIcon3D.textSize,
          onPressed: actions.textSize,
        ),
        _toolButton(
          context: context,
          tooltip: status.exporting ? text.exportingPdf : text.exportPdf,
          icon: AppIcon3D.printer,
          busy: status.exporting,
          onPressed: status.exporting ? null : actions.export,
        ),
      ],
    );
  }

  /// One 3D tool, greyed out while it cannot be used.
  Widget _toolButton({
    required BuildContext context,
    required String tooltip,
    required AppIcon3D icon,
    required VoidCallback? onPressed,
    bool busy = false,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: AppSurfaces.of(context).tile,
        disabledBackgroundColor: AppSurfaces.of(context).tile,
        minimumSize: const Size(60, 48),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      icon: busy
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon3D(icon, size: 32, dimmed: onPressed == null),
    );
  }

  /// Localizes the play, pause, or resume meaning of the main narration button.
  String _narrationTooltip(AppLocalizations text) {
    return switch (status.playback) {
      NarrationPlayback.playing => text.pauseNarration,
      NarrationPlayback.paused => text.resumeNarration,
      NarrationPlayback.idle => text.playNarration,
    };
  }

  /// Names the invitation to listen, and what the control does once it runs.
  String _narrationLabel(AppLocalizations text) {
    return switch (status.playback) {
      NarrationPlayback.playing => text.pauseNarration,
      NarrationPlayback.paused => text.resumeNarration,
      NarrationPlayback.idle => text.readToMe,
    };
  }

  /// Mirrors the narration state so the control never lies about what it does.
  IconData _narrationIcon() {
    return switch (status.playback) {
      NarrationPlayback.playing => AppIcons.narrationPause,
      NarrationPlayback.paused => AppIcons.narrationPlay,
      NarrationPlayback.idle => AppIcons.narrationPlay,
    };
  }
}

/// The book's pages as one path, filled as far as the child has read.
class _PageDots extends StatelessWidget {
  /// Creates one segment per page of the open book.
  const _PageDots({required this.pageIndex, required this.pageCount});

  final int pageIndex;
  final int pageCount;

  @override
  /// Shares the width between the pages, however many the book has.
  ///
  /// Only the open page's segment carries a key, the way the bars name only
  /// the destination that is open.
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Row(
      children: <Widget>[
        for (var index = 0; index < pageCount; index++)
          Expanded(
            child: Container(
              key: index == pageIndex
                  ? ValueKey<String>('page-dot-$index')
                  : null,
              height: 10,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: index == pageIndex
                    ? accent
                    : index < pageIndex
                    ? accent.withValues(alpha: 0.55)
                    : AppSurfaces.of(context).hairline,
                borderRadius: const BorderRadius.all(Radius.circular(999)),
              ),
            ),
          ),
      ],
    );
  }
}

/// The moment a badge is earned: its picture, bouncing in over the page.
///
/// Laid over the top of the picture rather than opened as a dialog, because it
/// appears as the last page opens and the child still has that page to read.
class BadgeCelebration extends StatelessWidget {
  /// Creates the celebration for [badge].
  const BadgeCelebration({
    required this.badge,
    required this.onDismiss,
    super.key,
  });

  /// Badge the child has just earned.
  final ReadingBadge badge;

  /// Puts the celebration away.
  final VoidCallback onDismiss;

  @override
  /// Announces the badge to a screen reader and holds still when asked to.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    final surfaces = AppSurfaces.of(context);
    final card = Semantics(
      liveRegion: true,
      child: Material(
        elevation: 12,
        color: Color.lerp(surfaces.tile, accent, 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: accent, width: 3),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 4, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon3D(readingBadgeIcon(badge), size: 72),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            text.celebrationTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon3D(AppIcon3D.party, size: 28),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(text.badgeEarned(readingBadgeName(text, badge))),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey<String>('dismiss-celebration'),
                onPressed: onDismiss,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(AppIcons.close),
              ),
            ],
          ),
        ),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.3, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: card,
    );
  }
}
