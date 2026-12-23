import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Prefix every illustrated-hero cache key starts with.
const heroIllustrationKeyPrefix = 'hero-';

/// Cache key of one child's illustrated hero portrait.
///
/// A stable slot per profile, derived from the profile identity so no table is
/// needed. The cloud generator and the backup both read it here, which is what
/// keeps a restored portrait in the slot the generator will look in.
Future<String> heroIllustrationKey(String profileId) async {
  final digest = await Sha256().hash(utf8.encode(profileId));
  final hex = digest.bytes
      .take(24)
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
  return '$heroIllustrationKeyPrefix$hex';
}

/// Whether [illustrationId] names an illustrated hero rather than a page.
bool isHeroIllustrationKey(String illustrationId) {
  return illustrationId.startsWith(heroIllustrationKeyPrefix);
}
