import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/features/kingdom/kingdom_decorations.dart';
import 'package:miko_hero/features/kingdom/kingdom_scenery_view.dart';
import 'package:miko_hero/features/kingdom/kingdom_style_card.dart';
import 'package:miko_hero/features/kingdom/reading_rewards_card.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/duo_icon.dart';
import 'package:miko_hero/shared/empty_state.dart';
import 'package:miko_hero/shared/hero_face.dart';
import 'package:miko_hero/shared/hero_label.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/screen_layout.dart';

/// Family profile hub: who is reading, what they earned, and how it all looks.
class MyKingdomPage extends ConsumerWidget {
  /// Creates the routed My Kingdom destination.
  const MyKingdomPage({super.key});

  @override
  /// Waits for local family state before exposing profile or theme commands.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) => _KingdomContent(state: snapshot),
    );
  }
}

/// Loaded My Kingdom content kept independent from asynchronous state plumbing.
class _KingdomContent extends ConsumerWidget {
  /// Creates a profile hub from one immutable application snapshot.
  const _KingdomContent({required this.state});

  final AppState state;

  @override
  /// Hero first, then rewards, then the look: only what a child chooses.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final activeProfile = state.activeProfile;
    return ScreenLayout(
      maxWidth: 900,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const DuoIcon(AppDuoIcon.kingdom, size: 60),
              const SizedBox(width: 14),
              Expanded(
                child: SectionHeading(
                  title: text.kingdomTitle,
                  subtitle: text.kingdomSubtitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (state.profiles.isEmpty)
            _EmptyKingdom(text: text)
          else ...<Widget>[
            if (state.profiles.length > 1 || activeProfile == null) ...<Widget>[
              _ProfileChooser(
                profiles: state.profiles,
                activeProfileId: activeProfile?.id,
                onSelected: (profile) =>
                    _activateProfile(context, ref, profile),
              ),
              const SizedBox(height: 18),
            ],
            if (activeProfile == null)
              _ChooseHeroPrompt(text: text)
            else ...<Widget>[
              _HeroBanner(profile: activeProfile),
              const SizedBox(height: 18),
              ReadingRewardsCard(profile: activeProfile),
              const SizedBox(height: 18),
              KingdomStyleCard(profile: activeProfile),
            ],
          ],
        ],
      ),
    );
  }

  /// Persists the active identity before allowing its theme to control the app.
  Future<void> _activateProfile(
    BuildContext context,
    WidgetRef ref,
    ChildProfile profile,
  ) async {
    try {
      await ref.read(profileControllerProvider).activateProfile(profile.id);
    } on Exception {
      if (!context.mounted) return;
      final text = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    }
  }
}

/// Empty state that routes directly to the existing private profile editor.
class _EmptyKingdom extends StatelessWidget {
  /// Creates setup guidance from the current interface localization.
  const _EmptyKingdom({required this.text});

  final AppLocalizations text;

  @override
  /// Keeps the new destination useful before the first child has been added.
  Widget build(BuildContext context) {
    return EmptyState(
      icon: AppIcons.kingdom,
      title: text.noProfilesTitle,
      body: text.noProfilesBody,
      action: FilledButton.icon(
        onPressed: () => context.go('/profiles/new'),
        icon: const Icon(AppIcons.addHero),
        label: Text(text.addProfile),
      ),
    );
  }
}

/// The family's heroes as faces to tap; the chosen one wears their accent.
class _ProfileChooser extends StatelessWidget {
  /// Creates choices in the same stable order used by local persistence.
  const _ProfileChooser({
    required this.profiles,
    required this.activeProfileId,
    required this.onSelected,
  });

  final List<ChildProfile> profiles;
  final String? activeProfileId;
  final ValueChanged<ChildProfile> onSelected;

  @override
  /// Uses real local profile photos so similarly named heroes remain distinct.
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: profiles
          .map((profile) {
            return ChoiceChip(
              key: ValueKey<String>('kingdom-profile-${profile.id}'),
              selected: profile.id == activeProfileId,
              showCheckmark: false,
              onSelected: (_) => onSelected(profile),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              avatar: HeroFace(profile: profile, size: 32),
              label: Text(context.heroDisplayLabel(profile)),
            );
          })
          .toList(growable: false),
    );
  }
}

