import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/new_story_allowance.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/features/settings/parent_access_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/parent_gated_action.dart';

/// The Settings row that sets how many unread books pause new stories.
///
/// Changing it goes through the parent gate. That gate lets everyone in while
/// no PIN exists, which is right for opening Settings but wrong here: with no
/// PIN a child could lift the limit, so the row asks for a PIN to be created
/// first instead of opening the choices.
class UnreadLimitSettingsCard extends ConsumerWidget {
  /// Creates the row inside the already protected Safety group.
  const UnreadLimitSettingsCard({super.key});

  @override
  /// Shows the current limit and opens the choices behind the PIN.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final limit =
        ref.watch(appControllerProvider).value?.unreadStoryLimit ??
        defaultUnreadStoryLimit;
    return Card(
      child: ListTile(
        key: const ValueKey<String>('settings-unread-limit'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: const Icon(AppIcons.stories),
        title: Text(text.unreadLimitTitle),
        subtitle: Text(
          '${text.unreadLimitValue(limit)}\n'
          '${text.unreadLimitBody}',
        ),
        isThreeLine: true,
        trailing: const Icon(AppIcons.forward),
        onTap: () => _change(context, ref, limit),
      ),
    );
  }

  /// Asks for the PIN, then for the new number, then saves it.
  Future<void> _change(BuildContext context, WidgetRef ref, int current) async {
    final access = await ref.read(parentAccessControllerProvider.future);
    if (!context.mounted) return;
    if (!access.isConfigured) {
      await showDialog<void>(
        context: context,
        builder: (context) => const _PinFirstDialog(),
      );
      return;
    }
    await runParentGatedAction<int, void>(
      context,
      ref,
      confirm: (context) => showDialog<int>(
        context: context,
        builder: (context) => _LimitChoiceDialog(current: current),
      ),
      run: (context, limit) =>
          ref.read(libraryTransactionProvider).setUnreadStoryLimit(limit),
      report: (text, _) => null,
    );
  }
}

/// Explains that a parent PIN has to exist before this can change.
class _PinFirstDialog extends StatelessWidget {
  /// Creates the guidance dialog.
  const _PinFirstDialog();

  @override
  /// Points at the PIN card on the same page rather than offering a bypass.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(text.unreadLimitNoPinTitle),
      content: Text(text.unreadLimitNoPinBody),
      actions: <Widget>[
        FilledButton(
          key: const ValueKey<String>('unread-limit-pin-first-ok'),
          onPressed: () => context.pop(),
          child: Text(text.continueAction),
        ),
      ],
    );
  }
}

/// The six allowed limits, one tap each.
class _LimitChoiceDialog extends StatelessWidget {
  /// Creates the choice list with [current] marked.
  const _LimitChoiceDialog({required this.current});

  /// The limit saved now.
  final int current;

  @override
  /// Lists Off and the counts, answering with the tapped one.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(text.unreadLimitChooseTitle),
      children: <Widget>[
        for (final choice in unreadStoryLimitChoices)
          ListTile(
            key: ValueKey<String>('unread-limit-$choice'),
            selected: choice == current,
            trailing: choice == current
                ? const Icon(AppIcons.selectedLanguage)
                : null,
            title: Text(text.unreadLimitValue(choice)),
            onTap: () => context.pop(choice),
          ),
      ],
    );
  }
}
