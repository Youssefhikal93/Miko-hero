import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/home/home_glass.dart';
import 'package:miko_hero/features/home/home_hero_switcher.dart';
import 'package:miko_hero/features/home/home_tiles.dart';
import 'package:miko_hero/features/home/home_trophies.dart';
import 'package:miko_hero/features/home/home_view.dart';
import 'package:miko_hero/features/home/storybook_scene.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/new_story_button.dart';
import 'package:miko_hero/shared/screen_layout.dart';
import 'package:miko_hero/shared/story_card.dart';

/// The family's first screen: who is reading, what to read next, what is new.
class HomePage extends ConsumerWidget {
  /// Creates the routed home destination.
  const HomePage({super.key});

  @override
  /// Observes persisted state and delegates transient states to one boundary.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) => _HomeContent(state: snapshot),
    );
  }
}

/// Loaded home content kept independent from asynchronous state plumbing.
class _HomeContent extends StatelessWidget {
  /// Creates the dashboard from one immutable state snapshot.
  const _HomeContent({required this.state});

  final AppState state;

  @override
  /// Puts the profile prompt before everything else for a family with none.
  ///
  /// Everything below it is laid out from one [HomeView]: this widget decides
  /// nothing about which book, which line, or which shelf is Home's.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    if (state.profiles.isEmpty) {
      return const CastleBackdrop(
        centered: true,
        child: ScreenLayout(paintsBackdrop: false, child: _HeroWanted()),
      );
    }
    final view = HomeView.of(state, now: DateTime.now());
    final line = _line(text, view);
    return CastleBackdrop(
      child: ScreenLayout(
        paintsBackdrop: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = isWideReaderWidth(constraints.maxWidth);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _opening(
                  text,
                  view,
                  // The same width the castle behind the words goes by.
                  wide: isWideReaderWidth(MediaQuery.sizeOf(context).width),
                ),
                if (line != null) ...<Widget>[
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      line,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
                SizedBox(height: CastleBackdrop.clearing(constraints.maxWidth)),
                _tiles(view, wide: wide),
                ..._shelf(text, view),
                // Last, because it is the one thing here not meant for a child.
                if (view.draftCount > 0) ...<Widget>[
                  const SizedBox(height: 24),
                  HomeDraftsRow(draftCount: view.draftCount),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  /// Space between the new-story button and the book.
  static const double _gap = 14;

  /// Hello and the trophies: on one line when there is room, stacked on a
  /// phone.
  Widget _opening(AppLocalizations text, HomeView view, {required bool wide}) {
    final activeProfile = view.activeProfile;
    final greeting = HomeHeroHeader(
      profiles: state.profiles,
      activeProfile: activeProfile,
      greeting: _greeting(text, view),
    );
    if (activeProfile == null) return greeting;
    final trophies = HomeTrophies(profile: activeProfile, wide: wide);
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[greeting, const SizedBox(height: 4), trophies],
      );
    }
    return Row(
      children: <Widget>[
        Flexible(child: greeting),
        const SizedBox(width: 20),
        trophies,
      ],
    );
  }

  /// The way to a new story, then the book waiting to be finished.
  ///
  /// The new-story action is one flat button of its own, never one of the
  /// book cards, and it sits above the book on every width. The book takes the
  /// full width, with its cover beside the words when the page is wide.
  Widget _tiles(HomeView view, {required bool wide}) {
    final story = view.keepReading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            // On a wide page the castle gate stays in view beside it.
            constraints: BoxConstraints(maxWidth: wide ? 420 : double.infinity),
            child: NewStoryButton(allowance: view.newStory),
          ),
        ),
        if (story != null) ...<Widget>[
          const SizedBox(height: _gap),
          HomeKeepReadingTile(story: story, wide: wide),
        ],
      ],
    );
  }

  /// Localized greeting for the part of the day Home was opened in.
  String _greeting(AppLocalizations text, HomeView view) {
    return switch (view.timeOfDay) {
      HomeTimeOfDay.morning => text.greetingMorning,
      HomeTimeOfDay.afternoon => text.greetingAfternoon,
      HomeTimeOfDay.evening => text.greetingEvening,
      HomeTimeOfDay.night => text.greetingNight,
    };
  }

  /// Localized wording of the line [HomeView] already chose.
  ///
  /// Nothing for a book waiting to be finished: its tile right below says so.
  String? _line(AppLocalizations text, HomeView view) {
    return switch (view.greetingLine) {
      HomeGreetingLine.continueReading => null,
      HomeGreetingLine.draftsWaiting => text.greetingDraftsWaiting,
      HomeGreetingLine.invitation => text.greetingCreateStory,
    };
  }

  /// Adds the shelf strip only when there are covers left to show.
  List<Widget> _shelf(AppLocalizations text, HomeView view) {
    final route = view.shelfRoute;
    if (route == null) return const <Widget>[];
    return <Widget>[
      const SizedBox(height: 26),
      _ShelfHeading(text: text, route: route),
      const SizedBox(height: 12),
      _ShelfStrip(covers: view.shelfStrip),
    ];
  }
}

