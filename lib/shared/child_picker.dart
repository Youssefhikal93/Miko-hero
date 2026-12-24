import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/hero_face.dart';
import 'package:miko_hero/shared/hero_label.dart';

/// Whose books or settings these are: one pill with the child's face and name.
///
/// With brothers and sisters it opens a list of them; an only child's pill
/// simply says whose books these are.
class ChildPicker extends StatelessWidget {
  /// Creates the pill for [selected] over the whole family.
  const ChildPicker({
    required this.profiles,
    required this.selected,
    required this.onSelected,
    this.keyPrefix = 'shelf-child',
    super.key,
  });

  /// Every child the family has, in the order the menu lists them.
  final List<ChildProfile> profiles;

  /// The child the pill is showing.
  final ChildProfile selected;

  /// Receives the id of the child the parent picked.
  final ValueChanged<String> onSelected;

  /// Prefix of the widget keys: `<prefix>-picker` and `<prefix>-<child id>`.
  final String keyPrefix;

  @override
  /// Lights the pill in the shown child's colour, whoever is reading.
  Widget build(BuildContext context) {
    final accent = AppTheme.accentOf(selected);
    final hasSiblings = profiles.length > 1;
    final pill = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(5, 5, 16, 5),
      decoration: ShapeDecoration(
        color: accent.withValues(alpha: 0.18),
        shape: StadiumBorder(side: BorderSide(color: accent, width: 2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _face(selected, 38),
          const SizedBox(width: 10),
          Flexible(child: _name(context, selected)),
          if (hasSiblings) ...<Widget>[
            const SizedBox(width: 4),
            Icon(AppIcons.dropdownClosed, color: accent),
          ],
        ],
      ),
    );
    if (!hasSiblings) return pill;
    return PopupMenuButton<String>(
      key: ValueKey<String>('$keyPrefix-picker'),
      tooltip: AppLocalizations.of(context).chooseHero,
      borderRadius: BorderRadius.circular(999),
      position: PopupMenuPosition.under,
      initialValue: selected.id,
      onSelected: onSelected,
      itemBuilder: (context) => <PopupMenuEntry<String>>[
        for (final profile in profiles)
          PopupMenuItem<String>(
            key: ValueKey<String>('$keyPrefix-${profile.id}'),
            value: profile.id,
            height: 56,
            child: Row(
              children: <Widget>[
                _face(profile, 38),
                const SizedBox(width: 12),
                Expanded(child: _name(context, profile)),
              ],
            ),
          ),
      ],
      child: pill,
    );
  }

  Widget _face(ChildProfile profile, double size) {
    final accent = AppTheme.accentOf(profile);
    return HeroFace(
      profile: profile,
      size: size,
      accent: accent,
      background: accent.withValues(alpha: 0.22),
    );
  }

  Widget _name(BuildContext context, ChildProfile profile) {
    return Text(
      context.heroDisplayLabel(profile),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}
