import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/features/family_members/family_members_controller.dart';
import 'package:miko_hero/features/profile/face_framer.dart';
import 'package:miko_hero/features/settings/settings_group_page.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';
import 'package:miko_hero/shared/empty_state.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// Names a role in the interface language.
String familyRoleLabel(AppLocalizations text, FamilyMemberRole role) {
  return switch (role) {
    FamilyMemberRole.mother => text.familyRoleMother,
    FamilyMemberRole.father => text.familyRoleFather,
    FamilyMemberRole.sister => text.familyRoleSister,
    FamilyMemberRole.brother => text.familyRoleBrother,
    FamilyMemberRole.grandmother => text.familyRoleGrandmother,
    FamilyMemberRole.grandfather => text.familyRoleGrandfather,
    FamilyMemberRole.friend => text.familyRoleFriend,
    FamilyMemberRole.other => text.familyRoleOther,
  };
}

/// Opens the editor sheet for a new person or for the saved [member], and
/// returns the id of the person the parent saved.
///
/// [role] and [name] fill in a new person. Null when nothing was saved: the
/// parent closed the sheet, deleted the person, did not unlock the parent area
/// (nothing is asked when it is already open), or the household already saved
/// [maximumFamilyMembers] people, which a message says.
Future<String?> showFamilyMemberEditor(
  BuildContext context,
  WidgetRef ref, {
  FamilyMember? member,
  FamilyMemberRole? role,
  String name = '',
}) async {
  final saved = ref.read(appControllerProvider).value?.familyMembers.length;
  if (member == null && (saved ?? 0) >= maximumFamilyMembers) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).familyMemberLimit(maximumFamilyMembers),
        ),
      ),
    );
    return null;
  }
  if (!await requestParentAccess(context, ref) || !context.mounted) return null;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _MemberEditor(member: member, role: role, name: name),
  );
}

/// Settings page where a parent saves the people who can join a story.
class FamilyMembersPage extends ConsumerWidget {
  /// Creates the routed family members page.
  const FamilyMembersPage({super.key});

  @override
  /// Waits for the family to load, then lists the saved people.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) => _FamilyMembers(state: snapshot),
    );
  }
}

class _FamilyMembers extends ConsumerWidget {
  const _FamilyMembers({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final members = state.familyMembers;
    return SettingsGroupPage(
      title: text.familyPeopleTitle,
      subtitle: text.familyPeopleBody,
      children: <Widget>[
        if (members.isEmpty)
          EmptyState(
            icon: AppIcons.heroFamily,
            title: text.familyPeopleEmptyTitle,
            body: text.familyPeopleEmptyBody,
          )
        else
          for (final member in members)
            _MemberCard(
              member: member,
              onTap: () => showFamilyMemberEditor(context, ref, member: member),
            ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey<String>('family-member-add'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => showFamilyMemberEditor(context, ref),
          icon: const Icon(AppIcons.addHero),
          label: Text(text.addFamilyMember),
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, required this.onTap});

  final FamilyMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        key: ValueKey<String>('family-member-${member.id}'),
        minVerticalPadding: 12,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: MemberAvatar(photoBase64: member.photoBase64, size: 60),
        title: Text(
          member.name,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(familyRoleLabel(text, member.role)),
        trailing: const Icon(AppIcons.editHero),
        onTap: onTap,
      ),
    );
  }
}

/// A round photo of a saved person, or a plain figure when there is none.
class MemberAvatar extends StatelessWidget {
  /// Creates an avatar of [size] logical pixels.
  const MemberAvatar({
    required this.photoBase64,
    required this.size,
    super.key,
  });

  /// Stored photo, or null for the placeholder.
  final String? photoBase64;

  /// Width and height.
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = photoBase64;
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: photo == null
            ? ColoredBox(
                color: AppTheme.mediaWell,
                child: Icon(
                  AppIcons.heroSilhouette,
                  size: size * 0.6,
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            : Image.memory(
                base64Decode(photo),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: AppTheme.mediaWell),
              ),
      ),
    );
  }
}

/// Bottom sheet that adds a person or edits one, photo included. Closes with
/// the saved person's id.
class _MemberEditor extends ConsumerStatefulWidget {
  const _MemberEditor({required this.member, this.role, this.name = ''});

  final FamilyMember? member;

  /// Role and name a new person starts with.
  final FamilyMemberRole? role;
  final String name;

  @override
  ConsumerState<_MemberEditor> createState() => _MemberEditorState();
}

