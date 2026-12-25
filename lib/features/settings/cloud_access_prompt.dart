import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/features/settings/cloud_access_controller.dart';
import 'package:miko_hero/features/settings/cloud_password_form.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// Whether a request may go to the Worker, asking for the family password first
/// when an Android or iPhone app needs it.
///
/// Always true in a browser, which signs in by itself. The password is entered
/// in a dialog over the page, so a half-written story request is not lost.
/// Callers open the parent gate first.
Future<bool> ensureCloudAccess(BuildContext context, WidgetRef ref) async {
  if (!ref.read(nativeCloudProvider)) return true;
  final access = await ref.read(cloudAccessControllerProvider.future);
  if (access == CloudAccess.ready) return true;
  if (!context.mounted) return false;
  return await showDialog<bool>(
        context: context,
        builder: (context) => _CloudAccessDialog(access: access),
      ) ??
      false;
}

/// What stands between this app and a new story, in one sentence.
String _reason(AppLocalizations text, CloudAccess access) {
  return switch (access) {
    CloudAccess.noAddress => text.cloudNoAddressBody,
    CloudAccess.refused => text.cloudPasswordChanged,
    CloudAccess.missing || CloudAccess.ready => text.cloudPasswordNeeded,
  };
}

/// The name of the same thing, short enough for a heading.
String _heading(AppLocalizations text, CloudAccess access) {
  return access == CloudAccess.noAddress
      ? text.cloudNoAddressTitle
      : text.cloudPasswordTitle;
}

/// Asks for the password, or explains why this build has no use for one.
class _CloudAccessDialog extends StatelessWidget {
  const _CloudAccessDialog({required this.access});

  final CloudAccess access;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final canEnter = access != CloudAccess.noAddress;
    return AlertDialog(
      key: const ValueKey<String>('cloud-access-dialog'),
      scrollable: true,
      title: Text(_heading(text, access)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(_reason(text, access)),
          if (canEnter) ...<Widget>[
            const SizedBox(height: 16),
            CloudPasswordForm(onAccepted: () => Navigator.pop(context, true)),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            canEnter
                ? text.cancel
                : MaterialLocalizations.of(context).okButtonLabel,
          ),
        ),
      ],
    );
  }
}

/// Says on the way to a story that this app cannot make one yet, and why.
///
/// Draws nothing in a browser or once the password is saved.
class CloudAccessNotice extends ConsumerWidget {
  /// Creates the notice for the story and generation pages.
  const CloudAccessNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(nativeCloudProvider)) return const SizedBox.shrink();
    final access = ref.watch(cloudAccessControllerProvider).value;
    if (access == null || access == CloudAccess.ready) {
      return const SizedBox.shrink();
    }
    final text = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Card(
        key: const ValueKey<String>('cloud-access-notice'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                _heading(text, access),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(_reason(text, access)),
              if (access != CloudAccess.noAddress) ...<Widget>[
                const SizedBox(height: 14),
                FilledButton.tonalIcon(
                  key: const ValueKey<String>('cloud-access-enter'),
                  onPressed: () => _enter(context, ref),
                  icon: const Icon(AppIcons.familyPassword),
                  label: Text(text.cloudPasswordEnter),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _enter(BuildContext context, WidgetRef ref) async {
    if (!await requestParentAccess(context, ref) || !context.mounted) return;
    await ensureCloudAccess(context, ref);
  }
}
