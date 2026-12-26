import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/generation/cloud_access.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';

/// Whether this is the Cloudflare edition, which has no PC to set up.
///
/// The build decides it through [cloudBooks]. Screens that show less in that
/// edition read it here, so a test can ask for either one.
final cloudEditionProvider = Provider<bool>((ref) => cloudBooks);

/// Whether this Cloudflare build is an Android or iPhone app.
///
/// A browser signs in to the family's site by itself. An app has to know the
/// site's address and the family password.
final nativeCloudProvider = Provider<bool>((ref) => cloudBooks && !kIsWeb);

/// The Worker an app outside the browser calls, null when the build was given
/// no usable `CLOUD_URL`.
final cloudAddressProvider = Provider<Uri?>((ref) {
  return parseCloudAddress(cloudUrl);
});
