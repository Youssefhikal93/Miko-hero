import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/features/story_creation/story_request_draft.dart';
import 'package:miko_hero/features/story_creation/story_sample.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/accent_choice_chip.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/gender_selector.dart';
import 'package:miko_hero/shared/hero_face.dart';
import 'package:miko_hero/shared/local_ai_messages.dart';
import 'package:miko_hero/shared/screen_layout.dart';

/// Tap-first story request form backed by the parent's selected generator.
class StoryCreationPage extends ConsumerWidget {
  /// Creates the routed story-creation destination.
  const StoryCreationPage({super.key});

  @override
  /// Observes persisted state and delegates transient states to one boundary.
  Widget build(BuildContext context, WidgetRef ref) {
    return AppStateBoundary(
      state: ref.watch(appControllerProvider),
      builder: (snapshot) =>
          _StoryForm(profiles: snapshot.profiles, locale: snapshot.locale),
    );
  }
}

/// Temporary form state retained until a request is generated or abandoned.
class _StoryForm extends ConsumerStatefulWidget {
  /// Creates a form using available profiles and the current interface locale.
  const _StoryForm({required this.profiles, required this.locale});

  final List<ChildProfile> profiles;
  final Locale locale;

  @override
  /// Creates isolated controls so incomplete ideas are not persisted.
  ConsumerState<_StoryForm> createState() => _StoryFormState();
}

