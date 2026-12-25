import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/new_story_allowance.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series_index.dart';
import 'package:miko_hero/features/library/family_volume_flow.dart';
import 'package:miko_hero/features/library/shelf_view.dart';
import 'package:miko_hero/features/library/story_collections_dialog.dart';
import 'package:miko_hero/features/library/story_delete_actions.dart';
import 'package:miko_hero/features/library/story_illustrate_actions.dart';
import 'package:miko_hero/features/library/story_series_actions.dart';
import 'package:miko_hero/features/library/story_share_actions.dart';
import 'package:miko_hero/features/review/story_pictures_sheet.dart';
import 'package:miko_hero/features/review/story_translation_sheet.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/accent_choice_chip.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_language_dropdown.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/child_picker.dart';
import 'package:miko_hero/shared/duo_icon.dart';
import 'package:miko_hero/shared/empty_state.dart';
import 'package:miko_hero/shared/new_story_button.dart';
import 'package:miko_hero/shared/parent_gated_action.dart';
import 'package:miko_hero/shared/screen_layout.dart';
import 'package:miko_hero/shared/story_card.dart';

/// Query parameter naming the child whose shelf the library opens on.
const String libraryChildQueryParameter = 'child';

/// Route that opens the shelf already showing the books of [profileId].
String libraryRouteForChild(String profileId) {
  return Uri(
    path: '/library',
    queryParameters: <String, String>{libraryChildQueryParameter: profileId},
  ).toString();
}

/// The shelf: every approved book, one child at a time.
class StoryLibraryPage extends ConsumerWidget {
  /// Creates the routed library destination.
  const StoryLibraryPage({this.profileId, super.key});

  /// Child the route asked for, absent when the shelf was opened plainly.
  final String? profileId;

  @override
  /// Rebuilds immediately after local generation or deletion changes a shelf.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) =>
          _Shelf(state: snapshot, requestedProfileId: profileId),
    );
  }
}

/// Loaded shelf content independent from persistence state plumbing.
class _Shelf extends ConsumerStatefulWidget {
  /// Creates the shelf from one immutable application snapshot.
  const _Shelf({required this.state, required this.requestedProfileId});

  final AppState state;
  final String? requestedProfileId;

  @override
  /// Keeps the chosen child, filter, and search across library rebuilds.
  ConsumerState<_Shelf> createState() => _ShelfState();
}

/// Which child, which filter, which title search, and which language sections
/// the shelf is showing.
///
/// All of it is view state only: nothing here is persisted, and none of it
/// survives leaving the destination, exactly as the tab selection it replaces.
class _ShelfState extends ConsumerState<_Shelf> {
  final TextEditingController _searchController = TextEditingController();
  String? _tappedProfileId;
  ShelfFilter _filter = const AllStories();
  String _query = '';
  bool _searching = false;
  final Set<AppLanguage> _opened = <AppLanguage>{};

