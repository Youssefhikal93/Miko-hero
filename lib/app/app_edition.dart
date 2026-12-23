import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/generation/cloud_story_generator.dart';

/// Whether this is the Cloudflare edition, which has no PC to set up.
///
/// The build decides it through [cloudBooks]. Screens that show less in that
/// edition read it here, so a test can ask for either one.
final cloudEditionProvider = Provider<bool>((ref) => cloudBooks);
