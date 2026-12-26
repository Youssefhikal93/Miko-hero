import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/features/settings/child_scoped_section.dart';
import 'package:miko_hero/features/settings/parent_security_settings_card.dart';
import 'package:miko_hero/features/settings/settings_group_page.dart';
import 'package:miko_hero/features/settings/story_preferences_card.dart';
import 'package:miko_hero/features/settings/unread_limit_settings_card.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_state_boundary.dart';

/// The parent PIN, what locking does, and each child's story language and
/// the topics stories stay away from.
class SafetySettingsPage extends ConsumerWidget {
  /// Creates the routed Safety group.
  const SafetySettingsPage({super.key});

  @override
  /// Rebuilds the exclusion count as soon as a child's preferences change.
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    return AppStateBoundary(
      state: state,
      builder: (snapshot) => _SafetySettings(state: snapshot),
    );
  }
}

/// The PIN card over the chosen child's story preferences and exclusions.
class _SafetySettings extends StatelessWidget {
  /// Creates the group from one immutable state snapshot.
  const _SafetySettings({required this.state});

  final AppState state;

  @override
  /// Hosts the one preferences editor for whichever child is chosen.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return SettingsGroupPage(
      title: text.settingsSafetyTitle,
      subtitle: text.settingsSafetyBody,
      children: <Widget>[
        const ParentSecuritySettingsCard(),
        const SizedBox(height: 16),
        const UnreadLimitSettingsCard(),
        const SizedBox(height: 16),
        ChildScopedSection(
          profiles: state.profiles,
          initialProfileId: state.activeProfile?.id,
          keyPrefix: 'safety-child',
          builder: (context, profile) => StoryPreferencesCard(
            key: ValueKey<String>('story-preferences-${profile.id}'),
            profile: profile,
          ),
        ),
      ],
    );
  }
}