/// The form's text controllers, its layout, and one story request draft.
///
/// Every choice the parent taps lives in the draft; the two free-text fields
/// stay with their controllers and join the draft when the request is built.
class _StoryFormState extends ConsumerState<_StoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _heroFieldKey = GlobalKey<FormFieldState<String>>();
  final _themeController = TextEditingController();
  final _moralController = TextEditingController();
  late StoryRequestDraft _draft;
  final _filters = <StoryFilter>{};

  @override
  /// Defaults story language to the parent's current interface language.
  void initState() {
    super.initState();
    _draft = StoryRequestDraft(
      language: AppLanguage.fromCode(widget.locale.languageCode),
    );
  }

  @override
  /// Releases temporary controllers after leaving the creation screen.
  void dispose() {
    _themeController.dispose();
    _moralController.dispose();
    super.dispose();
  }

  @override
  /// Lays the request out as four tapped sections above one written action.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final selectedProfile = _profileById(_draft.hero?.id);
    final usesLocalAi = ref
        .watch(aiConnectionControllerProvider)
        .value
        ?.usesLocalAi;
    return ScreenLayout(
      maxWidth: 860,
      backgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppTheme.storySky, AppTheme.night, AppTheme.sunken],
        stops: [0, .5, 1],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _StoryHeader(text: text, usesLocalAi: usesLocalAi),
            const SizedBox(height: 28),
            _sectionTitle(text.whoIsTheHero),
            const SizedBox(height: 10),
            _heroField(text),
            if (selectedProfile != null &&
                !selectedProfile.gender.isSpecified) ...<Widget>[
              const SizedBox(height: 18),
              GenderSelector(
                key: ValueKey<String>(selectedProfile.id),
                selectedGender: _draft.gender,
                enabled: _draft.acceptsInput,
                onSelected: _genderSelected,
              ),
            ],
            const SizedBox(height: 26),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              children: [
                _sectionTitle(text.whatHappens),
                TextButton.icon(
                  onPressed: _draft.isGenerating ? null : () => _surprise(text),
                  icon: const Icon(AppIcons.sparkle),
                  label: Text(text.surpriseBook),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _worldChoices(text),
            const SizedBox(height: 8),
            const SizedBox(height: 10),
            _themeField(text),
            const SizedBox(height: 10),
            if (cloudBooks) ...[
              _sectionTitle(text.storyFlavors),
              _filterChoices(text),
              const SizedBox(height: 18),
            ],
            _sectionTitle(text.moral),
            _lessonChoices(text),
            const SizedBox(height: 8),
            _moralField(text),
            const SizedBox(height: 26),
            _sectionTitle(text.howLong),
            const SizedBox(height: 10),
            _lengthField(text),
            const SizedBox(height: 26),
            _sectionTitle(text.lookAndLanguage),
            const SizedBox(height: 10),
            _styleField(text),
            const SizedBox(height: 12),
            _languageField(text),
            if (selectedProfile != null) ...<Widget>[
              const SizedBox(height: 24),
              _summary(text, selectedProfile),
              _SavedPreferencesNotice(profile: selectedProfile),
            ],
            const SizedBox(height: 14),
            if (cloudBooks) ...[
              Center(
                child: _GeneratorPill(text: text, usesLocalAi: usesLocalAi),
              ),
              const SizedBox(height: 10),
            ],
            _writeButton(text, generatorKnown: usesLocalAi != null),
            if (_draft.isGenerating) ...<Widget>[
              const SizedBox(height: 22),
              const _GenerationProgress(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) =>
      Text(title, style: Theme.of(context).textTheme.titleLarge);

  /// Requires the parent to tap the child who will star in this story.
  Widget _heroField(AppLocalizations text) {
    return FormField<String>(
      key: _heroFieldKey,
      initialValue: _draft.hero?.id,
      validator: (profileId) =>
          profileId == null ? text.profileSelectionRequired : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final profile in widget.profiles) ...<Widget>[
                  _HeroCard(
                    key: ValueKey<String>('story-hero-${profile.id}'),
                    profile: profile,
                    gender: _draft.genderOn(profile),
                    selected: profile.id == _draft.hero?.id,
                    enabled: _draft.acceptsInput,
                    onTap: () => _profileSelected(profile),
                  ),
                  const SizedBox(width: 10),
                ],
                _AddHeroCard(
                  key: const ValueKey<String>('story-add-hero'),
                  label: text.add,
                  enabled: !_draft.isGenerating,
                ),
              ],
            ),
          ),
          if (field.hasError) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              field.errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  /// Loads a profile's saved choice and applies its theme when already known.
  void _profileSelected(ChildProfile profile) {
    setState(() => _draft = _draft.withHero(profile));
    _heroFieldKey.currentState?.didChange(profile.id);
    final selectedGender = _draft.gender;
    if (selectedGender != null) {
      setState(() => _draft = _draft.withSavingHero(saving: true));
      unawaited(_persistProfileSelection(profile.id, selectedGender));
    }
  }

  /// Persists a deliberate Girl/Boy choice and updates the active app palette.
  void _genderSelected(ChildGender gender) {
    final hero = _draft.hero;
    if (hero == null || _draft.isSavingHero) return;
    setState(() {
      _draft = _draft.withGender(gender).withSavingHero(saving: true);
    });
    unawaited(_persistProfileSelection(hero.id, gender));
  }

  /// Serializes profile selection and restores persisted input after a failure.
  Future<void> _persistProfileSelection(
    String profileId,
    ChildGender gender,
  ) async {
    try {
      await ref
          .read(profileControllerProvider)
          .selectProfile(profileId, gender);
    } on Exception catch (error) {
      if (!mounted) return;
      final persistedProfile = ref
          .read(appControllerProvider)
          .value
          ?.profileById(profileId);
      setState(() => _draft = _draft.withPersistedGender(persistedProfile));
      _showError(error);
    } finally {
      if (mounted) {
        setState(() => _draft = _draft.withSavingHero(saving: false));
      }
    }
  }

  /// Creates the required free-text adventure theme boundary.
  Widget _themeField(AppLocalizations text) {
    return TextFormField(
      key: const ValueKey<String>('story-theme'),
      controller: _themeController,
      enabled: !_draft.isGenerating,
      onChanged: (_) => setState(() {}),
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(hintText: text.themeHint),
      validator: (theme) =>
          theme == null || theme.trim().isEmpty ? text.themeRequired : null,
    );
  }

  /// Creates the required educational-value input boundary.
  Widget _moralField(AppLocalizations text) {
    return TextFormField(
      key: const ValueKey<String>('story-moral'),
      controller: _moralController,
      enabled: !_draft.isGenerating,
      onChanged: (_) => setState(() {}),
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(hintText: text.lessonHint),
      validator: (moral) =>
          moral == null || moral.trim().isEmpty ? text.moralRequired : null,
    );
  }

  List<(String, String)> _worlds(AppLocalizations t) => [
    (t.ramadanWorld, t.ramadanIdea),
    (t.spaceWorld, t.spaceIdea),
    (t.oceanWorld, t.oceanIdea),
    (t.dinoWorld, t.dinoIdea),
    (t.castleWorld, t.castleIdea),
    (t.dreamWorld, t.dreamIdea),
  ];

  List<String> _lessons(AppLocalizations t) => [
    t.kindLesson,
    t.shareLesson,
    t.braveLesson,
    t.patientLesson,
    t.gratefulLesson,
  ];

  void _surprise(AppLocalizations t) {
    final choices = _worlds(t)..shuffle();
    final lessons = _lessons(t)..shuffle();
    setState(() {
      _themeController.text = choices
          .firstWhere((w) => w.$2 != _themeController.text)
          .$2;
      _moralController.text = lessons.first;
    });
  }

  Widget _worldChoices(AppLocalizations t) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth >= 680
          ? 6
          : box.maxWidth < 300
          ? 2
          : 3;
      return Wrap(
        spacing: 10,
        runSpacing: 14,
        children: [
          for (final (index, world) in _worlds(t).indexed)
            SizedBox(
              width: (box.maxWidth - (columns - 1) * 10) / columns,
              child: StorySample(
                key: ValueKey('world-$index'),
                index: index,
                label: world.$1,
                selected: _themeController.text == world.$2,
                onTap: _draft.isGenerating
                    ? null
                    : () => setState(() => _themeController.text = world.$2),
              ),
            ),
        ],
      );
    },
  );

  Widget _filterChoices(AppLocalizations t) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final filter in StoryFilter.values)
        FilterChip(
          key: ValueKey('filter-${filter.name}'),
          label: Text(filter.label(t)),
          selected: _filters.contains(filter),
          onSelected: _draft.isGenerating
              ? null
              : (value) => setState(() {
                  if (value) {
                    _filters.add(filter);
                  } else {
                    _filters.remove(filter);
                  }
                }),
        ),
    ],
  );

  Widget _lessonChoices(AppLocalizations t) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final lesson in _lessons(t))
        AccentChoiceChip(
          label: Text(lesson),
          selected: _moralController.text == lesson,
          onSelected: _draft.isGenerating
              ? null
              : () => setState(() => _moralController.text = lesson),
        ),
    ],
  );

  Widget _lengthField(AppLocalizations t) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final length in StoryLength.values)
        ChoiceChip(
          key: ValueKey('story-length-${length.name}'),
          label: Text('${length.pageCount} ${t.pages}'),
          selected: _draft.length == length,
          onSelected: _draft.isGenerating
              ? null
              : (_) => setState(() => _draft = _draft.withLength(length)),
        ),
    ],
  );

  Widget _summary(AppLocalizations t, ChildProfile hero) {
    final parts = [
      hero.nameIn(_draft.language),
      ..._filters.map((f) => f.label(t)),
      '${_draft.length.pageCount} ${t.pages}',
      _styleName(t, _draft.style),
      _storyLanguageName(t, _draft.language),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: HeroFace(profile: hero, size: 46),
      title: Text(t.yourBook),
      subtitle: Text(
        [
          parts.join(' · '),
          _themeController.text.trim(),
          _moralController.text.trim(),
        ].where((item) => item.isNotEmpty).join('\n'),
      ),
    );
  }

  /// Compares each style with the same fox.
  Widget _styleField(AppLocalizations text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: IllustrationStyle.values
          .map((style) {
            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: style == IllustrationStyle.values.last ? 0 : 10,
                ),
                child: StorySample(
                  isStyle: true,
                  key: ValueKey<String>('story-style-${style.name}'),
                  label: _styleName(text, style),
                  index: style.index,
                  selected: _draft.style == style,
                  onTap: _draft.isGenerating
                      ? null
                      : () => setState(() => _draft = _draft.withStyle(style)),
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }

  /// Offers every story language written in the script that language reads in.
  Widget _languageField(AppLocalizations text) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: AppLanguage.values
            .map((language) {
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: AccentChoiceChip(
                  key: ValueKey<String>('story-language-${language.code}'),
                  // Each chip is written in its own script, so the Arabic one
                  // needs the Arabic-capable face whatever the interface uses.
                  label: Text(
                    _storyLanguageName(text, language),
                    style: AppTheme.scriptStyleFor(language),
                  ),
                  selected: _draft.language == language,
                  onSelected: _draft.isGenerating
                      ? null
                      : () => setState(
                          () => _draft = _draft.withLanguage(language),
                        ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }

  /// Prevents duplicate generation and waits for the saved generator selection.
  Widget _writeButton(AppLocalizations text, {required bool generatorKnown}) {
    final blocked = !_draft.canWrite(generatorKnown: generatorKnown);
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        key: const ValueKey<String>('story-submit'),
        onPressed: blocked ? null : _generateStory,
        icon: _draft.isGenerating
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(AppIcons.sparkle),
        label: Text(text.writeTheStory),
      ),
    );
  }

  /// Validates the request, persists the generated draft, and opens its review.
  Future<void> _generateStory() async {
    if (!_formKey.currentState!.validate()) return;
    final submitted = _completedDraft();
    final hero = submitted.hero!;
    final gender = submitted.gender!;
    final consent = cloudBooks
        ? await CloudConsent.ask(context, ref, hero.id, hero.name)
        : null;
    if (!mounted || (cloudBooks && consent == null)) return;
    setState(() => _draft = submitted.withGenerating(running: true));
    try {
      await ref.read(profileControllerProvider).selectProfile(hero.id, gender);
      final story = await ref
          .read(storyControllerProvider)
          .createStory(
            submitted.toRequest(filters: _filters),
            consent: consent,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).storyCreated)),
      );
      context.go('/review/${story.id}');
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() => _draft = _draft.withGenerating(running: false));
      _showError(error);
    }
  }

  /// Joins the two typed fields and the stored hero to the tapped choices.
  ///
  /// The hero is re-read from the current snapshot, so a request is written
  /// from the profile as storage holds it rather than as the card that was
  /// tapped remembered it.
  StoryRequestDraft _completedDraft() {
    final stored = _profileById(_draft.hero?.id);
    final draft = stored == null ? _draft : _draft.withRefreshedHero(stored);
    return draft
        .withTheme(_themeController.text)
        .withMoral(_moralController.text);
  }

  /// Resolves an optional card selection without assuming a profile exists.
  ChildProfile? _profileById(String? profileId) {
    if (profileId == null) return null;
    for (final profile in widget.profiles) {
      if (profile.id == profileId) return profile;
    }
    return null;
  }

  /// Shows recoverable local-write or generation failure feedback.
  void _showError(Object error) {
    final text = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            error == CloudFailure.quota
                ? text.cloudQuota
                : error is CloudFailure
                ? text.cloudFailed
                : localAiFailureMessage(text, error),
          ),
        ),
      );
  }

  /// Names a story language in that language's own script.
  String _storyLanguageName(AppLocalizations text, AppLanguage language) {
    return switch (language) {
      AppLanguage.english => text.storyLanguageEnglish,
      AppLanguage.arabic => text.storyLanguageArabic,
      AppLanguage.swedish => text.storyLanguageSwedish,
      AppLanguage.somali => text.storyLanguageSomali,
    };
  }

  /// Names one illustration direction in the parent's interface language.
  String _styleName(AppLocalizations text, IllustrationStyle style) {
    return switch (style) {
      IllustrationStyle.pictureBook => text.pictureBookStyle,
      IllustrationStyle.watercolor => text.watercolorStyle,
      IllustrationStyle.colorful3d => text.threeDStyle,
    };
  }
}

