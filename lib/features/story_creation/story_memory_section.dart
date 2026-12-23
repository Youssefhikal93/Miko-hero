import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/accent_choice_chip.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// Names one supporting-person role in the parent's language.
String storyPersonRoleLabel(AppLocalizations t, StoryPersonRole role) {
  return switch (role) {
    StoryPersonRole.mother => t.personRoleMother,
    StoryPersonRole.father => t.personRoleFather,
    StoryPersonRole.sister => t.personRoleSister,
    StoryPersonRole.brother => t.personRoleBrother,
    StoryPersonRole.grandmother => t.personRoleGrandmother,
    StoryPersonRole.grandfather => t.personRoleGrandfather,
    StoryPersonRole.friend => t.personRoleFriend,
  };
}

/// The lines that say exactly which memory details go into the request.
///
/// Empty when nothing was added, so a plain request shows nothing extra.
List<String> storyMemoryPreviewLines(AppLocalizations t, StoryMemory memory) {
  return <String>[
    if (memory.event.isNotEmpty) t.storyMemoryPreviewEvent(memory.event),
    if (memory.object.isNotEmpty) t.storyMemoryPreviewObject(memory.object),
    for (final person in memory.people)
      person.name.isEmpty
          ? storyPersonRoleLabel(t, person.role)
          : t.storyMemoryPreviewPerson(
              person.name,
              storyPersonRoleLabel(t, person.role),
            ),
  ];
}

/// "Who comes along?": tap the people who join the adventure, each with an
/// optional name. Nobody is chosen at first. Create it with a key that names
/// the child, so choosing another child starts it empty.
class StoryPeopleChoices extends StatefulWidget {
  /// Creates the choices; [onChanged] gets the chosen people on every edit.
  const StoryPeopleChoices({
    required this.onChanged,
    this.initial = const <StoryPerson>[],
    this.enabled = true,
    super.key,
  });

  /// Receives the chosen people, in the order of [StoryPersonRole.values].
  final ValueChanged<List<StoryPerson>> onChanged;

  /// Who is chosen to start with, so leaving the step and returning keeps it.
  final List<StoryPerson> initial;

  /// Whether the chips and fields accept input.
  final bool enabled;

  @override
  State<StoryPeopleChoices> createState() => _StoryPeopleChoicesState();
}

class _StoryPeopleChoicesState extends State<StoryPeopleChoices> {
  final _names = <StoryPersonRole, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final person in widget.initial) {
      _names[person.role] = TextEditingController(text: person.name);
    }
  }

  @override
  void dispose() {
    for (final controller in _names.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged([
      for (final role in StoryPersonRole.values)
        if (_names[role] case final name?)
          StoryPerson(role: role, name: name.text),
    ]);
  }

  void _toggle(StoryPersonRole role) {
    final chosen = _names.remove(role);
    if (chosen != null) {
      chosen.dispose();
    } else if (_names.length < StoryMemory.maximumPeople) {
      _names[role] = TextEditingController();
    }
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final full = _names.length >= StoryMemory.maximumPeople;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          t.storyMemoryPeople,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final role in StoryPersonRole.values)
              AccentChoiceChip(
                key: ValueKey<String>('story-person-${role.name}'),
                label: Text(storyPersonRoleLabel(t, role)),
                selected: _names.containsKey(role),
                onSelected:
                    widget.enabled && (!full || _names.containsKey(role))
                    ? () => _toggle(role)
                    : null,
              ),
          ],
        ),
        for (final entry in _names.entries)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextField(
              key: ValueKey<String>('story-person-name-${entry.key.name}'),
              controller: entry.value,
              enabled: widget.enabled,
              maxLength: StoryMemory.maximumNameLength,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => _changed(),
              decoration: InputDecoration(
                counterText: '',
                labelText:
                    '${storyPersonRoleLabel(t, entry.key)} · ${t.storyMemoryName}',
              ),
            ),
          ),
      ],
    );
  }
}

/// One optional, collapsed section for a real event and a favourite object.
/// Create it with a key that names the child, so choosing another child starts
/// it empty.
class StoryMemorySection extends StatefulWidget {
  /// Creates the section; [onChanged] gets the cleaned texts on every edit.
  const StoryMemorySection({
    required this.onChanged,
    this.event = '',
    this.object = '',
    this.enabled = true,
    super.key,
  });

  /// Receives the event and the object after each edit.
  final void Function(String event, String object) onChanged;

  /// What the fields start with, so leaving the step and coming back keeps it.
  final String event;

  /// The favourite object the field starts with.
  final String object;

  /// Whether the fields accept input.
  final bool enabled;

  @override
  State<StoryMemorySection> createState() => _StoryMemorySectionState();
}

class _StoryMemorySectionState extends State<StoryMemorySection> {
  late final _event = TextEditingController(text: widget.event);
  late final _object = TextEditingController(text: widget.object);

  @override
  void dispose() {
    _event.dispose();
    _object.dispose();
    super.dispose();
  }

  void _changed() => widget.onChanged(_event.text, _object.text);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Theme(
      // The tile draws its own divider lines; the form already has spacing.
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const ValueKey<String>('story-memory'),
        initiallyExpanded: widget.event.isNotEmpty || widget.object.isNotEmpty,
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: const Icon(AppIcons.heroFamily),
        title: Text(t.storyMemoryTitle, style: theme.textTheme.titleMedium),
        children: <Widget>[
          Text(
            t.storyMemoryIntro,
            style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.muted),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey<String>('story-memory-event'),
            controller: _event,
            enabled: widget.enabled,
            maxLength: StoryMemory.maximumEventLength,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => _changed(),
            decoration: InputDecoration(
              counterText: '',
              labelText: t.storyMemoryEvent,
              hintText: t.storyMemoryEventHint,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey<String>('story-memory-object'),
            controller: _object,
            enabled: widget.enabled,
            maxLength: StoryMemory.maximumObjectLength,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => _changed(),
            decoration: InputDecoration(
              counterText: '',
              labelText: t.storyMemoryObject,
              hintText: t.storyMemoryObjectHint,
            ),
          ),
        ],
      ),
    );
  }
}
