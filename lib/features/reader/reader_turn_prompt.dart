import 'package:flutter/material.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// The "Your turn" handoff of reading together: a calm card and, while the
/// reader's own buttons are hidden, one large button to go on.
///
/// It stays until the reader goes on, with no countdown, score or pressure.
class ReaderTurnPrompt extends StatelessWidget {
  /// Creates the prompt; [onContinue] hands the next page back to the voice.
  const ReaderTurnPrompt({required this.onContinue, super.key});

  /// Called when the reader has finished their page.
  ///
  /// Null while the reader's controls already offer the same button, which
  /// leaves the room it would take to the page being read.
  final VoidCallback? onContinue;

  @override
  /// Announces the handoff to screen readers, with a big button if needed.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final onContinue = this.onContinue;
    return Semantics(
      liveRegion: true,
      container: true,
      label: text.yourTurnAnnouncement,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Material(
          elevation: 3,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                if (onContinue != null)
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