/// Back control, screen name, and generator identity for the request in hand.
class _StoryHeader extends StatelessWidget {
  /// Creates the header above an editable request.
  const _StoryHeader({required this.text, required this.usesLocalAi});

  final AppLocalizations text;
  final bool? usesLocalAi;

  @override
  /// Keeps the title beside the pill naming the generator that will run.
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [AppTheme.violet, AppTheme.mediaWell],
        ),
      ),
      child: Row(
        children: <Widget>[
          IconButton.filledTonal(
            onPressed: () => _leave(context),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(AppIcons.back),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text.createStoryTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 10),
          Image.asset(
            'assets/brand/generated/app_icon_foreground.png',
            width: 72,
            height: 72,
            scale: 1,
            excludeFromSemantics: true,
          ),
          if (!cloudBooks) _GeneratorPill(text: text, usesLocalAi: usesLocalAi),
        ],
      ),
    );
  }

  /// Returns where the parent came from, or home when this was the entry point.
  void _leave(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }
}

/// Compact honest label for the generator this request will actually use.
class _GeneratorPill extends StatelessWidget {
  /// Creates the pill, or a spinner while the saved selection is still loading.
  const _GeneratorPill({required this.text, required this.usesLocalAi});

  final AppLocalizations text;
  final bool? usesLocalAi;

