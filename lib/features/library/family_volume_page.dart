import 'package:flutter/material.dart';
import 'package:miko_hero/core/export/family_volume_service.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/library/family_volume_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// Lets a parent choose approved books, order them, and name the family book.
///
/// Only [candidates] — approved books, any child — are offered, so a draft can
/// never be chosen. Pops a [FamilyVolumeRequest], or null when the parent
/// leaves. The choices live in this page only and are never stored.
class FamilyVolumePage extends StatefulWidget {
  /// Creates the chooser over [candidates], with [defaultTitle] prefilled.
  const FamilyVolumePage({
    required this.candidates,
    required this.defaultTitle,
    super.key,
  });

  /// Approved books that may be added.
  final List<StoryBook> candidates;

  /// The localized title the field starts with.
  final String defaultTitle;

  @override
  State<FamilyVolumePage> createState() => _FamilyVolumePageState();
}

class _FamilyVolumePageState extends State<FamilyVolumePage> {
  final List<StoryBook> _chosen = <StoryBook>[];
  late final TextEditingController _title = TextEditingController(
    text: widget.defaultTitle,
  );
  final TextEditingController _dedication = TextEditingController();
  bool _photos = false;

  @override
  void dispose() {
    _title.dispose();
    _dedication.dispose();
    super.dispose();
  }

  int get _storyPages =>
      _chosen.fold<int>(0, (sum, story) => sum + story.content.pages.length);

  bool get _tooLong => _storyPages > maxVolumeStoryPages;

  bool get _full => _chosen.length >= maxVolumeBooks;

  void _move(int index, int by) {
    setState(() {
      final story = _chosen.removeAt(index);
      _chosen.insert(index + by, story);
    });
  }

  void _make() {
    Navigator.of(context).pop(
      FamilyVolumeRequest(
        stories: List<StoryBook>.unmodifiable(_chosen),
        options: FamilyVolumeOptions(
          title: _title.text,
          dedication: _dedication.text,
          includeCoverPhotos: _photos,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final available = widget.candidates
        .where((story) => !_chosen.any((c) => c.id == story.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: text.cancel,
          iconSize: 28,
          constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
          icon: const Icon(AppIcons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(text.familyBookDialogTitle),
      ),
      body: SafeArea(
        child: widget.candidates.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    text.familyBookNoBooks,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  Text(text.familyBookExplain),
                  const SizedBox(height: 16),
                  Text(
                    text.familyBookChosenHeading,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    text.familyBookChosenCount(_chosen.length),
                    key: const ValueKey<String>('family-book-count'),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  for (final (index, story) in _chosen.indexed)
                    _ChosenTile(
                      key: ValueKey<String>('chosen-${story.id}'),
                      story: story,
                      position: index + 1,
                      onUp: index == 0 ? null : () => _move(index, -1),
                      onDown: index == _chosen.length - 1
                          ? null
                          : () => _move(index, 1),
                      onRemove: () => setState(() => _chosen.remove(story)),
                    ),
                  if (_tooLong)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        text.familyBookTooLong(maxVolumeStoryPages),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    text.familyBookAvailableHeading,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    text.familyBookLimit(maxVolumeBooks),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  for (final story in available)
                    _BookTile(
                      key: ValueKey<String>('available-${story.id}'),
                      story: story,
                      actions: <Widget>[
                        _tool(
                          text.familyBookAdd,
                          AppIcons.addBook,
                          _full
                              ? null
                              : () => setState(() => _chosen.add(story)),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey<String>('family-book-title'),
                    controller: _title,
                    maxLength: maxVolumeTitleLength,
                    decoration: InputDecoration(
                      labelText: text.familyBookTitleLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey<String>('family-book-dedication'),
                    controller: _dedication,
                    maxLength: maxDedicationLength,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: text.familyBookDedicationLabel,
                    ),
                  ),
                  SwitchListTile(
                    key: const ValueKey<String>('family-book-photos'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(text.familyBookPhotos),
                    subtitle: Text(text.exportPdfPhotoNotice),
                    value: _photos,
                    onChanged: (value) => setState(() => _photos = value),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const ValueKey<String>('family-book-make'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(56, 56),
                    ),
                    onPressed: _chosen.isEmpty || _tooLong ? null : _make,
                    icon: const Icon(AppIcons.stories),
                    label: Text(text.familyBookMake),
                  ),
                ],
              ),
      ),
    );
  }
}

Widget _tool(String tooltip, IconData icon, VoidCallback? onPressed) {
  return IconButton(
    tooltip: tooltip,
    iconSize: 28,
    constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
    icon: Icon(icon),
    onPressed: onPressed,
  );
}

/// One book with the title, its hero, and the buttons that act on it.
class _BookTile extends StatelessWidget {
  const _BookTile({
    required this.story,
    required this.actions,
    this.position,
    super.key,
  });

  final StoryBook story;

  /// Place in the volume, when the book has been chosen.
  final int? position;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              position == null
                  ? story.content.title
                  : '$position. ${story.content.title}',
              style: theme.textTheme.titleSmall,
            ),
            Text(
              story.content.request.heroName,
              style: theme.textTheme.bodySmall,
            ),
            Wrap(children: actions),
          ],
        ),
      ),
    );
  }
}

/// A chosen book, numbered, with move and remove buttons.
class _ChosenTile extends StatelessWidget {
  const _ChosenTile({
    required this.story,
    required this.position,
    required this.onUp,
    required this.onDown,
    required this.onRemove,
    super.key,
  });

  final StoryBook story;
  final int position;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return _BookTile(
      story: story,
      position: position,
      actions: <Widget>[
        _tool(text.familyBookMoveUp, AppIcons.dropdownOpen, onUp),
        _tool(text.familyBookMoveDown, AppIcons.dropdownClosed, onDown),
        _tool(text.familyBookRemove, AppIcons.close, onRemove),
      ],
    );
  }
}
