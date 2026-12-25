import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_reading_settings.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_revision.dart';
import 'package:miko_hero/features/reader/reader_lesson_card.dart';
import 'package:miko_hero/features/review/story_pictures_sheet.dart';
import 'package:miko_hero/features/review/story_rewrite_sheet.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/empty_state.dart';
import 'package:miko_hero/shared/reading_text_style.dart';
import 'package:miko_hero/shared/screen_layout.dart';
import 'package:miko_hero/shared/story_card.dart';

/// Parent-only queue of generated stories waiting for approval.
class StoryReviewQueuePage extends ConsumerWidget {
  /// Creates the routed draft-review queue.
  const StoryReviewQueuePage({super.key});

  @override
  /// Rebuilds as drafts are approved or permanently deleted.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) => _ReviewQueue(drafts: snapshot.draftStories),
    );
  }
}

/// Loaded draft queue independent from asynchronous persistence state.
class _ReviewQueue extends StatelessWidget {
  /// Creates a queue from newest-first draft stories.
  const _ReviewQueue({required this.drafts});

  final List<StoryBook> drafts;

  @override
  /// Shows a clear empty state or adaptive draft preview cards.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return ScreenLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SectionHeading(
            title: text.reviewStoriesTitle,
            subtitle: text.reviewStoriesBody,
          ),
          const SizedBox(height: 22),
          if (drafts.isEmpty)
            _NoDrafts(text: text)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = isWideReaderWidth(constraints.maxWidth)
                    ? (constraints.maxWidth - 16) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: drafts
                      .map((story) {
                        return SizedBox(
                          width: width,
                          child: StoryCard(
                            story: story,
                            actions: StoryCardActions(
                              open: () => context.go('/review/${story.id}'),
                            ),
                          ),
                        );
                      })
                      .toList(growable: false),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Parent-only full text review and approval surface for one draft.
class StoryReviewPage extends ConsumerWidget {
  /// Creates a review route for one locally stored story identity.
  const StoryReviewPage({required this.storyId, super.key});

  /// Draft identity resolved from current application state.
  final String storyId;

  @override
  /// Resolves the current book so approval updates cannot use stale payloads.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) {
        final story = _draftFrom(snapshot);
        return story == null
            ? const MissingDraft()
            : _ReviewContent(
                story: story,
                profile: snapshot.profileById(story.content.request.profileId),
              );
      },
    );
  }

  /// Finds only unapproved content, treating approved or removed IDs as absent.
  StoryBook? _draftFrom(AppState state) {
    for (final story in state.draftStories) {
      if (story.id == storyId) return story;
    }
    return null;
  }
}

/// Review details and commands for one current draft snapshot.
class _ReviewContent extends ConsumerStatefulWidget {
  /// Creates review content for one generated draft and its hero's profile.
  const _ReviewContent({required this.story, required this.profile});

  final StoryBook story;

  /// Child the draft belongs to, whose reading comfort the preview mirrors.
  final ChildProfile? profile;

  @override
  ConsumerState<_ReviewContent> createState() => _ReviewContentState();
}