  @override
  /// Discards the search text with the screen.
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  /// Composes the header, the chip row, and the mosaic beneath them.
  ///
  /// Every question about what to show is answered once by [ShelfView.resolve];
  /// this method only lays the answer out.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final view = ShelfView.resolve(
      profiles: widget.state.profiles,
      stories: widget.state.stories,
      filter: _filter,
      query: _query,
      requestedProfileId: widget.requestedProfileId,
      activeProfileId: widget.state.activeProfileId,
      tappedProfileId: _tappedProfileId,
    );
    final profile = view.profile;
    final Widget body;
    if (profile == null || !view.hasBooks) {
      body = _EmptyShelf(
        text: text,
        allowance: newStoryAllowance(widget.state, profile?.id),
      );
    } else if (view.stories.isEmpty) {
      body = _NoMatchingStories(isSearching: _query.trim().isNotEmpty);
    } else {
      body = const SizedBox.shrink();
    }
    final showBooks = profile != null && view.stories.isNotEmpty;
    return ScreenLayout.slivers(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _ShelfHeader(
                state: widget.state,
                controller: _searchController,
                searching: _searching,
                onSearchToggled: _toggleSearch,
                onQueryChanged: (query) => setState(() => _query = query),
              ),
              const SizedBox(height: 16),
              if (profile != null) ...<Widget>[
                _FilterChips(
                  picker: ChildPicker(
                    profiles: widget.state.profiles,
                    selected: profile,
                    onSelected: (profileId) =>
                        setState(() => _tappedProfileId = profileId),
                  ),
                  accent: AppTheme.accentOf(profile),
                  collections: view.collections,
                  selectedFilter: view.filter,
                  storyCount: view.matchingCount,
                  onSelected: (filter) => setState(() => _filter = filter),
                ),
                const SizedBox(height: 18),
              ],
              if (!showBooks) body,
            ],
          ),
        ),
        if (showBooks && view.languages.isEmpty)
          _ShelfMosaic(stories: view.stories, compact: view.isLarge),
        if (showBooks)
          for (final (index, group) in view.languages.indexed)
            SliverPadding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : 22),
              sliver: _LanguageSection(
                group: group,
                compact: view.isLarge,
                open: _opened.contains(group.language),
                onToggled: () => _toggleLanguage(group.language),
              ),
            ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 24),
            child: _ShelfLocation(),
          ),
        ),
      ],
    );
  }

  /// Shows every book of one language, or only its first row again.
  void _toggleLanguage(AppLanguage language) {
    setState(() {
      if (!_opened.remove(language)) _opened.add(language);
    });
  }

  /// Opens the title search, or closes it and brings every book back.
  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (_searching) return;
      _searchController.clear();
      _query = '';
    });
  }
}

/// Shelf name, the search a tap opens, and the drafts a parent has waiting.
///
/// Kept to one line on purpose, so the first thing a child sees on this page
/// is a book.
class _ShelfHeader extends ConsumerWidget {
  /// Creates the header around the shared title search field.
  const _ShelfHeader({
    required this.state,
    required this.controller,
    required this.searching,
    required this.onSearchToggled,
    required this.onQueryChanged,
  });

  final AppState state;
  final TextEditingController controller;
  final bool searching;
  final VoidCallback onSearchToggled;
  final ValueChanged<String> onQueryChanged;

  @override
  /// Prints the review action only while there is something to review.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final draftCount = state.draftStories.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const DuoIcon(AppDuoIcon.library, size: 48),
            const SizedBox(width: 12),
            Expanded(child: SectionHeading(title: text.libraryTitle)),
            if (state.approvedStories.isNotEmpty) ...<Widget>[
              // Parent-only: the PIN is asked before anything is chosen.
              IconButton.filledTonal(
                key: const ValueKey<String>('family-book-action'),
                onPressed: () => startFamilyVolume(context, ref),
                tooltip: text.familyBookAction,
                iconSize: 26,
                icon: const Icon(AppIcons.stories),
              ),
              const SizedBox(width: 8),
            ],
            IconButton.filledTonal(
              key: const ValueKey<String>('shelf-search-toggle'),
              onPressed: onSearchToggled,
              isSelected: searching,
              tooltip: searching ? text.close : text.searchStoryTitles,
              iconSize: 26,
              icon: Icon(searching ? AppIcons.close : AppIcons.search),
            ),
          ],
        ),
        if (searching) ...<Widget>[
          const SizedBox(height: 14),
          _TitleSearchField(
            controller: controller,
            onQueryChanged: onQueryChanged,
          ),
        ],
        if (draftCount > 0) ...<Widget>[
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: () => context.go('/review'),
            icon: const Icon(AppIcons.factCheck),
            label: Text(text.reviewDraftCount(draftCount)),
          ),
        ],
      ],
    );
  }
}

/// Says where these books actually are, quietly, beneath them.
///
/// A device is only kept in step with the PC while it is both set to Local AI
/// and paired, which is exactly what the automatic synchronization asks for,
/// so the sentence never promises a copy the PC would not send.
class _ShelfLocation extends ConsumerWidget {
  /// Creates the note under the shelf.
  const _ShelfLocation();

  @override
  /// Reads the connection this device has right now.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final connection = ref.watch(aiConnectionControllerProvider).value;
    final synced =
        connection != null && connection.usesLocalAi && connection.isPaired;
    return Text(
      synced ? text.libraryStoredWithPc : text.librarySubtitle,
      style: AppTheme.caption,
    );
  }
}

