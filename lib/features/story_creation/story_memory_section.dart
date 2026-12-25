import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/features/family_members/family_members_page.dart';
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
    StoryPersonRole.other => t.familyRoleOther,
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

/// Opens the editor for a story person and returns them as saved, or null.
///
/// [memberId] names a saved person to change; without it a new person is
/// saved, starting from [role] and [name].
typedef EditStoryPerson =
    Future<StoryCompanion?> Function({
      String? memberId,
      StoryPersonRole? role,
      String name,
    });

/// The [EditStoryPerson] of a story about [childId]: the parent-gated member
/// editor, opened over the story being made.
EditStoryPerson storyPersonEditor(
  BuildContext context,
  WidgetRef ref,
  String childId,
) {
  return ({memberId, role, name = ''}) async {
    FamilyMember? member;
    if (memberId != null) {
      final members = ref.read(appControllerProvider).value?.familyMembers;
      for (final saved in members ?? const <FamilyMember>[]) {
        if (saved.id == memberId) member = saved;
      }
      if (member == null) return null;
    }
    final id = await showFamilyMemberEditor(
      context,
      ref,
      member: member,
      role: FamilyMemberRole.fromName(role?.name),
      name: name.trim(),
    );
    if (id == null || !context.mounted) return null;
    final state = ref.read(appControllerProvider).requireValue;
    return findStoryCompanion(
      childId: childId,
      companionId: id,
      members: state.familyMembers,
      profiles: state.profiles,
    );
  };
}

/// "Who comes along?": tap the saved people and the hero's brothers and
/// sisters, or add anybody else by role. Nobody is chosen at first. Up to
/// [StoryMemory.maximumPeople] people can come, and several may share a role
/// (two sisters). A parent can save a person or give one a photo from here;
/// that person is then chosen. Create it with a key that names the child, so
/// choosing another child starts it empty.
class StoryPeopleChoices extends StatefulWidget {
  /// Creates the choices; [onChanged] gets the chosen people on every edit.
  const StoryPeopleChoices({
    required this.onChanged,
    this.initial = const <StoryPerson>[],
    this.companions = const <StoryCompanion>[],
    this.onEditPerson,
    this.enabled = true,
    super.key,
  });

  /// Receives the chosen people, in the order they were chosen.
  final ValueChanged<List<StoryPerson>> onChanged;

  /// Who is chosen to start with, so leaving the step and returning keeps it.
  final List<StoryPerson> initial;

  /// Saved people and the hero's brothers and sisters, shown first.
  final List<StoryCompanion> companions;

  /// Lets a parent save a person or change one; null hides those actions.
  final EditStoryPerson? onEditPerson;

  /// Whether the choices and fields accept input.
  final bool enabled;

  @override
  State<StoryPeopleChoices> createState() => _StoryPeopleChoicesState();
}

/// One chosen person: a saved one (with an id) or one told by role.
class _Pick {
  _Pick.saved(StoryCompanion companion, this.role)
    : memberId = companion.id,
      name = null,
      savedName = companion.name;

  _Pick.byRole(this.role, String text)
    : memberId = null,
      name = TextEditingController(text: text),
      savedName = '';

  final StoryPersonRole role;
  final String? memberId;
  final TextEditingController? name;
  final String savedName;

  StoryPerson toPerson() => StoryPerson(
    role: role,
    name: name?.text ?? savedName,
    memberId: memberId,
  );
}

class _StoryPeopleChoicesState extends State<StoryPeopleChoices> {
  final _picks = <_Pick>[];

