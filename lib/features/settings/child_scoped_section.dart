import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/child_picker.dart';
import 'package:miko_hero/shared/empty_state.dart';

/// A setting that is saved per child, shown for one child at a time.
///
/// With one child the controls simply appear. With several, the shelf's child
/// pill comes first so a parent says whose choices they are changing; it starts
/// on the child who is active in the app. Both Settings pages that hold
/// per-child choices use this, so the two ask the question the same way.
class ChildScopedSection extends StatefulWidget {
  /// Creates the section over every child in [profiles].
  const ChildScopedSection({
    required this.profiles,
    required this.builder,
    this.initialProfileId,
    this.keyPrefix = 'settings-child',
    super.key,
  });

  /// Every child the family has.
  final List<ChildProfile> profiles;

  /// Child the pill starts on; the first child when absent or unknown.
  final String? initialProfileId;

  /// Prefix of the picker's widget keys.
  final String keyPrefix;

  /// Builds the controls for the chosen child.
  final Widget Function(BuildContext context, ChildProfile profile) builder;

  @override
  /// Keeps the parent's choice of child while the page rebuilds.
  State<ChildScopedSection> createState() => _ChildScopedSectionState();
}

/// Remembers which child the parent picked.
class _ChildScopedSectionState extends State<ChildScopedSection> {
  String? _pickedId;

  /// The picked child if still present, else the initial one, else the first.
  ChildProfile? get _chosen {
    for (final id in <String?>[_pickedId, widget.initialProfileId]) {
      for (final profile in widget.profiles) {
        if (profile.id == id) return profile;
      }
    }
    return widget.profiles.firstOrNull;
  }

  @override
  /// Shows the empty state, the controls, or the pill above the controls.
  Widget build(BuildContext context) {
    final chosen = _chosen;
    if (chosen == null) {
      final text = AppLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: EmptyState(
          icon: AppIcons.heroPortrait,
          title: text.settingsNoHeroes,
          action: FilledButton.icon(
            onPressed: () => context.go('/profiles/new'),
            icon: const Icon(AppIcons.addHero),
            label: Text(text.setUpProfile),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.profiles.length > 1) ...<Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ChildPicker(
              keyPrefix: widget.keyPrefix,
              profiles: widget.profiles,
              selected: chosen,
              onSelected: (id) => setState(() => _pickedId = id),
            ),
          ),
          const SizedBox(height: 16),
        ],
        widget.builder(context, chosen),
      ],
    );
  }
}