/// Search field that narrows the visible shelf to matching book titles.
class _TitleSearchField extends StatelessWidget {
  /// Creates the field over the search text the shelf already holds.
  const _TitleSearchField({
    required this.controller,
    required this.onQueryChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onQueryChanged;

  @override
  /// Offers a clear control only while there is something to clear.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return TextField(
      key: const ValueKey<String>('shelf-search'),
      controller: controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onChanged: onQueryChanged,
      decoration: InputDecoration(
        labelText: text.searchStoryTitles,
        prefixIcon: const Icon(AppIcons.search),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: text.clearStorySearch,
                icon: const Icon(AppIcons.close),
                onPressed: () {
                  controller.clear();
                  onQueryChanged('');
                },
              ),
      ),
    );
  }
}

/// Whose shelf it is, then All, favorites, and one chip per collection on it.
class _FilterChips extends StatelessWidget {
  /// Creates the filter row for one child's shelf.
  const _FilterChips({
    required this.picker,
    required this.accent,
    required this.collections,
    required this.selectedFilter,
    required this.storyCount,
    required this.onSelected,
  });

  /// The child picker that opens the row.
  final Widget picker;
  final Color accent;
  final List<String> collections;
  final ShelfFilter selectedFilter;
  final int storyCount;
  final ValueChanged<ShelfFilter> onSelected;

  @override
  /// Counts the books the All chip would show, search included.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        picker,
        _chip(
          filter: const AllStories(),
          label: text.allStoriesCount(storyCount),
        ),
        _chip(filter: const NotReadStories(), label: text.notReadStories),
        _chip(filter: const FinishedStories(), label: text.finishedStories),
        _chip(
          filter: const FavoriteStories(),
          label: text.favoriteStories,
          icon: AppIcons.notFavourite,
        ),
        for (final collection in collections)
          _chip(filter: StoriesInCollection(collection), label: collection),
      ],
    );
  }

  /// Builds one filter chip in the selected child's accent.
  Widget _chip({
    required ShelfFilter filter,
    required String label,
    IconData? icon,
  }) {
    final selected = filter == selectedFilter;
    return AccentChoiceChip(
      key: ValueKey<String>('shelf-filter-${_filterKey(filter)}'),
      selected: selected,
      onSelected: () => onSelected(filter),
      accent: accent,
      avatar: icon == null
          ? null
          : Icon(icon, size: 16, color: selected ? accent : AppTheme.muted),
      label: Text(label),
    );
  }
}

/// Stable widget key for one filter chip.
///
/// Deliberately a presentation detail rather than part of [ShelfFilter]: two
/// chips can only share a key when a collection is literally named `all`,
/// `favorites`, or `collection:something`, which costs a repaint and nothing
/// else, where the encoded filter value this replaced lost the difference
/// outright and showed the wrong books.
String _filterKey(ShelfFilter filter) {
  return switch (filter) {
    AllStories() => 'all',
    FavoriteStories() => 'favorites',
    NotReadStories() => 'not-read',
    FinishedStories() => 'finished',
    StoriesInCollection(:final name) => 'collection:$name',
  };
}

/// Columns the book at [index] covers on a shelf mosaic of [columns] columns.
///
/// The newest book takes the whole width and every other book is one cover in
/// the grid: two abreast on a phone, three in a desktop window. The count comes
/// from the mosaic itself, so the shelf never has to guess how wide it is.
int shelfTileSpan(int index, int columns) => index == 0 ? columns : 1;

/// Columns of a compact shelf of [width] logical pixels at [textScale].
///
/// Three on a phone and five on a computer; large type takes columns away
/// (never below two) so a title never has to be squeezed unreadable.
int compactShelfColumns(double width, double textScale) {
  final base = isDesktopWidth(width) ? 5 : 3;
  final fewer = textScale >= 1.8 ? 2 : (textScale >= 1.3 ? 1 : 0);
  return (base - fewer).clamp(2, base);
}

/// One language of a mixed shelf: its name over its books.
///
/// On a big shelf only the first row shows until "See all" is tapped, so every
/// language is in sight without scrolling past all the books of another.
class _LanguageSection extends StatelessWidget {
  /// Creates the section of [group].
  const _LanguageSection({
    required this.group,
    required this.compact,
    required this.open,
    required this.onToggled,
  });