class _ReviewContentState extends ConsumerState<_ReviewContent> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _title;
  TextEditingController? _lesson;
  TextEditingController? _question;
  List<TextEditingController> _pages = const <TextEditingController>[];
  bool _saving = false;

  StoryBook get story => widget.story;

  bool get _editing => _title != null;

  @override
  void dispose() {
    _disposeEditors();
    super.dispose();
  }

  void _disposeEditors() {
    _title?.dispose();
    _lesson?.dispose();
    _question?.dispose();
    for (final controller in _pages) {
      controller.dispose();
    }
    _title = null;
    _lesson = null;
    _question = null;
    _pages = const <TextEditingController>[];
  }

  /// Opens a field for the title, every page and the lesson, as they stand now.
  void _startEditing() {
    setState(() {
      _title = TextEditingController(text: story.content.title);
      _lesson = TextEditingController(text: story.content.lesson?.text);
      _question = TextEditingController(text: story.content.lesson?.question);
      _pages = story.content.pages
          .map((page) => TextEditingController(text: page.text))
          .toList(growable: false);
    });
  }

  /// Closes the fields and drops whatever was typed.
  void _stopEditing() => setState(_disposeEditors);

  @override
  /// Shows request context, every page, and explicit approval or deletion.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final language = story.content.request.presentation.language;
    final readingSettings =
        widget.profile?.readingSettings ?? const ChildReadingSettings();
    final lesson = story.content.lesson;
    final flagged = story.content.pages
        .where((page) => page.pictureMayNotFit)
        .length;
    return ScreenLayout(
      maxWidth: 860,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SectionHeading(
              title: text.reviewStoryTitle,
              subtitle: text.reviewStoryBody,
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: StoryCover(story: story, height: 240),
            ),
            const SizedBox(height: 20),
            _RequestSummary(story: story),
            const SizedBox(height: 12),
            if (_editing)
              _EditTitle(controller: _title!, language: language)
            else
              _DraftTools(
                hasVersions: story.revisions.isNotEmpty,
                onEdit: _startEditing,
                onPreview: () => context.go('/review/${story.id}/preview'),
                onVersions: _showVersions,
                onRewrite: cloudBooks
                    ? () => showStoryRewrite(context, ref, story.id)
                    : null,
              ),
            if (flagged > 0) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Icon(AppIcons.pictureMayNotFit),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text.reviewPicturesMayNotFit(flagged),
                      key: const ValueKey<String>('pictures-may-not-fit'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            for (var index = 0; index < story.content.pages.length; index++)
              _editing
                  ? _EditPage(
                      number: story.content.pages[index].number,
                      controller: _pages[index],
                      language: language,
                      readingSettings: readingSettings,
                    )
                  : _ReviewPage(
                      page: story.content.pages[index],
                      readingSettings: readingSettings,
                      language: language,
                    ),
            if (_editing)
              _EditLesson(
                lesson: _lesson!,
                question: _question!,
                language: language,
              )
            else if (lesson != null)
              Directionality(
                textDirection: _directionOf(language),
                child: ReaderLessonCard(
                  key: const ValueKey<String>('review-lesson'),
                  lesson: lesson,
                  language: language,
                  style: readingProseStyle(
                    context,
                    settings: readingSettings,
                    language: language,
                  ),
                  bedtime: false,
                ),
              ),
            const SizedBox(height: 16),
            if (_editing)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton(
                    key: const ValueKey<String>('review-save-edit'),
                    onPressed: _saving ? null : _saveEdit,
                    child: Text(text.reviewSaveChanges),
                  ),
                  OutlinedButton(
                    key: const ValueKey<String>('review-discard-edit'),
                    onPressed: _saving ? null : _stopEditing,
                    child: Text(text.reviewDiscardChanges),
                  ),
                ],
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => _approve(context),
                    icon: const Icon(AppIcons.approveStory),
                    label: Text(text.approveStory),
                  ),
                  if (cloudBooks && BridgeStoryProvenance.isCloud(story))
                    OutlinedButton.icon(
                      key: const ValueKey<String>('review-pictures'),
                      onPressed: () =>
                          showStoryPictures(context, ref, story.id),
                      icon: const Icon(AppIcons.illustrate),
                      label: Text(text.picturesTitle),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _delete(context),
                    icon: const Icon(AppIcons.delete),
                    label: Text(text.deleteDraft),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// Saves the typed title, pages and lesson; a failed write keeps the fields open.
  Future<void> _saveEdit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final text = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(storyControllerProvider)
          .saveDraftEdit(
            story.id,
            title: _title!.text,
            pageTexts: _pages
                .map((controller) => controller.text)
                .toList(growable: false),
            lesson: StoryLesson.typed(
              text: _lesson!.text,
              question: _question!.text,
            ),
          );
      if (!mounted) return;
      setState(_disposeEditors);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text.reviewChangesSaved)));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Lists earlier versions, each one previewable and restorable.
  Future<void> _showVersions() async {
    final choice = await showModalBottomSheet<_VersionChoice>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _VersionsSheet(revisions: story.revisions),
    );
    if (choice == null || !mounted) return;
    if (choice.restore) {
      await _restore(choice.index);
    } else {
      context.go('/review/${story.id}/preview?revision=${choice.index}');
    }
  }

  /// Puts an earlier version back as the draft's current one.
  Future<void> _restore(int index) async {
    final text = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(storyControllerProvider)
          .restoreDraftRevision(story.id, index);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text.reviewVersionRestored)));
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    }
  }

  /// Approves the current draft and opens its child-facing reader.
  Future<void> _approve(BuildContext context) async {
    final text = AppLocalizations.of(context);
    try {
      await ref.read(storyControllerProvider).approveStory(story.id);
      if (!context.mounted) return;
      // Replaces any still-queued creation snackbar so the approval message
      // never waits behind it and overstays on the reader controls.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text.storyApproved)));
      context.go('/story/${story.id}');
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    }
  }

  /// Confirms permanent draft removal before changing local storage.
  Future<void> _delete(BuildContext context) async {
    final text = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.deleteDraftTitle),
        content: Text(text.deleteDraftBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => context.pop(false),
            child: Text(text.cancel),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: Text(text.deleteDraft),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(storyControllerProvider).deleteStory(story.id);
      if (context.mounted) context.go('/review');
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    }
  }
}