/// What a family with no profile sees: a castle whose hero is still missing.
///
/// An empty portrait under a crown says who the app is waiting for before
/// anyone reads a word, and the one button fills it.
class _HeroWanted extends StatelessWidget {
  /// Creates the invitation in front of the castle.
  const _HeroWanted();

  @override
  /// Presents the single blocking requirement without adding onboarding steps.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: <Widget>[
            // With no greeting above it, the castle can show its gate.
            SizedBox(
              height: CastleBackdrop.clearing(constraints.maxWidth) + 48,
            ),
            SizedBox(
              width: 520,
              child: HomeGlass(
                radius: 32,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  child: Column(
                    children: <Widget>[
                      const _EmptyPortrait(),
                      const SizedBox(height: 18),
                      Text(
                        text.profileIncompleteTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppTheme.greetingGold,
                              height: 1.2,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        text.profileIncompleteBody,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: () => context.go('/profiles/new'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                        ),
                        icon: const Icon(AppIcons.addHero),
                        label: Text(text.setUpProfile),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A portrait with nobody in it yet, already wearing the crown.
class _EmptyPortrait extends StatelessWidget {
  /// Creates the decorative portrait.
  const _EmptyPortrait();

  @override
  /// Rings the empty silhouette in the greeting colours.
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: 140,
        height: 164,
        child: Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            Positioned(
              bottom: 0,
              child: Container(
                width: 124,
                height: 124,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: <Color>[
                      ...AppTheme.greetingColors,
                      // Closes the ring on the colour it opened with.
                      AppTheme.greetingGold,
                    ],
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppSurfaces.of(context).sunken,
                  ),
                  child: const Icon(
                    AppIcons.heroSilhouette,
                    size: 84,
                    color: AppTheme.mutedDeep,
                  ),
                ),
              ),
            ),
            const Icon3D(AppIcon3D.crown, size: 64),
          ],
        ),
      ),
    );
  }
}

/// "On the shelf" over the link that hands the rest to the library.
class _ShelfHeading extends StatelessWidget {
  /// Creates the strip heading and its library link.
  const _ShelfHeading({required this.text, required this.route});

  final AppLocalizations text;

  /// Library route naming the child whose shelf the strip is showing.
  final String route;

  @override
  /// Sends the family to the shelf they were already looking at.
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            text.onTheShelf,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        TextButton(
          key: const ValueKey<String>('home-see-all'),
          onPressed: () => context.go(route),
          child: Text(text.seeAll),
        ),
      ],
    );
  }
}

/// Horizontal run of the active child's most recent approved covers.
class _ShelfStrip extends StatelessWidget {
  /// Creates the strip from covers already filtered to one child.
  const _ShelfStrip({required this.covers});

  final List<StoryBook> covers;

  /// Width of one cover in the strip.
  static const _coverWidth = 164.0;

  @override
  /// Scrolls sideways so a long shelf never pushes the page down.
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final story in covers)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: SizedBox(
                width: _coverWidth,
                child: StoryCard(
                  story: story,
                  variant: StoryCardVariant.small,
                  actions: StoryCardActions(
                    open: () => context.go('/story/${story.id}'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
