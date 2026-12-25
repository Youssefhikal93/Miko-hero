import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/generation/cloud_access.dart';
import 'package:miko_hero/features/settings/cloud_access_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';

/// Takes the family password, checks it with the Worker, and keeps it.
///
/// Used by the settings page and by the dialog a parent meets on the way to a
/// story, so the password is entered the same way in both.
class CloudPasswordForm extends ConsumerStatefulWidget {
  /// Creates the form; [onAccepted] runs once the password is saved.
  const CloudPasswordForm({this.onAccepted, super.key});

  /// Called after the Worker accepted the password and it was saved.
  final VoidCallback? onAccepted;

  @override
  ConsumerState<CloudPasswordForm> createState() => _CloudPasswordFormState();
}

class _CloudPasswordFormState extends ConsumerState<CloudPasswordForm> {
  final _password = TextEditingController();
  bool _busy = false;
  bool _hidden = true;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    if (_busy || _password.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final text = AppLocalizations.of(context);
    String? error;
    try {
      final answer = await ref
          .read(cloudAccessControllerProvider.notifier)
          .enter(_password.text);
      error = switch (answer) {
        CloudPasswordCheck.accepted => null,
        CloudPasswordCheck.refused => text.cloudPasswordWrong,
        CloudPasswordCheck.unreachable => text.cloudPasswordUnreachable,
      };
    } on Exception {
      error = text.cloudPasswordNotKept;
    }
    if (!mounted) return;
    if (error == null) _password.clear();
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) widget.onAccepted?.call();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextField(
          key: const ValueKey<String>('cloud-password'),
          controller: _password,
          obscureText: _hidden,
          autocorrect: false,
          enableSuggestions: false,
          enabled: !_busy,
          keyboardType: TextInputType.visiblePassword,
          autofillHints: const <String>[AutofillHints.password],
          onSubmitted: (_) => _check(),
          decoration: InputDecoration(
            labelText: text.cloudPasswordTitle,
            errorText: _error,
            errorMaxLines: 6,
            suffixIcon: IconButton(
              key: const ValueKey<String>('cloud-password-visibility'),
              tooltip: _hidden
                  ? text.cloudPasswordShow
                  : text.cloudPasswordHide,
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: Icon(
                _hidden ? AppIcons.showPassword : AppIcons.hidePassword,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const ValueKey<String>('cloud-password-save'),
          onPressed: _busy ? null : _check,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(AppIcons.save),
          label: Text(text.cloudPasswordCheck),
        ),
      ],
    );
  }
}
