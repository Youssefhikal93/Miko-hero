import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_reading_settings.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/reader/reader_spread.dart';
import 'package:miko_hero/features/review/story_review_page.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';

/// Parent-only preview of a draft in the reader's own page layout.
///
/// Every page is drawn by the reader's [ReaderSpread], so what the parent sees
/// is what the child will see once the story is approved. A preview is not a
/// reading: this page never touches a bookmark, a finished story, or a trophy,
/// and it resolves only drafts, so a child's shelf and Home are unaffected
/// whichever version is on screen.
class StoryPreviewPage extends ConsumerWidget {
  /// Creates a preview of draft [storyId], or of one of its earlier versions
  /// when [revisionIndex] (newest first) is given.
  const StoryPreviewPage({
    required this.storyId,
    this.revisionIndex,
    super.key,
  });

  /// Draft identity resolved from current application state.
  final String storyId;

  /// Earlier version to show instead of the current one, if any.
  final int? revisionIndex;

  @override
  /// Resolves the draft afresh so an approved or deleted one is not previewed.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) {
        final story = _shown(snapshot);
        if (story == null) return const MissingDraft();
        return _Preview(
          story: story,
          readingSettings:
              snapshot
                  .profileById(story.content.request.profileId)
                  ?.readingSettings ??
              const ChildReadingSettings(),
          profile: snapshot.profileById(story.content.request.profileId),
          onClose: () => context.go('/review/$storyId'),
        );
      },
    );
  }

  /// The draft, or the requested earlier version of it, or null when absent.
  StoryBook? _shown(AppState state) {
    for (final draft in state.draftStories) {
      if (draft.id != storyId) continue;
      final index = revisionIndex;
      if (index == null) return draft;
      return index >= 0 && index < draft.revisions.length
          ? draft.viewingRevision(index)
          : null;
    }
    return null;
  }
}

/// The reader-shaped page turner under a "preview only" notice.
class _Preview extends StatefulWidget {
  const _Preview({
    required this.story,
    required this.readingSettings,
    required this.profile,
    required this.onClose,
  });

  final StoryBook story;
  final ChildReadingSettings readingSettings;
  final ChildProfile? profile;
  final VoidCallback onClose;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Turns to [index] with the reader's own page-turn animation.
  void _turnTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
      return;
    }
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final pages = widget.story.content.pages;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: AppSurfaces.of(context).backdrop),
      child: Column(
        children: <Widget>[
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: <Widget>[
                  const Icon(AppIcons.previewStory),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text.reviewPreviewBanner,
                      key: const ValueKey<String>('preview-banner'),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('preview-close'),
                    onPressed: widget.onClose,
                    tooltip: text.close,
                    icon: const Icon(AppIcons.close),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => ReaderSpread(
                pageContext: ReaderPageContext(
                  story: widget.story,
                  page: pages[index],
                  profile: widget.profile,
                  readingSettings: widget.readingSettings,
                  bedtime: false,
                  highlightedSentence: null,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton.filledTonal(
                  key: const ValueKey<String>('preview-previous'),
                  onPressed: _index == 0 ? null : () => _turnTo(_index - 1),
                  tooltip: text.previousPage,
                  icon: const Icon(AppIcons.previousPage),
                ),
                Text(text.reviewPageNumber(_index + 1)),
                IconButton.filledTonal(
                  key: const ValueKey<String>('preview-next'),
                  onPressed: _index == pages.length - 1
                      ? null
                      : () => _turnTo(_index + 1),
                  tooltip: text.nextPage,
                  icon: const Icon(AppIcons.nextPage),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
