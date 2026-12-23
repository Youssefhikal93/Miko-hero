import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// Consent belongs to one generation attempt. Never store it with a queued job.
class CloudConsent {
  CloudConsent._(this._profileId);

  /// A consent a test can hand to a command without showing the dialog.
  @visibleForTesting
  CloudConsent.forTest(this._profileId);
  final String _profileId;
  bool _used = false;

  /// Reject a second use or a different child.
  bool consume(String id) {
    if (_used || id != _profileId) return false;
    _used = true;
    return true;
  }

  /// Ask again even for a retry of an identical saved request.
  static Future<CloudConsent?> ask(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    if (!await requestParentAccess(context, ref) || !context.mounted) {
      return null;
    }
    final text = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(text.cloudConsentTitle(name)),
        content: Text('${text.cloudNotice}\n\n${text.heroReuse}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(text.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(text.cloudAccept),
          ),
        ],
      ),
    );
    return accepted == true ? CloudConsent._(id) : null;
  }
}