  final ShelfLanguage group;

  /// Whether the shelf shows small covers.
  final bool compact;

  /// Whether every book shows, rather than the first row.
  final bool open;
  final VoidCallback onToggled;

  @override
  /// Offers "See all" only when there is more than one row.
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = compactShelfColumns(constraints.crossAxisExtent, scale);
        final folds = compact && group.stories.length > columns;
        return SliverMainAxisGroup(
          slivers: <Widget>[
            SliverToBoxAdapter(child: _header(context, folds: folds)),
            _ShelfMosaic(
              stories: folds && !open
                  ? group.stories.sublist(0, columns)
                  : group.stories,
              compact: compact,
              leadsLarge: false,
            ),
          ],
        );
      },
    );
  }

  /// Prints the badge, the language and how many books it has.
  Widget _header(BuildContext context, {required bool folds}) {
    final text = AppLocalizations.of(context);
    final name = appLanguageName(text, group.language);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: <Widget>[
            LanguageBadge(language: group.language),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  '$name (${group.stories.length})',
                  key: ValueKey<String>(
                    'shelf-language-${group.language.code}',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            if (folds)
              TextButton.icon(
                key: ValueKey<String>(
                  'shelf-language-toggle-${group.language.code}',
                ),
                onPressed: onToggled,
                iconAlignment: IconAlignment.end,
                icon: Icon(
                  open ? AppIcons.dropdownOpen : AppIcons.dropdownClosed,
                ),
                label: Text(open ? text.showLess : text.seeAll),
              ),
          ],
        ),
      ),
    );
  }
}

/// The visible books as covers.
///
/// A shelf of up to eight books keeps the roomy mosaic. A bigger one becomes a
/// lazily built grid of small covers: only the rows near the screen exist, and
/// a cover's picture is read only when its tile is built. Every tile carries
/// the overflow control, so no book loses favouriting, collections, sharing,
/// illustrating, or either kind of deletion.
class _ShelfMosaic extends ConsumerWidget {
  /// Creates the shelf body from stories already filtered and searched.
  const _ShelfMosaic({
    required this.stories,
    required this.compact,
    this.leadsLarge = true,
  });

  final List<StoryBook> stories;

  /// Whether the shelf is big enough for small covers.
  final bool compact;

  /// Whether the newest book of a roomy shelf takes the whole width. Not so
  /// under a language name, where every section starts alike.
  final bool leadsLarge;

