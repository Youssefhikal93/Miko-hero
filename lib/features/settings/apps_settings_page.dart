import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_downloads.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/features/settings/settings_group_page.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// Where a parent gets the Android and iPhone apps, and how to install them.
class AppsSettingsPage extends ConsumerWidget {
  /// Creates the routed Apps group.
  const AppsSettingsPage({super.key});

  @override
  /// Puts the visitor's own kind of device first; a computer sees Android first.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final isApple = defaultTargetPlatform == TargetPlatform.iOS;
    final cards = <Widget>[
      _AppCard(
        id: 'android',
        icon: AppIcons.androidApp,
        title: text.appsAndroidTitle,
        isThisDevice: defaultTargetPlatform == TargetPlatform.android,
        link: androidAppLink,
        download: text.appsAndroidDownload,
        steps: <String>[
          text.appsAndroidOpen,
          text.appsAndroidAllow,
          text.appsAndroidUpdate,
        ],
      ),
      _AppCard(
        id: 'iphone',
        icon: AppIcons.iphoneApp,
        title: text.appsIphoneTitle,
        isThisDevice: isApple,
        note: text.appsIphoneHome,
        link: iphoneAppLink,
        download: text.appsIphoneDownload,
        steps: <String>[text.appsIphoneSideload, text.appsIphoneRenew],
      ),
    ];
    return SettingsGroupPage(
      title: text.appsTitle,
      subtitle: text.appsBody,
      children: <Widget>[
        for (final card in isApple ? cards.reversed : cards) ...<Widget>[
          card,
          const SizedBox(height: 16),
        ],
        _GoodToKnow(isApp: ref.watch(nativeCloudProvider)),
      ],
    );
  }
}

/// One app: its download, then the steps from the file to a running app.
class _AppCard extends ConsumerWidget {
  const _AppCard({
    required this.id,
    required this.icon,
    required this.title,
    required this.isThisDevice,
    required this.link,
    required this.download,
    required this.steps,
    this.note,
  });

  final String id;
  final IconData icon;
  final String title;

  /// Whether the page is open on this kind of device.
  final bool isThisDevice;
  final Uri link;
  final String download;
  final List<String> steps;

  /// An easier way than the file, said before it.
  final String? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: ValueKey<String>('apps-card-$id'),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 40, color: theme.colorScheme.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(title, style: theme.textTheme.titleLarge),
                      if (isThisDevice)
                        Text(
                          text.appsThisDevice,
                          key: ValueKey<String>('apps-this-device-$id'),
                          style: AppTheme.caption,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (note != null) ...<Widget>[
              const SizedBox(height: 14),
              Text(note!),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              key: ValueKey<String>('apps-download-$id'),
              onPressed: () => _open(context, ref),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              icon: const Icon(AppIcons.download),
              label: Text(download),
            ),
            const SizedBox(height: 16),
            for (final (index, step) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('${index + 1}.'),
                    const SizedBox(width: 10),
                    Expanded(child: Text(step)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Names the address when it could not be opened, so it can be typed.
  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final failed = AppLocalizations.of(context).appsLinkFailed('$link');
    final messenger = ScaffoldMessenger.of(context);
    if (await ref.read(linkOpenerProvider)(link)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failed)));
  }
}

/// What holds for both apps, said once, and the version running here.
class _GoodToKnow extends StatelessWidget {
  const _GoodToKnow({required this.isApp});

  /// Whether this is already the app rather than the website.
  final bool isApp;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              text.appsGoodToKnow,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(text.appsBooksStay(text.settingsDataTitle)),
            const SizedBox(height: 10),
            Text(text.appsPasswordOnce),
            if (isApp) ...<Widget>[
              const SizedBox(height: 10),
              Text(text.appsUpdateHere),
            ],
            const SizedBox(height: 14),
            Text(
              appVersion.isEmpty
                  ? text.appsVersionNone
                  : text.appsVersion(appVersion),
              key: const ValueKey<String>('apps-version'),
              style: AppTheme.caption,
            ),
          ],
        ),
      ),
    );
  }
}
