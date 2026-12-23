import 'package:flutter/material.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// The "Your turn" handoff of reading together: a calm card and one large
/// button to go on.
///
/// It stays until the reader taps, with no countdown, score or pressure.
class ReaderTurnPrompt extends StatelessWidget {
  /// Creates the prompt; [onContinue] hands the next page back to the voice.
  const ReaderTurnPrompt({required this.onContinue, super.key});

  /// Called when the reader has finished their page.
  final VoidCallback onContinue;

  @override
  /// Announces the handoff to screen readers and offers one big button.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      label: text.yourTurnAnnouncement,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Material(
          elevation: 3,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: <Widget>[
                Text(
                  text.yourTurnTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                FilledButton.icon(
                  key: const ValueKey<String>('reader-turn-go-on'),
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(160, 64),
                  ),
                  icon: const Icon(AppIcons.nextPage),
                  label: Text(text.yourTurnGoOn),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