  @override
  /// Picks the roomy mosaic or the lazy grid of small covers.
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(aiConnectionControllerProvider).value;
    final library = ref.watch(appControllerProvider).value;
    final series = StorySeriesIndex(library?.stories ?? stories);
    if (!compact) {
      return SliverToBoxAdapter(
        child: MosaicGrid.builder(
          tiles: (columns) => <MosaicTile>[
            for (var index = 0; index < stories.length; index++)
              MosaicTile(
                span: leadsLarge ? shelfTileSpan(index, columns) : 1,
                child: StoryCard(
                  story: stories[index],
                  variant: leadsLarge && index == 0
                      ? StoryCardVariant.large
                      : StoryCardVariant.small,
                  seriesVolume: _volumeLabel(series, stories[index]),
                  actions: _actionsFor(
                    context,
                    ref,
                    stories[index],
                    connection,
                    series,
                  ),
                ),
              ),
          ],
        ),
      );
    }
    const gap = 12.0;
    final scaler = MediaQuery.textScalerOf(context);
    final scale = scaler.scale(14) / 14;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final columns = compactShelfColumns(width, scale);
        final tileWidth = (width - (columns - 1) * gap) / columns;
        // Cover (3:4) plus two lines of title and their gap.
        final extent = tileWidth * 4 / 3 + 6 + scaler.scale(14) * 1.15 * 2 + 4;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            mainAxisExtent: extent,
          ),
          itemCount: stories.length,
          itemBuilder: (context, index) => StoryCard(
            key: ValueKey<String>('shelf-book-${stories[index].id}'),
            story: stories[index],
            variant: StoryCardVariant.compact,
            seriesVolume: _volumeLabel(series, stories[index]),
            actions: _actionsFor(
              context,
              ref,
              stories[index],
              connection,
              series,
            ),
          ),
        );
      },
    );
  }

  /// The "Book N" label of a book that belongs to a series, else null.
  int? _volumeLabel(StorySeriesIndex series, StoryBook story) =>
      series.isInSeries(story) ? StorySeriesIndex.volumeOf(story) : null;

  /// Hands the tile the same commands and the same parent gates as before.
  ///
  /// The picture-making action appears only on books the paired PC actually
  /// holds, so a demo story and an unpaired device simply never show it.
  StoryCardActions _actionsFor(
    BuildContext context,
    WidgetRef ref,
    StoryBook story,
    AiConnectionState? connection,
    StorySeriesIndex series,
  ) {
    final siblings = approvedSeriesBooks(series, story);
    return StoryCardActions(
      continueStory: () => continueStoryWithParentGate(context, ref, story),
      series: siblings.length > 1
          ? () => showStorySeriesSheet(context, siblings, story)
          : null,
      open: () => context.go('/story/${story.id}'),
      delete: () => deleteStoryWithParentGate(context, ref, story),
      favorite: () => _toggleFavorite(context, ref, story),
      collections: () => _manageCollections(context, ref, story),
      share: () => exportStoryFile(context, ref, story),
      translate: story.reviewStatus == StoryReviewStatus.approved
          ? () => showStoryTranslation(context, ref, story.id)
          : null,
      illustrate: cloudBooks && BridgeStoryProvenance.isCloud(story)
          ? () => showStoryPictures(context, ref, story.id)
          : canIllustrateStory(story, connection)
          ? () => illustrateStoryWithParentGate(context, ref, story)
          : null,
    );
  }
}

/// Toggles one favorite marker and reports a recoverable storage failure.
Future<void> _toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  StoryBook story,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final text = AppLocalizations.of(context);
  try {
    await ref.read(storyControllerProvider).toggleFavorite(story.id);
  } on Exception {
    reportActionOutcome(messenger, text.somethingWentWrong);
  }
}

/// Requires parent access before replacing one story's collection labels.
Future<void> _manageCollections(
  BuildContext context,
  WidgetRef ref,
  StoryBook story,
) {
  return runParentGatedAction<List<String>, void>(
    context,
    ref,
    confirm: (context) =>
        showStoryCollectionsDialog(context, story.collections),
    run: (context, collections) =>
        ref.read(storyControllerProvider).setCollections(story.id, collections),
    // The labels the parent just chose are back on the card already.
    report: (text, _) => null,
  );
}

/// Empty result for a search or a filter that no book on the shelf answers.
class _NoMatchingStories extends StatelessWidget {
  /// Creates the compact empty state for a shelf that does hold books.
  const _NoMatchingStories({required this.isSearching});

  /// Whether a title search, rather than a filter chip, emptied the shelf.
  final bool isSearching;

  @override
  /// Keeps a fruitless search distinct from a filter with nothing in it.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return EmptyState(
      icon: isSearching ? AppIcons.search : AppIcons.collection,
      title: isSearching ? text.noStoriesMatchSearch : text.noStoriesInFilter,
    );
  }
}

/// Empty profile shelf with a direct story-creation action.
class _EmptyShelf extends StatelessWidget {
  /// Creates the empty state from localized copy.
  const _EmptyShelf({required this.text, required this.allowance});

  final AppLocalizations text;

  /// Whether the shelf's child may start a story; at the limit the button
  /// leads to a book to read, or to the parent, instead.
  final NewStoryAllowance allowance;

  @override
  /// Makes the no-content state useful without inventing sample books.
  Widget build(BuildContext context) {
    return EmptyState(
      icon: AppIcons.stories,
      title: text.emptyLibraryTitle,
      body: text.emptyLibraryBody,
      action: FilledButton(
        onPressed: () => context.go(allowance.route),
        child: Text(
          newStoryActionLabel(
            text,
            allowance,
            allowedLabel: text.createFirstStory,
          ),
        ),
      ),
    );
  }
}