  @override
  /// Never claims Demo before the saved Local AI selection has been read.
  Widget build(BuildContext context) {
    final localAi = usesLocalAi;
    if (localAi == null) {
      return const SizedBox.square(
        dimension: 32,
        child: Padding(
          padding: EdgeInsets.all(8),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final notice = cloudBooks
        ? text.cloudNotice
        : localAi
        ? text.localAiModeNotice
        : text.demoModeNotice;
    return Tooltip(
      message: notice,
      child: Semantics(
        label: notice,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                cloudBooks
                    ? AppIcons.cloudBooks
                    : localAi
                    ? AppIcons.localAi
                    : AppIcons.demo,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                cloudBooks
                    ? 'Cloudflare'
                    : localAi
                    ? text.localAiGeneratorLabel
                    : text.demoGeneratorLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One child profile offered as a direct, single-tap hero choice.
class _HeroCard extends StatelessWidget {
  /// Creates a card carrying the child's photo, name, age, and Girl/Boy.
  const _HeroCard({
    required this.profile,
    required this.gender,
    required this.selected,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final ChildProfile profile;
  final ChildGender gender;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  /// Rings the chosen card in the active accent and keeps the rest quiet.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 100,
          constraints: const BoxConstraints(minHeight: 128),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.1) : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? accent : AppTheme.hairline),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              HeroFace(profile: profile, size: 44),
              const SizedBox(height: 8),
              Text(
                profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? AppTheme.light : AppTheme.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _heroDetail(text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: AppTheme.mutedDeep),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// States the age, and the Girl/Boy context whenever the profile carries one.
  String _heroDetail(AppLocalizations text) {
    if (!gender.isSpecified) return text.yearsOld(profile.age);
    final genderName = gender == ChildGender.girl ? text.girl : text.boy;
    return text.heroAgeGender(profile.age, genderName);
  }
}

/// Direct route into the existing profile creation flow.
class _AddHeroCard extends StatelessWidget {
  /// Creates the card that adds a hero the family has not set up yet.
  const _AddHeroCard({required this.label, required this.enabled, super.key});

  final String label;
  final bool enabled;

  @override
  /// Opens profile creation without inventing a second way to save a child.
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: enabled ? () => context.go('/profiles/new') : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 100,
          constraints: const BoxConstraints(minHeight: 128),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.hairline),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(AppIcons.addHero, color: AppTheme.mutedDeep),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: AppTheme.mutedDeep),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Visible confirmation that saved per-child prompt rules are being copied.
class _SavedPreferencesNotice extends StatelessWidget {
  /// Creates the notice for the currently chosen hero.
  const _SavedPreferencesNotice({required this.profile});

  final ChildProfile profile;

  @override
  /// Names the child and counts the safety exclusions this request carries.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Text(
      text.savedPreferencesInUse(
        profile.name,
        profile.storyPreferences.excludedTopics.length,
      ),
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppTheme.mutedDeep),
    );
  }
}

/// Accessible progress panel displayed for the complete generation transaction.
class _GenerationProgress extends ConsumerWidget {
  /// Creates the panel shown only while a request is running.
  const _GenerationProgress();

  @override
  /// Announces the paired PC's localized stage as the generation advances.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final progress = ref.watch(generationProgressProvider);
    final picture = ref.watch(cloudPictureProvider);
    return Semantics(
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: <Widget>[
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      text.generatingTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      picture != null
                          ? text.illustrationsDrawing(picture.$1, picture.$2)
                          : progress == null
                          ? text.generatingBody
                          : localAiProgressMessage(text, progress),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
