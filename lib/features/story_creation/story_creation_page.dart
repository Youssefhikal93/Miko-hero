import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/generation_job.dart';
import 'package:miko_hero/core/models/new_story_allowance.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_series_index.dart';
import 'package:miko_hero/features/kingdom/kingdom_style_card.dart';
import 'package:miko_hero/features/profile/profile_controller.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';
import 'package:miko_hero/features/settings/cloud_access_prompt.dart';
import 'package:miko_hero/features/story_creation/birthday_book_section.dart';
import 'package:miko_hero/features/story_creation/cloud_consent.dart';
import 'package:miko_hero/features/story_creation/generation_progress_controller.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';
import 'package:miko_hero/features/story_creation/live_book_view.dart';
import 'package:miko_hero/features/story_creation/series_continuity_section.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:miko_hero/features/story_creation/story_memory_section.dart';
import 'package:miko_hero/features/story_creation/story_people_consent.dart';
import 'package:miko_hero/features/story_creation/story_request_draft.dart';
import 'package:miko_hero/features/story_creation/story_sample.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/accent_choice_chip.dart';
import 'package:miko_hero/shared/adventure_ideas.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/gender_selector.dart';
import 'package:miko_hero/shared/hero_face.dart';
import 'package:miko_hero/shared/icon_3d.dart';
import 'package:miko_hero/shared/local_ai_messages.dart';
import 'package:miko_hero/shared/new_story_button.dart';
import 'package:miko_hero/shared/screen_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Query parameter of `/create` naming the approved book to continue.
const String continueStoryQueryParameter = 'continue';

/// Tap-first story request form backed by the parent's selected generator.
class StoryCreationPage extends ConsumerWidget {
  /// Creates the routed story-creation destination.
  const StoryCreationPage({this.continueFromId, super.key});

  /// Id of the approved book whose next volume is being written, if any.
  final String? continueFromId;

  @override
  /// Observes persisted state and delegates transient states to one boundary.
  Widget build(BuildContext context, WidgetRef ref) {
    return AppStateBoundary(
      state: ref.watch(appControllerProvider),
      builder: (snapshot) => _StoryForm(
        // New story and Continue share this route: each starts its own form.
        key: ValueKey<String?>(continueFromId),
        profiles: snapshot.profiles,
        locale: snapshot.locale,
        continuing: continueFromId == null
            ? null
            : snapshot.storyById(continueFromId!),
        library: snapshot.stories,
      ),
    );
  }
}

/// The four short questions a story is made from, in the order they are asked.
enum _StoryStep {
  /// Who the story is about.
  hero(AppIcon3D.crown),

  /// What happens, and in which flavor.
  adventure(AppIcon3D.rocket),

  /// What the story teaches.
  lesson(AppIcon3D.lessonKind),

  /// How the finished book looks, and the command that writes it.
  book(AppIcon3D.book);

  const _StoryStep(this.icon);

  /// Picture marking this step in the progress row.
  final AppIcon3D icon;
}

/// Temporary form state retained until a request is generated or abandoned.
class _StoryForm extends ConsumerStatefulWidget {
  /// Creates a form using available profiles and the current interface locale.
  const _StoryForm({
    super.key,
    required this.profiles,
    required this.locale,
    this.continuing,
    this.library = const <StoryBook>[],
  });

  final List<ChildProfile> profiles;
  final Locale locale;

  /// The approved book this form continues, when it was opened from one.
  final StoryBook? continuing;

  /// The whole library, to number the new volume.
  final List<StoryBook> library;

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
  _StoryStep _step = _StoryStep.hero;

  /// The lesson the last surprise filled in, which the next may replace.
  String? _surpriseLesson;

  /// What the earlier book lends a sequel, kept across the steps.
  SeriesRecapChoices? _recapChoices;

  @override
  /// Defaults story language to the parent's current interface language.
  void initState() {
    super.initState();
    _draft = StoryRequestDraft(
      language: AppLanguage.fromCode(widget.locale.languageCode),
    );
    final earlier = widget.continuing;
    final child = earlier == null
        ? null
        : _profileById(earlier.content.request.profileId);
    if (earlier != null &&
        child != null &&
        earlier.reviewStatus == StoryReviewStatus.approved) {
      _draft = StoryRequestDraft.continuing(
        earlier,
        child,
        StorySeriesIndex(widget.library),
      );
      if (_draft.series?.recap case final recap?) {
        _recapChoices = SeriesRecapChoices(recap);
      }
      _step = _StoryStep.adventure;
    }
  }