/// What a parent can do with a draft besides deciding on it.
class _DraftTools extends StatelessWidget {
  const _DraftTools({
    required this.hasVersions,
    required this.onEdit,
    required this.onPreview,
    required this.onVersions,
    this.onRewrite,
  });

  final bool hasVersions;
  final VoidCallback onEdit;
  final VoidCallback onPreview;
  final VoidCallback onVersions;

  /// Opens the rewrite sheet; null where the cloud writer is not in use.
  final VoidCallback? onRewrite;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        OutlinedButton.icon(
          key: const ValueKey<String>('review-edit'),
          onPressed: onEdit,
          icon: const Icon(AppIcons.editStory),
          label: Text(text.reviewEdit),
        ),
        OutlinedButton.icon(
          key: const ValueKey<String>('review-preview'),
          onPressed: onPreview,
          icon: const Icon(AppIcons.previewStory),
          label: Text(text.reviewPreview),
        ),
        if (onRewrite != null)
          OutlinedButton.icon(
            key: const ValueKey<String>('review-rewrite'),
            onPressed: onRewrite,
            icon: const Icon(AppIcons.suggest),
            label: Text(text.rewriteButton),
          ),
        if (hasVersions)
          OutlinedButton.icon(
            key: const ValueKey<String>('review-versions'),
            onPressed: onVersions,
            icon: const Icon(AppIcons.versionHistory),
            label: Text(text.reviewVersions),
          ),
      ],
    );
  }
}

/// What a parent chose in the versions sheet.
class _VersionChoice {
  const _VersionChoice(this.index, {required this.restore});

  /// Position in the draft's revisions, newest first.
  final int index;

  /// Restore the version, rather than only previewing it.
  final bool restore;
}

/// Bottom sheet listing a draft's earlier versions.
class _VersionsSheet extends StatelessWidget {
  const _VersionsSheet({required this.revisions});

  final List<StoryRevision> revisions;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            text.reviewVersions,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (revisions.isEmpty) Text(text.reviewNoVersions),
          for (var index = 0; index < revisions.length; index++)
            Card(
              key: ValueKey<String>('review-version-$index'),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(revisions[index].title),
                    Text(
                      text.reviewVersionSaved(
                        '${material.formatShortDate(revisions[index].savedAt.toLocal())} '
                        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(revisions[index].savedAt.toLocal()))}',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(
                            context,
                          ).pop(_VersionChoice(index, restore: false)),
                          icon: const Icon(AppIcons.previewStory),
                          label: Text(text.reviewPreview),
                        ),
                        FilledButton.icon(
                          key: ValueKey<String>('review-restore-$index'),
                          onPressed: () => Navigator.of(
                            context,
                          ).pop(_VersionChoice(index, restore: true)),
                          icon: const Icon(AppIcons.restoreVersion),
                          label: Text(text.reviewRestore),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Text direction a story's own language is written in.
TextDirection _directionOf(AppLanguage language) =>
    language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr;

/// Validates a required, bounded text field.
String? Function(String?) _required(AppLocalizations text) {
  return (value) =>
      (value == null || value.trim().isEmpty) ? text.reviewFieldRequired : null;
}

/// The title field shown while a parent is editing.
class _EditTitle extends StatelessWidget {
  const _EditTitle({required this.controller, required this.language});

  final TextEditingController controller;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return TextFormField(
      key: const ValueKey<String>('review-edit-title'),
      controller: controller,
      textDirection: _directionOf(language),
      inputFormatters: <TextInputFormatter>[
        LengthLimitingTextInputFormatter(maximumStoryTitleLength),
      ],
      decoration: InputDecoration(labelText: text.reviewTitleLabel),
      validator: _required(text),
    );
  }
}

/// One page's prose field shown while a parent is editing.
class _EditPage extends StatelessWidget {
  const _EditPage({
    required this.number,
    required this.controller,
    required this.language,
    required this.readingSettings,
  });