  /// Whether the editor is open, so a double tap never opens a second one.
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    for (final person in widget.initial) {
      final id = person.memberId;
      final companion = id == null ? null : _companion(id);
      // A person who is no longer saved comes back as words only.
      _picks.add(
        companion == null
            ? _Pick.byRole(person.role, person.name)
            : _Pick.saved(companion, person.role),
      );
    }
  }

  StoryCompanion? _companion(String id) {
    for (final companion in widget.companions) {
      if (companion.id == id) return companion;
    }
    return null;
  }

  @override
  void didUpdateWidget(StoryPeopleChoices oldWidget) {
    super.didUpdateWidget(oldWidget);
    final gone = _picks.where(
      (pick) => pick.memberId != null && _companion(pick.memberId!) == null,
    );
    if (gone.isEmpty) return;
    _picks.removeWhere(gone.contains);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _changed();
    });
  }

  @override
  void dispose() {
    for (final pick in _picks) {
      pick.name?.dispose();
    }
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged(<StoryPerson>[for (final pick in _picks) pick.toPerson()]);
  }

  bool get _full => _picks.length >= StoryMemory.maximumPeople;

  void _toggleSaved(StoryCompanion companion) {
    final at = _picks.indexWhere((pick) => pick.memberId == companion.id);
    if (at >= 0) {
      _picks.removeAt(at);
    } else if (!_full) {
      _picks.add(_Pick.saved(companion, companion.storyRole));
    }
    _changed();
  }

  void _addByRole(StoryPersonRole role) {
    if (_full) return;
    _picks.add(_Pick.byRole(role, ''));
    _changed();
  }

  /// Opens the editor for a role-told [pick], a saved [companion], or a new
  /// person. Whoever is saved takes the place they had, or comes along when
  /// there is room.
  Future<void> _edit({_Pick? pick, StoryCompanion? companion}) async {
    final edit = widget.onEditPerson;
    if (edit == null || _editing) return;
    _editing = true;
    final StoryCompanion? saved;
    try {
      saved = await edit(
        memberId: companion?.id,
        role: pick?.role,
        name: pick?.name?.text ?? '',
      );
    } finally {
      _editing = false;
    }
    if (saved == null || !mounted) return;
    final person = saved;
    final at = _picks.indexWhere(
      (p) => identical(p, pick) || p.memberId == person.id,
    );
    if (at >= 0) {
      final before = _picks[at];
      _picks[at] = _Pick.saved(person, person.storyRole);
      before.name?.dispose();
    } else if (!_full) {
      _picks.add(_Pick.saved(person, person.storyRole));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(
              context,
            ).storyPeopleFull(StoryMemory.maximumPeople, person.name),
          ),
        ),
      );
    }
    _changed();
  }

  void _remove(_Pick pick) {
    _picks.remove(pick);
    pick.name?.dispose();
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final seen = <StoryPersonRole, int>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          t.storyMemoryPeople,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (widget.companions.isNotEmpty) ...<Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final companion in widget.companions)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _SavedPersonTile(
                      key: ValueKey<String>(
                        'story-person-saved-${companion.id}',
                      ),
                      companion: companion,
                      selected: _picks.any((p) => p.memberId == companion.id),
                      onTap:
                          widget.enabled &&
                              (!_full ||
                                  _picks.any((p) => p.memberId == companion.id))
                          ? () => _toggleSaved(companion)
                          : null,
                    ),
                    // A sibling's photo belongs to their own profile.
                    if (widget.onEditPerson != null &&
                        !companion.isChildProfile)
                      _photoAction(t, companion),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            t.storyMemoryOthers,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final role in StoryPersonRole.values)
              if (role != StoryPersonRole.other)
                AccentChoiceChip(
                  key: ValueKey<String>('story-person-${role.name}'),
                  label: Text(_chipLabel(t, role)),
                  selected: _picks.any(
                    (p) => p.memberId == null && p.role == role,
                  ),
                  onSelected: widget.enabled && !_full
                      ? () => _addByRole(role)
                      : null,
                ),
          ],
        ),
        for (final pick in _picks)
          if (pick.name case final name?)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _roleField(t, pick, name, seen),
            ),
        if (widget.onEditPerson != null) ...<Widget>[
          const SizedBox(height: 4),
          TextButton.icon(
            key: const ValueKey<String>('story-person-add'),
            onPressed: widget.enabled ? _edit : null,
            icon: const Icon(AppIcons.addHero),
            label: Text(t.storyMemoryAddPerson),
          ),
        ],
      ],
    );
  }

  /// Beneath a saved person: invites a photo, or quietly offers a change.
  Widget _photoAction(AppLocalizations t, StoryCompanion companion) {
    final onPressed = widget.enabled ? () => _edit(companion: companion) : null;
    if (companion.photoBase64 != null) {
      return IconButton(
        key: ValueKey<String>('story-person-edit-${companion.id}'),
        tooltip: t.storyPersonEdit(companion.name),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onPressed,
        icon: const Icon(AppIcons.editHero, size: 20),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 148),
      child: TextButton.icon(
        key: ValueKey<String>('story-person-photo-${companion.id}'),
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        onPressed: onPressed,
        icon: const Icon(AppIcons.addPhoto, size: 20),
        label: Text(
          t.storyPersonAddPhoto,
          semanticsLabel: t.storyPersonAddPhotoOf(companion.name),
        ),
      ),
    );
  }

  String _chipLabel(AppLocalizations t, StoryPersonRole role) {
    final count = _picks
        .where((p) => p.memberId == null && p.role == role)
        .length;
    final label = storyPersonRoleLabel(t, role);
    return count > 1 ? '$label ×$count' : label;
  }

  Widget _roleField(
    AppLocalizations t,
    _Pick pick,
    TextEditingController name,
    Map<StoryPersonRole, int> seen,
  ) {
    final nth = seen.update(pick.role, (n) => n + 1, ifAbsent: () => 1);
    final suffix = nth == 1 ? '' : '-$nth';
    final label = storyPersonRoleLabel(t, pick.role);
    final field = TextField(
      key: ValueKey<String>('story-person-name-${pick.role.name}$suffix'),
      controller: name,
      enabled: widget.enabled,
      maxLength: StoryMemory.maximumNameLength,
      textCapitalization: TextCapitalization.words,
      onChanged: (_) => _changed(),
      decoration: InputDecoration(
        counterText: '',
        labelText: '$label · ${t.storyMemoryName}',
        suffixIcon: IconButton(
          key: ValueKey<String>('story-person-remove-${pick.role.name}$suffix'),
          tooltip: t.storyMemoryRemovePerson(label),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: widget.enabled ? () => _remove(pick) : null,
          icon: const Icon(AppIcons.close),
        ),
      ),
    );
    if (widget.onEditPerson == null) return field;
    final typed = name.text.trim();
    // Outlined, so several of these never outshine the way on.
    final addPhoto = OutlinedButton.icon(
      key: ValueKey<String>('story-person-photo-${pick.role.name}$suffix'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      onPressed: widget.enabled ? () => _edit(pick: pick) : null,
      icon: const Icon(AppIcons.addPhoto),
      label: Text(
        t.storyPersonAddPhoto,
        semanticsLabel: t.storyPersonAddPhotoOf(typed.isEmpty ? label : typed),
      ),
    );
    // Beside the name where there is room for both, else beneath it.
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth >= MediaQuery.textScalerOf(context).scale(440)
          ? Row(
              children: <Widget>[
                Expanded(child: field),
                const SizedBox(width: 12),
                addPhoto,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[field, const SizedBox(height: 8), addPhoto],
            ),
    );
  }
}

/// A saved person as a tappable avatar with their name.
class _SavedPersonTile extends StatelessWidget {
  const _SavedPersonTile({
    required this.companion,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final StoryCompanion companion;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: companion.name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 88, maxWidth: 104),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? colors.primary : Colors.transparent,
                      width: 4,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: MemberAvatar(
                      photoBase64: companion.photoBase64,
                      size: 64,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  companion.name,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w800 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
