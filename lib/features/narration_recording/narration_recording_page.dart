import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/narration/clips/narration_clip_providers.dart';
import 'package:miko_hero/features/narration_recording/narration_recording_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/empty_state.dart';
import 'package:miko_hero/shared/screen_layout.dart';

/// Parent-only page where each story page is read aloud and recorded.
///
/// Recordings stay on this device. The route is wrapped in the parent gate, so
/// the microphone is never reachable from the child's side of the app.
class NarrationRecordingPage extends ConsumerWidget {
  /// Creates the recording page for one story identity.
  const NarrationRecordingPage({required this.storyId, super.key});

  /// Story whose pages are recorded.
  final String storyId;

  @override
  /// Resolves the current story so a deleted one cannot be recorded.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) {
        final story = snapshot.storyById(storyId);
        if (story == null) {
          return ScreenLayout(
            child: EmptyState(
              icon: AppIcons.error,
              title: AppLocalizations.of(context).somethingWentWrong,
            ),
          );
        }
        return _Recorder(story: story);
      },
    );
  }
}

class _Recorder extends ConsumerStatefulWidget {
  const _Recorder({required this.story});

  final StoryBook story;

  @override
  ConsumerState<_Recorder> createState() => _RecorderState();
}

class _RecorderState extends ConsumerState<_Recorder>
    with WidgetsBindingObserver {
  late final NarrationRecordingController _controller;
  String _loadedTexts = '';

  @override
  void initState() {
    super.initState();
    _controller =
        NarrationRecordingController(
          storyId: widget.story.id,
          recorder: ref.read(clipRecorderFactoryProvider)(),
          player: ref.read(clipPlayerFactoryProvider)(),
          store: ref.read(narrationClipStoreProvider),
        )..addListener(() {
          if (mounted) setState(() {});
        });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        // A hidden tab or a locked phone must never keep the microphone open.
        _controller.releaseMicrophone();
      case AppLifecycleState.inactive:
      case AppLifecycleState.resumed:
        // A browser is inactive as soon as its window loses focus, which
        // answering its own microphone prompt can do.
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final pages = widget.story.content.pages;
    final texts = pages.map((page) => page.text).toList(growable: false);
    final joined = texts.join('\u0000');
    if (joined != _loadedTexts) {
      _loadedTexts = joined;
      _controller.load(texts);
    }
    final problem = _controller.problem;
    return ScreenLayout(
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeading(
            title: text.narrationRecordTitle,
            subtitle: text.narrationRecordIntro,
          ),
          const SizedBox(height: 8),
          Text(text.narrationRecordedCount(_controller.currentCount)),
          if (!_controller.isSupported) ...<Widget>[
            const SizedBox(height: 12),
            _Notice(message: text.narrationRecordUnsupported),
          ],
          if (problem != null) ...<Widget>[
            const SizedBox(height: 12),
            _Notice(message: _problemText(text, problem)),
          ],
          const SizedBox(height: 16),
          for (var index = 0; index < pages.length; index++)
            _PageCard(
              number: pages[index].number,
              pageText: pages[index].text,
              direction:
                  widget
                      .story
                      .content
                      .request
                      .presentation
                      .language
                      .usesLatinScript
                  ? TextDirection.ltr
                  : TextDirection.rtl,
              index: index,
              controller: _controller,
            ),
        ],
      ),
    );
  }

  String _problemText(
    AppLocalizations text,
    NarrationRecordingProblem problem,
  ) {
    return switch (problem) {
      NarrationRecordingProblem.denied => text.narrationRecordDenied,
      NarrationRecordingProblem.noMicrophone => text.narrationRecordNoMic,
      NarrationRecordingProblem.unsupported => text.narrationRecordUnsupported,
      NarrationRecordingProblem.interrupted => text.narrationRecordInterrupted,
      NarrationRecordingProblem.failed => text.narrationRecordFailed,
      NarrationRecordingProblem.saveFailed => text.narrationRecordSaveFailed,
    };
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Icon(AppIcons.error, color: scheme.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One story page with its recording status and the buttons that change it.
class _PageCard extends StatelessWidget {
  const _PageCard({
    required this.number,
    required this.pageText,
    required this.direction,
    required this.index,
    required this.controller,
  });

  final int number;
  final String pageText;

  /// Reading direction of the story, whatever the interface speaks.
  final TextDirection direction;
  final int index;
  final NarrationRecordingController controller;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final recording = controller.recordingPage == index;
    final take = controller.take;
    final reviewing = take != null && take.pageIndex == index;
    final busyElsewhere =
        (controller.recordingPage != null && !recording) ||
        (take != null && !reviewing);
    final status = recording
        ? text.narrationRecordingNow(controller.elapsed.inSeconds)
        : reviewing
        ? text.narrationRecordReview
        : controller.isOutdated(index)
        ? text.narrationRecordOutdated
        : controller.hasRecording(index)
        ? text.narrationRecordSaved
        : text.narrationRecordNone;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              text.reviewPageNumber(number),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: Text(
                pageText,
                textDirection: direction,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 10),
            Semantics(liveRegion: true, child: Text(status)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                if (recording)
                  FilledButton.icon(
                    onPressed: controller.stopRecording,
                    icon: const Icon(AppIcons.narrationStop),
                    label: Text(text.narrationRecordStop),
                  )
                else if (reviewing) ...<Widget>[
                  FilledButton.icon(
                    onPressed: controller.keepTake,
                    icon: const Icon(AppIcons.activeHero),
                    label: Text(text.narrationRecordKeep),
                  ),
                  OutlinedButton.icon(
                    onPressed: controller.toggleTake,
                    icon: Icon(
                      controller.playingTake
                          ? AppIcons.narrationStop
                          : AppIcons.narrationPlay,
                    ),
                    label: Text(text.narrationRecordListen),
                  ),
                  OutlinedButton.icon(
                    onPressed: controller.discardTake,
                    icon: const Icon(AppIcons.refresh),
                    label: Text(text.narrationRecordRetry),
                  ),
                ] else ...<Widget>[
                  FilledButton.icon(
                    onPressed: busyElsewhere || !controller.isSupported
                        ? null
                        : () => controller.startRecording(index),
                    icon: const Icon(AppIcons.recordNarration),
                    label: Text(
                      controller.hasRecording(index)
                          ? text.narrationRecordReplace
                          : text.narrationRecordStart,
                    ),
                  ),
                  if (controller.hasRecording(index)) ...<Widget>[
                    if (!controller.isOutdated(index))
                      OutlinedButton.icon(
                        onPressed: busyElsewhere
                            ? null
                            : () => controller.toggleSaved(index),
                        icon: Icon(
                          controller.playingPage == index
                              ? AppIcons.narrationStop
                              : AppIcons.narrationPlay,
                        ),
                        label: Text(text.narrationRecordListen),
                      ),
                    OutlinedButton.icon(
                      onPressed: busyElsewhere
                          ? null
                          : () => controller.delete(index),
                      icon: const Icon(AppIcons.delete),
                      label: Text(text.narrationRecordDelete),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
