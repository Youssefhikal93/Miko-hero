import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/new_story_allowance.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/duo_icon.dart';

/// The words a new-story action carries for [allowance].
String newStoryActionLabel(
  AppLocalizations text,
  NewStoryAllowance allowance, {
  required String allowedLabel,
}) {
  return switch (allowance.verdict) {
    NewStoryVerdict.allowed => allowedLabel,
    NewStoryVerdict.readFirst => text.newStoryReadFirst,
    NewStoryVerdict.parentToCheck => text.newStoryGrownUp,
  };
}

/// One wide, solid, rounded action that starts a story, or invites a read.
///
/// Deliberately not a card: no glass, no border, no cover. A book is a picture
/// in a frame; this is the one flat coloured button on the page. At the
/// reading limit it stays in place and leads to the suggested book instead,
/// and to the parent's review page when only drafts are left.
class NewStoryButton extends StatelessWidget {
  /// Creates the action for one child's [allowance].
  const NewStoryButton({required this.allowance, super.key});

  /// Whether the child may start a story, and where to go if not.
  final NewStoryAllowance allowance;

  /// Height of the button, a comfortable target for a child's hand.
  static const double height = 76;

  @override
  /// Paints a stadium in the accent colour with the wand and the words.
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = AppLocalizations.of(context);
    final label = newStoryActionLabel(
      text,
      allowance,
      allowedLabel: text.newStory,
    );
    final Widget icon = allowance.isAllowed
        ? DuoIcon(
            AppDuoIcon.create,
            size: 36,
            base: AppTheme.light,
            detail: colors.onPrimary,
          )
        : Icon(
            allowance.verdict == NewStoryVerdict.readFirst
                ? AppIcons.stories
                : AppIcons.factCheck,
            size: 34,
            color: colors.onPrimary,
          );
    void open() => context.go(allowance.route);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: open,
      child: Material(
        color: colors.primary,
        shape: const StadiumBorder(),
        child: InkWell(
          key: const ValueKey<String>('home-new-story'),
          customBorder: const StadiumBorder(),
          onTap: open,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: height),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 28, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  icon,
                  const SizedBox(width: 14),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