  @override
  /// Releases temporary controllers after leaving the creation screen.
  void dispose() {
    _themeController.dispose();
    _moralController.dispose();
    super.dispose();
  }

  @override
  /// Asks one question at a time, with the way on and back always beneath it.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final usesLocalAi = ref
        .watch(aiConnectionControllerProvider)
        .value
        ?.usesLocalAi;
    // The chosen child's own count decides; writing in progress never pauses.
    final state = ref.watch(appControllerProvider).value;
    final allowance = state == null || _draft.isGenerating
        ? null
        : newStoryAllowance(state, _draft.hero?.id);
    final paused = allowance != null && !allowance.isAllowed;
    return ScreenLayout(
      maxWidth: 860,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _StoryHeader(text: text, usesLocalAi: usesLocalAi, onBack: _goBack),
            const SizedBox(height: 20),
            const CloudAccessNotice(),
            if (!paused) ...<Widget>[
              _StepProgress(step: _step),
              const SizedBox(height: 24),
            ],
            // A paused child keeps the hero choice, so a sibling can be picked.
            ...switch (paused ? _StoryStep.hero : _step) {
              _StoryStep.hero => _heroStep(text),
              _StoryStep.adventure => _adventureStep(text),
              _StoryStep.lesson => _lessonStep(text),
              _StoryStep.book => _bookStep(text),
            },
            const SizedBox(height: 28),
            if (paused)
              _ReadFirstPanel(allowance: allowance)
            else
              _stepActions(text, generatorKnown: usesLocalAi != null),
            if (_draft.isGenerating) ...<Widget>[
              const SizedBox(height: 22),
              const _GenerationProgress(),
            ] else if (_bookRunning) ...<Widget>[
              const SizedBox(height: 22),
              const _BookInProgress(),
            ],
          ],
        ),
      ),
    );
  }

  /// Who the story is about, and Girl/Boy for a profile that never said.
  List<Widget> _heroStep(AppLocalizations text) {
    final hero = _profileById(_draft.hero?.id);
    return <Widget>[
      _sectionTitle(text.whoIsTheHero),
      const SizedBox(height: 14),
      _heroField(text),
      if (hero != null && !hero.gender.isSpecified) ...<Widget>[
        const SizedBox(height: 18),
        GenderSelector(
          key: ValueKey<String>(hero.id),
          selectedGender: _draft.gender,
          enabled: _draft.acceptsInput,
          onSelected: _genderSelected,
        ),
      ],
    ];
  }

  /// The world the story happens in, in pictures or in the family's own words.
  List<Widget> _adventureStep(AppLocalizations text) {
    final hero = _draft.hero;
    return <Widget>[
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 14,
        children: [
          _sectionTitle(text.whatHappens),
          TextButton.icon(
            onPressed: _draft.isGenerating ? null : () => _surprise(text),
            icon: const Icon3D(AppIcon3D.sparkles, size: 24),
            label: Text(text.surpriseBook),
          ),
        ],
      ),
      const SizedBox(height: 10),
      _worldChoices(text),
      const SizedBox(height: 18),
      _themeField(text),
      if (_recapChoices case final choices?
          when _draft.series != null) ...<Widget>[
        const SizedBox(height: 24),
        SeriesContinuitySection(
          key: ValueKey<String>('series-${_draft.series!.previousBookId}'),
          volume: _draft.series!.volume,
          choices: choices,
          enabled: _draft.acceptsInput,
          onChanged: (edited) =>
              setState(() => _draft = _draft.withRecap(edited)),
        ),
      ],
      if (cloudBooks) ...<Widget>[
        const SizedBox(height: 24),
        _sectionTitle(text.storyFlavors),
        const SizedBox(height: 12),
        _filterChoices(text),
      ],
      const SizedBox(height: 24),
      // Keyed by the child, so another hero starts with nobody and no details.
      StoryPeopleChoices(
        key: ValueKey<String>('story-people-${_draft.hero?.id}'),
        initial: _draft.memory.people,
        companions: _companions(),
        // Saving a person is a parent's job: the editor asks for the PIN.
        onEditPerson: hero == null
            ? null
            : storyPersonEditor(context, ref, hero.id),
        enabled: _draft.acceptsInput,
        onChanged: (people) => setState(
          () => _draft = _draft.withMemory(_draft.memory.withPeople(people)),
        ),
      ),
      const SizedBox(height: 16),
      StoryMemorySection(
        key: ValueKey<String>('story-memory-${_draft.hero?.id}'),
        event: _draft.memory.event,
        object: _draft.memory.object,
        enabled: _draft.acceptsInput,
        onChanged: (event, object) => setState(
          () => _draft = _draft.withMemory(
            _draft.memory.withEvent(event).withObject(object),
          ),
        ),
      ),
      if (hero != null) ...<Widget>[
        const SizedBox(height: 16),
        BirthdayBookSection(
          key: ValueKey<String>('story-birthday-${hero.id}'),
          birthday: _draft.birthday,
          defaultAge: birthdayAgeFor(hero, DateTime.now()),
          suggestions: birthdayHighlightSuggestions(
            ref.watch(appControllerProvider).value?.stories ?? const [],
            hero.id,
          ),
          enabled: _draft.acceptsInput,
          onChanged: (birthday) =>
              setState(() => _draft = _draft.withBirthday(birthday)),
        ),
      ],
    ];
  }

  /// The saved people and the other children who can come along with the hero.
  List<StoryCompanion> _companions() {
    final heroId = _draft.hero?.id;
    final state = ref.watch(appControllerProvider).value;
    if (heroId == null || state == null) return const <StoryCompanion>[];
    return peopleWhoCanJoinStory(
      childId: heroId,
      members: state.familyMembers,
      profiles: state.profiles,
    );
  }

  /// What the story teaches.
  List<Widget> _lessonStep(AppLocalizations text) {
    return <Widget>[
      _sectionTitle(text.moral),
      const SizedBox(height: 12),
      _lessonChoices(text),
      const SizedBox(height: 18),
      _moralField(text),
    ];
  }

  /// How the book looks, then everything chosen so far in one place.
  List<Widget> _bookStep(AppLocalizations text) {
    final hero = _profileById(_draft.hero?.id);
    return <Widget>[
      _sectionTitle(text.howLong),
      const SizedBox(height: 10),
      _lengthField(text),
      const SizedBox(height: 24),
      _sectionTitle(text.textPerPage),
      const SizedBox(height: 10),
      _textAmountField(text),
      if (_draft.readingMinutes case final minutes?) ...<Widget>[
        const SizedBox(height: 8),
        Text(
          text.readingMinutes(minutes),
          key: const ValueKey<String>('story-reading-time'),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppTheme.muted),
        ),
      ],
      const SizedBox(height: 24),
      _sectionTitle(text.storyMood),
      const SizedBox(height: 10),
      _moodChoices(text),
      const SizedBox(height: 24),
      _sectionTitle(text.lookAndLanguage),
      const SizedBox(height: 10),
      _styleField(text),
      const SizedBox(height: 14),
      _languageField(text),
      if (hero != null) ...<Widget>[
        const SizedBox(height: 22),
        _summary(text, hero),
        _SavedPreferencesNotice(profile: hero),
      ],
    ];
  }

  /// Back, then the way on: the next question, or writing the story.
  Widget _stepActions(AppLocalizations text, {required bool generatorKnown}) {
    final last = _step == _StoryStep.values.last;
    return Row(
      children: <Widget>[
        if (_step != _StoryStep.values.first) ...<Widget>[
          OutlinedButton(
            key: const ValueKey<String>('story-previous-step'),
            onPressed: _draft.isGenerating ? null : _previousStep,
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
            child: Text(text.previousPage),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: last
              ? _writeButton(text, generatorKnown: generatorKnown)
              : FilledButton(
                  key: const ValueKey<String>('story-next-step'),
                  onPressed: _draft.acceptsInput ? _nextStep : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: Text(text.nextPage),
                ),
        ),
      ],
    );
  }

  /// Moves on only once the question on screen has an answer.
  ///
  /// The form holds just the fields of this step, so its own validators say
  /// what is still missing right where the family is looking.
  void _nextStep() {
    if (!_formKey.currentState!.validate()) return;
    _showStep(_StoryStep.values[_step.index + 1]);
  }

  /// Returns to the question before this one, keeping every answer.
  void _previousStep() => _showStep(_StoryStep.values[_step.index - 1]);

  /// The header's arrow: one question back, and out only from the first, so a
  /// child never loses the answers by reaching for the nearest arrow.
  void _goBack() {
    if (_step != _StoryStep.values.first) {
      if (!_draft.isGenerating) _previousStep();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  /// Shows one step from its top, wherever the last one was scrolled to.
  void _showStep(_StoryStep step) {
    FocusScope.of(context).unfocus();
    Scrollable.maybeOf(_formKey.currentContext!)?.position.jumpTo(0);
    setState(() => _step = step);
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
    setState(() {
      // At the reading limit the hero choice shows over a later step; a new
      // hero starts from the first question, which may ask for Girl or Boy.
      if (profile.id != _draft.hero?.id) _step = _StoryStep.hero;
      _draft = _draft.withHero(profile);
    });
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

  /// Counts the characters only once the limit is close.
  static Widget? _counterNearLimit(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) {
    if (maxLength == null || currentLength < maxLength - 100) return null;
    return Text('$currentLength/$maxLength');
  }

  /// Creates the required free-text adventure theme boundary.
  Widget _themeField(AppLocalizations text) {
    return TextFormField(
      key: const ValueKey<String>('story-theme'),
      controller: _themeController,
      enabled: !_draft.isGenerating,
      onChanged: (_) => setState(() {}),
      textCapitalization: TextCapitalization.sentences,
      minLines: 1,
      maxLines: 5,
      maxLength: StoryRequest.maximumIdeaLength,
      buildCounter: _counterNearLimit,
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
      minLines: 1,
      maxLines: 5,
      maxLength: StoryRequest.maximumIdeaLength,
      buildCounter: _counterNearLimit,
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

  /// Fills in an adventure from the bundled ideas, skipping the last few this
  /// device showed, and a lesson. No AI is asked.
  Future<void> _surprise(AppLocalizations t) async {
    final preferences = await SharedPreferences.getInstance();
    final recent = preferences.getStringList(AdventureIdeas.recentKey) ?? [];
    final random = AdventureIdeas.randomOverride ?? math.Random();
    final idea = AdventureIdeas.pick(
      [
        ...AdventureIdeas.presets(t),
        for (final surprise in AdventureIdeas.surprises(t)) surprise.text,
      ],
      recent: recent,
      current: _themeController.text,
      random: random,
    );
    final lessons = _lessons(t);
    final lesson = lessons[random.nextInt(lessons.length)];
    await preferences.setStringList(
      AdventureIdeas.recentKey,
      AdventureIdeas.remember(recent, idea),
    );
    if (!mounted) return;
    setState(() {
      _themeController.text = idea;
      // A lesson the parent wrote or picked is theirs to change.
      final current = _moralController.text;
      if (current.trim().isEmpty || current == _surpriseLesson) {
        _moralController.text = lesson;
        _surpriseLesson = lesson;
      }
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

  Widget _filterChoices(AppLocalizations t) => _PictureChoices(
    children: [
      for (final filter in StoryFilter.values)
        _PictureChoice(
          key: ValueKey('filter-${filter.name}'),
          icon: filter.icon,
          label: filter.label(t),
          selected: _filters.contains(filter),
          onTap: () => _choose(() {
            if (!_filters.remove(filter)) _filters.add(filter);
          }),
        ),
    ],
  );

  /// Three feelings by picture; tapping the chosen one again gives it up.
  Widget _moodChoices(AppLocalizations t) => _PictureChoices(
    children: [
      for (final mood in StoryMood.values)
        _PictureChoice(
          key: ValueKey('story-mood-${mood.name}'),
          icon: switch (mood) {
            StoryMood.calm => AppIcon3D.themeMeadow,
            StoryMood.cheerful => AppIcon3D.sparkles,
            StoryMood.adventurous => AppIcon3D.rocket,
          },
          label: switch (mood) {
            StoryMood.calm => t.moodCalm,
            StoryMood.cheerful => t.moodCheerful,
            StoryMood.adventurous => t.moodAdventurous,
          },
          selected: _draft.mood == mood,
          onTap: () {
            if (!_draft.acceptsInput) return;
            setState(() => _draft = _draft.withMood(mood));
          },
        ),
    ],
  );

  Widget _lessonChoices(AppLocalizations t) => _PictureChoices(
    children: [
      for (final (index, lesson) in _lessons(t).indexed)
        _PictureChoice(
          key: ValueKey('lesson-$index'),
          icon: _lessonIcons[index],
          label: lesson,
          selected: _moralController.text == lesson,
          onTap: () => _choose(() => _moralController.text = lesson),
        ),
    ],
  );

  /// Pictures of [_lessons], in the same order.
  static const _lessonIcons = <AppIcon3D>[
    AppIcon3D.lessonKind,
    AppIcon3D.lessonShare,
    AppIcon3D.lessonBrave,
    AppIcon3D.lessonPatient,
    AppIcon3D.lessonGrateful,
  ];

  /// Applies one tapped choice, unless a story is already being written.
  void _choose(VoidCallback change) {
    if (_draft.isGenerating) return;
    setState(change);
  }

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

  /// Shows each amount as the page it makes, so it is chosen by looking.
  Widget _textAmountField(AppLocalizations text) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final amount in StoryTextAmount.values) ...<Widget>[
            if (amount != StoryTextAmount.values.first)
              const SizedBox(width: 10),
            Expanded(
              child: _TextAmountChoice(
                key: ValueKey<String>('story-text-${amount.name}'),
                amount: amount,
                label: switch (amount) {
                  StoryTextAmount.little => text.textLittle,
                  StoryTextAmount.some => text.textSome,
                  StoryTextAmount.lots => text.textLots,
                },
                sentences: _sentences(text, amount),
                selected: _draft.textAmount == amount,
                onTap: () {
                  if (!_draft.acceptsInput) return;
                  setState(() => _draft = _draft.withTextAmount(amount));
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _sentences(AppLocalizations text, StoryTextAmount amount) =>
      text.sentencesPerPage(amount.minimumSentences, amount.maximumSentences);

  Widget _summary(AppLocalizations t, ChildProfile hero) {
    final parts = [
      hero.nameIn(_draft.language),
      ..._filters.map((f) => f.label(t)),
      '${_draft.length.pageCount} ${t.pages}',
      _sentences(t, _draft.textAmount),
      _styleName(t, _draft.style),
      _storyLanguageName(t, _draft.language),
    ];
    final memoryLines = storyMemoryPreviewLines(t, _draft.memory);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: HeroFace(profile: hero, size: 46),
      title: Text(t.yourBook),
      subtitle: Text(
        [
          // Isolated, so a Latin name beside a number keeps its place in an
          // Arabic line.
          parts.map((part) => '\u2068$part\u2069').join(' · '),
          _themeController.text.trim(),
          _moralController.text.trim(),
          if (memoryLines.isNotEmpty) ...<String>[
            t.storyMemoryPreviewTitle,
            ...memoryLines,
          ],
          if (_draft.birthday != null) ...<String>[
            t.birthdayPreviewTitle,
            ...birthdayPreviewLines(t, _draft.birthday),
          ],
        ].where((item) => item.isNotEmpty).join('\n'),
      ),
    );
  }

  /// Keep the three original bridge styles. The hosted app offers nine.
  Widget _styleField(AppLocalizations text) {
    final styles = cloudBooks
        ? IllustrationStyle.values
        : IllustrationStyle.bridgeStyles;
    return LayoutBuilder(
      builder: (context, box) {
        final columns =
            box.maxWidth < 310 ||
                MediaQuery.textScalerOf(context).scale(14) > 20
            ? 2
            : 3;
        return Wrap(
          spacing: 10,
          runSpacing: 14,
          children: [
            for (final style in styles)
              SizedBox(
                width: (box.maxWidth - 10 * (columns - 1)) / columns,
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
          ],
        );
      },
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

  /// Whether a book is being made, even one started on an earlier visit.
  bool get _bookRunning {
    final jobs = ref.watch(generationQueueControllerProvider).value;
    return jobs?.any((job) => job.status == GenerationJobStatus.running) ??
        false;
  }

  /// Prevents duplicate generation and waits for the saved generator selection.
  Widget _writeButton(AppLocalizations text, {required bool generatorKnown}) {
    // A second book would stop the one being made, so wait for it.
    final blocked =
        !_draft.canWrite(generatorKnown: generatorKnown) || _bookRunning;
    return FilledButton.icon(
      key: const ValueKey<String>('story-submit'),
      onPressed: blocked ? null : _generateStory,
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      icon: _draft.isGenerating
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(AppIcons.sparkle),
      label: Text(text.writeTheStory),
    );
  }

  /// Validates the request, persists the generated draft, and opens its review.
  Future<void> _generateStory() async {
    if (!_formKey.currentState!.validate()) return;
    final submitted = _completedDraft();
    final hero = submitted.hero!;
    final gender = submitted.gender!;
    final consent = cloudBooks
        ? await CloudConsent.ask(
            context,
            ref,
            hero.id,
            hero.name,
            people: photoPeopleOf(
              ref.read(appControllerProvider).requireValue,
              hero.id,
              submitted.memory,
            ),
          )
        : null;
    if (!mounted || (cloudBooks && consent == null)) return;
    setState(() => _draft = submitted.withGenerating(running: true));
    final waiting = _queuedIds();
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
      // The request and its finished pages are saved: go to where it can be
      // carried on, because writing it again here would make a second book.
      if (_queuedIds().difference(waiting).isNotEmpty) {
        context.go('/generation');
      }
    }
  }

  /// The saved requests waiting right now.
  Set<String> _queuedIds() => <String>{
    for (final job
        in ref.read(generationQueueControllerProvider).value ??
            const <GenerationJob>[])
      job.id,
  };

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
            error is NewStoryLimitException
                ? newStoryActionLabel(
                    text,
                    error.allowance,
                    allowedLabel: text.newStory,
                  )
                : cloudFailureMessage(context, text, error) ??
                      localAiFailureMessage(text, error),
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
      IllustrationStyle.classicWatercolor => text.classicWatercolorStyle,
      IllustrationStyle.paperCutout => text.paperCutoutStyle,
      IllustrationStyle.coloredPencil => text.coloredPencilStyle,
      IllustrationStyle.cozy3d => text.cozy3dStyle,
      IllustrationStyle.scandinavian => text.scandinavianStyle,
      IllustrationStyle.arabicStorybook => text.arabicStorybookStyle,
    };
  }
}

/// The friendly pause shown instead of the questions at the reading limit.
class _ReadFirstPanel extends StatelessWidget {
  /// Creates the invitation for a child who has books waiting.
  const _ReadFirstPanel({required this.allowance});

  /// The refusal this panel explains, with the route that leads on.
  final NewStoryAllowance allowance;

  @override
  /// Says what to do next in a few words and offers the one button that does.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final readFirst = allowance.verdict == NewStoryVerdict.readFirst;
    return Card(
      key: const ValueKey<String>('story-read-first'),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              readFirst ? text.newStoryReadFirstTitle : text.newStoryGrownUp,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              readFirst ? text.newStoryReadFirstBody : text.newStoryGrownUpBody,
            ),
            const SizedBox(height: 18),
            NewStoryButton(allowance: allowance),
          ],
        ),
      ),
    );
  }
}

/// Back control, screen name, and generator identity for the request in hand.
class _StoryHeader extends StatelessWidget {
  /// Creates the header above an editable request.
  const _StoryHeader({
    required this.text,
    required this.usesLocalAi,
    required this.onBack,
  });

  final AppLocalizations text;
  final bool? usesLocalAi;
  final VoidCallback onBack;

  @override
  /// Keeps the title beside the pill naming the generator that will run.
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [Color.lerp(surfaces.night, accent, 0.42)!, surfaces.tile],
        ),
      ),
      child: Row(
        children: <Widget>[
          IconButton.filledTonal(
            onPressed: onBack,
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
}

/// Compact honest label for the generator this request will actually use.
///
/// Not shown in the Cloudflare build: a child does not need the name, and the
/// parent reads the whole notice before every single request in the consent
/// dialog.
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
    final notice = localAi ? text.localAiModeNotice : text.demoModeNotice;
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
                localAi ? AppIcons.localAi : AppIcons.demo,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                localAi ? text.localAiGeneratorLabel : text.demoGeneratorLabel,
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

/// Where the family is in the four questions, in pictures and in words.
class _StepProgress extends StatelessWidget {
  /// Creates the row with [step] as the question being asked.
  const _StepProgress({required this.step});

  final _StoryStep step;

  @override
  /// Lights every step reached so far and leaves the rest grey.
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final surfaces = AppSurfaces.of(context);
    return Semantics(
      label: AppLocalizations.of(
        context,
      ).storyStep(step.index + 1, _StoryStep.values.length),
      child: Row(
        children: <Widget>[
          for (final entry in _StoryStep.values) ...<Widget>[
            if (entry.index > 0)
              Expanded(
                child: Container(
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: entry.index <= step.index
                        ? accent
                        : surfaces.hairline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: entry.index <= step.index
                    ? accent.withValues(alpha: 0.22)
                    : surfaces.sunken,
                border: Border.all(
                  color: entry == step ? accent : surfaces.hairline,
                  width: 2.5,
                ),
              ),
              child: Icon3D(
                entry.icon,
                size: 30,
                dimmed: entry.index > step.index,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Picture tiles sized so that whole columns fill the available width.
class _PictureChoices extends StatelessWidget {
  /// Creates the grid around [children].
  const _PictureChoices({required this.children});

  final List<Widget> children;

  @override
  /// One row on a wide page; on a phone three across, or pairs for four, so
  /// no picture is left alone under the rest.
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final columns = box.maxWidth >= 560
            ? children.length
            : box.maxWidth < 300 || children.length == 4
            ? 2
            : 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final child in children)
              SizedBox(
                width: (box.maxWidth - gap * (columns - 1)) / columns,
                child: child,
              ),
          ],
        );
      },
    );
  }
}

/// One answer a child can pick by its picture before they can read its name.
class _PictureChoice extends StatelessWidget {
  /// Creates the tile for one answer.
  const _PictureChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final AppIcon3D icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  /// Says "chosen" the way every picker in My Kingdom does.
  Widget build(BuildContext context) {
    return KingdomChoice(
      selected: selected,
      label: label,
      showsLabel: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          children: <Widget>[
            Icon3D(icon, size: 48),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppTheme.light),
            ),
          ],
        ),
      ),
    );
  }
}

/// One amount of text, drawn as the lines it puts on a page.
class _TextAmountChoice extends StatelessWidget {
  /// Creates the tile for [amount].
  const _TextAmountChoice({
    required this.amount,
    required this.label,
    required this.sentences,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final StoryTextAmount amount;
  final String label;
  final String sentences;
  final bool selected;
  final VoidCallback onTap;

  @override
  /// A small page filling up, with the exact range for the parent underneath.
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final ink = selected
        ? Theme.of(context).colorScheme.primary
        : AppTheme.muted;
    return KingdomChoice(
      selected: selected,
      label: label,
      showsLabel: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          children: <Widget>[
            SizedBox(
              width: 48,
              height: 44,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var line = 1; line <= amount.minimumSentences; line++)
                    Container(
                      // The last line stops short, the way a paragraph does.
                      width: line == amount.minimumSentences ? 30 : 48,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 1.5),
                      decoration: BoxDecoration(
                        color: ink,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: styles.labelLarge?.copyWith(color: AppTheme.light),
            ),
            Text(
              sentences,
              textAlign: TextAlign.center,
              style: styles.bodySmall?.copyWith(color: AppTheme.muted),
            ),
          ],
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
          width: 124,
          constraints: const BoxConstraints(minHeight: 158),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.26)
                : AppSurfaces.of(context).sunken,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? accent : AppSurfaces.of(context).hairline,
              width: selected ? 3 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  HeroFace(profile: profile, size: 72),
                  if (selected)
                    PositionedDirectional(
                      end: -6,
                      bottom: -4,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: accent,
                        child: Icon(
                          AppIcons.approveStory,
                          size: 20,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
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
          width: 124,
          constraints: const BoxConstraints(minHeight: 158),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppSurfaces.of(context).hairline),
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

/// Tells a parent who returned to this page that a book is still being made.
///
/// Shows no picture or name, so a child who reaches this page sees nothing
/// from the unapproved draft.
class _BookInProgress extends StatelessWidget {
  /// Creates the notice with a way to the parent-only progress page.
  const _BookInProgress();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        key: const ValueKey<String>('book-in-progress'),
        leading: const CircularProgressIndicator(),
        title: Text(text.liveBookInProgress),
        trailing: TextButton(
          onPressed: () => context.go('/generation'),
          child: Text(text.liveSeeProgress),
        ),
      ),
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