class _MemberEditorState extends ConsumerState<_MemberEditor> {
  final _picker = ImagePicker();
  final _nameFocus = FocusNode();
  late final TextEditingController _name;
  late final TextEditingController _looks;
  late FamilyMemberRole _role;
  String? _photo;
  FaceFrame? _frame;
  bool _nameMissing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    _name = TextEditingController(text: member?.name ?? widget.name);
    _looks = TextEditingController(text: member?.looks ?? '');
    _role = member?.role ?? widget.role ?? FamilyMemberRole.mother;
    _photo = member?.photoBase64;
    _frame = member?.faceFrame;
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    _looks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(child: MemberAvatar(photoBase64: _photo, size: 112)),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.tonalIcon(
                  key: const ValueKey<String>('family-member-photo-pick'),
                  style: _largeButton,
                  onPressed: _pickPhoto,
                  icon: const Icon(AppIcons.photoLibrary),
                  label: Text(
                    _photo == null ? text.choosePhoto : text.replacePhoto,
                  ),
                ),
                if (_photo != null)
                  TextButton.icon(
                    key: const ValueKey<String>('family-member-photo-remove'),
                    style: _largeButton,
                    onPressed: () => setState(() {
                      _photo = null;
                      _frame = null;
                    }),
                    icon: const Icon(AppIcons.delete),
                    label: Text(text.removePhoto),
                  ),
                if (_photo != null)
                  TextButton.icon(
                    key: const ValueKey<String>('family-member-frame'),
                    style: _largeButton,
                    onPressed: _frameFace,
                    icon: const Icon(AppIcons.heroSilhouette),
                    label: Text(text.frameFaceButton),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              text.familyMemberPhotoNote,
              textAlign: TextAlign.center,
              style: AppTheme.caption,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey<String>('family-member-name'),
              controller: _name,
              focusNode: _nameFocus,
              maxLength: maximumFamilyMemberNameLength,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: text.familyMemberName,
                errorText: _nameMissing ? text.familyMemberNameRequired : null,
              ),
              onChanged: (_) {
                if (_nameMissing) setState(() => _nameMissing = false);
              },
            ),
            const SizedBox(height: 8),
            Text(
              text.familyMemberRole,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final role in FamilyMemberRole.values)
                  ChoiceChip(
                    key: ValueKey<String>('family-role-${role.name}'),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(familyRoleLabel(text, role)),
                    selected: role == _role,
                    onSelected: (_) => setState(() => _role = role),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey<String>('family-member-looks'),
              controller: _looks,
              maxLength: maximumFamilyMemberLooksLength,
              decoration: InputDecoration(
                labelText: text.familyMemberLooks,
                hintText: text.familyMemberLooksHint,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey<String>('family-member-save'),
              style: _largeButton,
              onPressed: _saving ? null : _save,
              child: Text(text.familyMemberSave),
            ),
            if (widget.member != null) ...<Widget>[
              const SizedBox(height: 8),
              TextButton.icon(
                key: const ValueKey<String>('family-member-delete'),
                style: _largeButton,
                onPressed: _saving ? null : _confirmDelete,
                icon: const Icon(AppIcons.delete),
                label: Text(text.delete),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static final ButtonStyle _largeButton = ButtonStyle(
    minimumSize: WidgetStateProperty.all(const Size(48, 56)),
  );

  /// Reads a gallery image, shrinks it, and keeps it unsaved until Save.
  Future<void> _pickPhoto() async {
    final text = AppLocalizations.of(context);
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: familyMemberPhotoMaxSide,
        maxHeight: familyMemberPhotoMaxSide,
      );
      if (photo == null) return;
      final bytes = await photo.readAsBytes();
      if (bytes.length > maximumFamilyMemberPhotoBytes) {
        _message(text.photoTooLarge);
        return;
      }
      // A new photo has a new face: the old frame no longer fits it.
      if (mounted) {
        setState(() {
          _photo = base64Encode(bytes);
          _frame = null;
        });
      }
    } on Exception {
      _message(text.photoReadFailed);
    }
  }

  /// Lets the parent drag a square onto the face; closing keeps the old one.
  Future<void> _frameFace() async {
    final photo = _photo;
    if (photo == null) return;
    final frame = await showFaceFramer(context, photo, initial: _frame);
    if (frame != null && mounted) setState(() => _frame = frame);
  }

  Future<void> _save() async {
    final text = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) {
      setState(() => _nameMissing = true);
      // Brings the field into view, which may have scrolled off a phone.
      _nameFocus.requestFocus();
      return;
    }
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(familyMembersControllerProvider)
          .save(
            memberId: widget.member?.id,
            name: _name.text,
            role: _role,
            photoBase64: _photo,
            looks: _looks.text,
            faceFrame: _frame,
          );
      if (mounted) Navigator.of(context).pop(saved.id);
    } on FamilyMemberLimitException {
      _message(text.familyMemberLimit(maximumFamilyMembers));
    } on Exception {
      _message(text.familyMemberSaveFailed);
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _confirmDelete() async {
    final text = AppLocalizations.of(context);
    final member = widget.member!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.familyMemberDeleteTitle(member.name)),
        content: Text(text.familyMemberDeleteBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(text.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(text.confirmDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(familyMembersControllerProvider).delete(member.id);
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      _message(text.familyMemberSaveFailed);
    }
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
