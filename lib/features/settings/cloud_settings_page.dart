import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/features/settings/cloud_access_controller.dart';
import 'package:miko_hero/features/settings/cloud_password_form.dart';
import 'package:miko_hero/features/settings/settings_group_page.dart';
import 'package:miko_hero/features/settings/settings_summaries.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// The family password an Android or iPhone app makes stories with.
class CloudSettingsPage extends ConsumerWidget {
  /// Creates the routed family password group.
  const CloudSettingsPage({super.key});

  @override
  /// Says plainly when a password would not help: in a browser, or in a build
  /// without a Worker address.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    if (!ref.watch(nativeCloudProvider)) {
      return SettingsGroupPage(
        title: text.cloudPasswordTitle,
        subtitle: text.cloudPasswordWebsite,
        children: const <Widget>[],
      );
    }
    final access = ref.watch(cloudAccessControllerProvider).value;
    final canEnter = access != null && access != CloudAccess.noAddress;
    return SettingsGroupPage(
      title: text.cloudPasswordTitle,
      subtitle: access == CloudAccess.noAddress ? null : text.cloudPasswordBody,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  cloudAccessSummary(text, access),
                  key: const ValueKey<String>('cloud-access-status'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (access == CloudAccess.noAddress) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(text.cloudNoAddressBody),
                ],
                if (canEnter) ...<Widget>[
                  const SizedBox(height: 18),
                  CloudPasswordForm(
                    onAccepted: () => ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(text.cloudPasswordSaved)),
                      ),
                  ),
                ],
                if (canEnter && access != CloudAccess.missing) ...<Widget>[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    key: const ValueKey<String>('cloud-password-forget'),
                    onPressed: () => _forget(context, ref),
                    icon: const Icon(AppIcons.delete),
                    label: Text(text.cloudPasswordForget),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _forget(BuildContext context, WidgetRef ref) async {
    final failed = AppLocalizations.of(context).somethingWentWrong;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(cloudAccessControllerProvider.notifier).forget();
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