/// Guidance shown only when migrated profiles have no active identity yet.
class _ChooseHeroPrompt extends StatelessWidget {
  /// Creates a localized prompt with no automatic profile assumption.
  const _ChooseHeroPrompt({required this.text});

  final AppLocalizations text;

  @override
  /// Requires an explicit parent choice before exposing profile-specific settings.
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: <Widget>[
            const Icon(AppIcons.tapHint),
            const SizedBox(width: 14),
            Expanded(child: Text(text.chooseHero)),
          ],
        ),
      ),
    );
  }
}

/// The active child, large: their face, their symbol, and the two profile
/// commands a parent needs.
class _HeroBanner extends StatelessWidget {
  /// Creates the banner from one validated local child profile.
  const _HeroBanner({required this.profile});

  final ChildProfile profile;

  @override
  /// Keeps name changes in the existing validated editor rather than
  /// duplicating forms.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final accent = Color(profile.themeColorValue);
    final face = SizedBox.square(
      dimension: 108,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          HeroFace(profile: profile, size: 100, ring: true),
          PositionedDirectional(
            end: -6,
            bottom: -6,
            child: Icon3D(
              kingdomSymbolIcon(profile.kingdomTheme.symbol),
              size: 44,
            ),
          ),
        ],
      ),
    );
    final scenery = KingdomScenery.shown(
      profile.kingdomTheme.scenery,
      profile.finishedStoryCount,
    );
    return AccentPanel(
      backdrop: scenery == KingdomScenery.none
          ? null
          : _BannerScenery(scenery: scenery),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 420;
          final details = Column(
            crossAxisAlignment: narrow
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                profile.heroName,
                textAlign: narrow ? TextAlign.center : TextAlign.start,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                text.yearsOld(profile.age),
                style: TextStyle(color: accent, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: narrow ? WrapAlignment.center : WrapAlignment.start,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    onPressed: () => context.go('/profiles/${profile.id}'),
                    icon: const Icon(AppIcons.editHero),
                    label: Text(text.editHeroProfile),
                  ),
                  TextButton.icon(
                    onPressed: () => context.go('/profiles/new'),
                    icon: const Icon(AppIcons.addHero),
                    label: Text(text.addAnotherHero),
                  ),
                ],
              ),
            ],
          );
          if (narrow) {
            // The panel takes its content's width, so the column claims the
            // whole row and the banner lines up with the cards below it.
            return SizedBox(
              width: double.infinity,
              child: Column(
                children: <Widget>[face, const SizedBox(height: 16), details],
              ),
            );
          }
          return Row(
            children: <Widget>[
              face,
              const SizedBox(width: 20),
              Expanded(child: details),
            ],
          );
        },
      ),
    );
  }
}

/// The chosen scenery melting into the banner: from the top behind the face on
/// a phone, from the far end beside the words on a wide screen.
class _BannerScenery extends StatelessWidget {
  /// Creates the decorative picture of [scenery].
  const _BannerScenery({required this.scenery});

  final KingdomScenery scenery;

  /// Height of the picture at the top of a narrow banner.
  static const double _narrowHeight = 170;

  @override
  /// Fades the picture out before it reaches any words.
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < 476;
          return Align(
            alignment: narrow
                ? Alignment.topCenter
                : AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: narrow ? box.maxWidth : box.maxWidth * 0.38,
              height: narrow ? _narrowHeight : box.maxHeight,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) =>
                    LinearGradient(
                      begin: narrow
                          ? Alignment.topCenter
                          : AlignmentDirectional.centerEnd,
                      end: narrow
                          ? Alignment.bottomCenter
                          : AlignmentDirectional.centerStart,
                      colors: const <Color>[
                        AppTheme.night,
                        AppTheme.night,
                        Colors.transparent,
                      ],
                      stops: const <double>[0, 0.45, 1],
                    ).createShader(
                      bounds,
                      textDirection: Directionality.of(context),
                    ),
                child: KingdomSceneryView(scenery: scenery),
              ),
            ),
          );
        },
      ),
    );
  }
}
