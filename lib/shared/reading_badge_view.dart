import 'package:miko_hero/core/models/reading_badge.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/icon_3d.dart';

/// Bundled 3D picture drawn for one reading badge.
///
/// A book for the first finished story, then a star, a gold medal and a trophy
/// as the count grows, so a child can tell the four apart without reading.
AppIcon3D readingBadgeIcon(ReadingBadge badge) {
  return switch (badge) {
    ReadingBadge.firstStory => AppIcon3D.book,
    ReadingBadge.fiveStories => AppIcon3D.glowingStar,
    ReadingBadge.tenStories => AppIcon3D.medalGold,
    ReadingBadge.twentyFiveStories => AppIcon3D.trophy,
  };
}

/// Localizes one badge name while keeping its stable stored threshold.
String readingBadgeName(AppLocalizations text, ReadingBadge badge) {
  return switch (badge) {
    ReadingBadge.firstStory => text.badgeFirstStory,
    ReadingBadge.fiveStories => text.badgeFiveStories,
    ReadingBadge.tenStories => text.badgeTenStories,
    ReadingBadge.twentyFiveStories => text.badgeTwentyFiveStories,
  };
}