  final int number;
  final TextEditingController controller;
  final AppLanguage language;
  final ChildReadingSettings readingSettings;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: ValueKey<String>('review-edit-page-$number'),
        controller: controller,
        textDirection: _directionOf(language),
        minLines: 3,
        maxLines: null,
        inputFormatters: <TextInputFormatter>[
          LengthLimitingTextInputFormatter(maximumStoryPageTextLength),
        ],
        style: readingProseStyle(
          context,
          settings: readingSettings,
          language: language,
        ),
        decoration: InputDecoration(labelText: text.reviewPageNumber(number)),
        validator: _required(text),
      ),
    );
  }
}

/// The two optional fields for what the child sees after the last page.
class _EditLesson extends StatelessWidget {
  const _EditLesson({
    required this.lesson,
    required this.question,
    required this.language,
  });

  final TextEditingController lesson;
  final TextEditingController question;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    Widget field(
      String key,
      TextEditingController controller,
      int most,
      InputDecoration decoration,
    ) => TextFormField(
      key: ValueKey<String>(key),
      controller: controller,
      textDirection: _directionOf(language),
      minLines: 1,
      maxLines: null,
      inputFormatters: <TextInputFormatter>[
        LengthLimitingTextInputFormatter(most),
      ],
      decoration: decoration,
    );
    return Column(
      spacing: 12,
      children: <Widget>[
        field(
          'review-edit-lesson',
          lesson,
          StoryLesson.maximumTextLength,
          InputDecoration(
            labelText: text.reviewLessonLabel,
            helperText: text.reviewLessonHelper,
            helperMaxLines: 3,
          ),
        ),
        field(
          'review-edit-question',
          question,
          StoryLesson.maximumQuestionLength,
          InputDecoration(labelText: text.reviewQuestionLabel),
        ),
      ],
    );
  }
}

/// Read-only parent prompt context shown above generated pages.
class _RequestSummary extends StatelessWidget {
  /// Creates a summary from one complete generated book.
  const _RequestSummary({required this.story});

  final StoryBook story;

  @override
  /// Displays hero, theme, moral, and active safety count for review.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final request = story.content.request;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Fills the column, in line with the pages below it.
            const SizedBox(width: double.infinity),
            Text(
              story.content.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(text.reviewHero(request.heroName)),
            Text(text.reviewTheme(request.theme)),
            Text(text.reviewMoral(request.moral)),
            Text(
              text.safetyRulesValue(
                request.prompt.preferences.excludedTopics.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One complete generated page shown as readable text before approval.
class _ReviewPage extends StatelessWidget {
  /// Creates a review card from one ordered story page.
  const _ReviewPage({
    required this.page,
    required this.readingSettings,
    required this.language,
  });

  final StoryPage page;
  final ChildReadingSettings readingSettings;
  final AppLanguage language;

  @override
  /// Keeps long prose selectable and vertically scrollable with the screen.
  ///
  /// Shows the page in the child's saved size and font, so the parent reviews
  /// the text exactly as it will be read.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              text.reviewPageNumber(page.number),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SelectableText(
                page.text,
                key: const ValueKey<String>('review-page-text'),
                textDirection: _directionOf(language),
                style: readingProseStyle(
                  context,
                  settings: readingSettings,
                  language: language,
                ),
              ),
            ),
            if (page.pictureMayNotFit) ...<Widget>[
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  const Icon(AppIcons.pictureMayNotFit, size: 18),
                  const SizedBox(width: 6),
                  Expanded(child: Text(text.reviewPictureMayNotFit)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty review queue after every generated story has been decided.
class _NoDrafts extends StatelessWidget {
  /// Creates localized empty review guidance.
  const _NoDrafts({required this.text});

  final AppLocalizations text;

  @override
  /// Routes back to the child-facing library without inventing drafts.
  Widget build(BuildContext context) {
    return EmptyState(
      icon: AppIcons.factCheck,
      title: text.noDrafts,
      action: FilledButton.tonal(
        onPressed: () => context.go('/library'),
        child: Text(text.library),
      ),
    );
  }
}

/// Recovery view for a removed, approved, or unknown draft identity.
class MissingDraft extends StatelessWidget {
  /// Creates the safe missing-draft destination.
  const MissingDraft({super.key});

  @override
  /// Returns to the current review queue without exposing route details.
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.tonal(
        onPressed: () => context.go('/review'),
        child: Text(AppLocalizations.of(context).reviewStoriesTitle),
      ),
    );
  }
}
