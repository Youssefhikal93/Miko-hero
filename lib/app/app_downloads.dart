import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

const _latestRelease =
    'https://github.com/Youssefhikal93/Miko-hero/releases/latest/download';

/// The newest Android app, published by the release workflow.
final Uri androidAppLink = Uri.parse('$_latestRelease/iam-hero.apk');

/// The newest unsigned iPhone app, published by the release workflow.
final Uri iphoneAppLink = Uri.parse('$_latestRelease/iam-hero.ipa');

/// The running version, given with `--dart-define=APP_VERSION=1.0.0 (42)`.
///
/// Empty in a build made by hand.
const appVersion = String.fromEnvironment('APP_VERSION');

/// Opens one address outside the app; false when the device could not.
///
/// Injectable so a test sees the address instead of opening it.
final linkOpenerProvider = Provider<Future<bool> Function(Uri)>((ref) {
  return (link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on Exception {
      return false;
    }
  };
});
