import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/features/settings/cloud_access_prompt.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/parent_access_gate.dart';

/// A saved person whose photo a request would send, named in the dialog.
class ConsentPerson {
  /// Creates the entry for the saved person [id], shown as [name].
  const ConsentPerson({required this.id, required this.name});

  /// Local id of the saved person.
  final String id;

  /// What the dialog calls them.
  final String name;
}

/// Consent belongs to one generation attempt. Never store it with a queued job.
class CloudConsent {
  CloudConsent._(this._profileId, [Set<String> photoPeople = const {}])
    : photoPeople = Set<String>.unmodifiable(photoPeople);

  /// A consent a test can hand to a command without showing the dialog.
  @visibleForTesting
  CloudConsent.forTest(this._profileId, {Set<String> photoPeople = const {}})
    : photoPeople = Set<String>.unmodifiable(photoPeople);
  final String _profileId;
  bool _used = false;

  /// Saved people whose photos the parent allowed for this attempt. Everybody
  /// else is drawn from words only.
  final Set<String> photoPeople;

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
    String name, {
    List<ConsentPerson> people = const <ConsentPerson>[],
  }) {
    final text = AppLocalizations.of(context);
    return _confirm(
      context,
      ref,
      id,
      title: text.cloudConsentTitle(name),
      notice: '${text.cloudNotice}\n\n${text.heroReuse}',
      people: people,
    );
  }

  /// Asks before words alone are sent, for a rewritten page or a translation.
  static Future<CloudConsent?> askWords(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) {
    final text = AppLocalizations.of(context);
    return _confirm(
      context,
      ref,
      id,
      title: text.cloudWordsTitle,
      notice: text.cloudWordsNotice,
    );
  }

  static Future<CloudConsent?> _confirm(
    BuildContext context,
    WidgetRef ref,
    String id, {
    required String title,
    required String notice,
    List<ConsentPerson> people = const <ConsentPerson>[],
  }) async {
    if (!await requestParentAccess(context, ref) || !context.mounted) {
      return null;
    }
    // Before the consent and before anything is queued, so an app without the
    // family password never starts a request that cannot succeed.
    if (!await ensureCloudAccess(context, ref) || !context.mounted) return null;
    final text = AppLocalizations.of(context);
    final allowed = <String>{for (final person in people) person.id};
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (people.isNotEmpty) ...<Widget>[
                Text(text.cloudConsentPeople),
                for (final person in people)
                  CheckboxListTile(
                    key: ValueKey<String>('consent-person-${person.id}'),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(person.name),
                    value: allowed.contains(person.id),
                    onChanged: (value) => setState(() {
                      if (value == true) {
                        allowed.add(person.id);
                      } else {
                        allowed.remove(person.id);
                      }
                    }),
                  ),
                const SizedBox(height: 16),
              ],
              Text(notice),
            ],
          ),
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
      ),
    );
    return accepted == true ? CloudConsent._(id, allowed) : null;
  }
}
