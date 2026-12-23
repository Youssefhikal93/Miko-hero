import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/core/security/parent_security.dart';
import 'package:miko_hero/features/settings/parent_access_controller.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/empty_state.dart';

/// Protects parent-only destinations while preserving the surrounding shell.
class ParentAccessGate extends ConsumerStatefulWidget {
  /// Creates a gate around one routed parent destination.
  const ParentAccessGate({required this.child, super.key});

  /// Parent destination rendered when access is open for this session.
  final Widget child;

  @override
  /// Creates the state that remembers whether the destination was opened.
  ConsumerState<ParentAccessGate> createState() => _ParentAccessGateState();
}

/// Keeps an opened destination alive under the lock.
///
/// Leaving the app locks the parent area again. A parent who was typing and
/// only looked at another app must find those words after the PIN, so the page
/// is hidden, silenced and out of reach, never thrown away.
class _ParentAccessGateState extends ConsumerState<ParentAccessGate> {
  bool _opened = false;

  @override
  /// Shows setup-free content or a localized PIN unlock panel.
  Widget build(BuildContext context) {
    final access = ref.watch(parentAccessControllerProvider);
    final Widget? cover = access.when(
      data: (value) => !value.isConfigured || value.isUnlocked
          ? null
          : const _ParentUnlockPanel(),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => const _ParentAccessError(),
    );
    if (cover == null) _opened = true;
    if (!_opened) return cover!;
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Offstage(
          offstage: cover != null,
          child: ExcludeFocus(
            excluding: cover != null,
            child: TickerMode(enabled: cover == null, child: widget.child),
          ),
        ),
        ?cover,
      ],
    );
  }
}

/// Requests parent access for a protected action on an otherwise open screen.
Future<bool> requestParentAccess(BuildContext context, WidgetRef ref) async {
  try {
    final access = await ref.read(parentAccessControllerProvider.future);
    if (!access.isConfigured || access.isUnlocked) return true;
    if (!context.mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (context) => const _ParentUnlockDialog(),
        ) ??
        false;
  } on Exception {
    if (!context.mounted) return false;
    final text = AppLocalizations.of(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(text.somethingWentWrong)));
    return false;
  }
}

/// Full-page unlock prompt used by parent-only routes.
class _ParentUnlockPanel extends StatelessWidget {
  /// Creates the routed unlock panel.
  const _ParentUnlockPanel();

  @override
  /// Centers the shared PIN form within the available shell content.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: EmptyState(
            icon: AppIcons.lock,
            title: text.parentAreaLocked,
            body: text.enterParentPin,
            action: const _ParentUnlockForm(closeDialogOnSuccess: false),
          ),
        ),
      ),
    );
  }
}

/// Modal PIN request used before destructive actions such as story deletion.
class _ParentUnlockDialog extends StatelessWidget {
  /// Creates the protected-action dialog.
  const _ParentUnlockDialog();

  @override
  /// Renders a compact unlock form that returns success to its caller.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(text.parentAreaLocked),
      content: const _ParentUnlockForm(closeDialogOnSuccess: true),
    );
  }
}

/// Stateful PIN input shared by routed and modal parent access prompts.
class _ParentUnlockForm extends ConsumerStatefulWidget {
  /// Creates a form with optional modal completion behavior.
  const _ParentUnlockForm({required this.closeDialogOnSuccess});

  /// Whether successful unlock should return true from the current dialog.
  final bool closeDialogOnSuccess;

  @override
  /// Creates disposable text and busy state for one unlock attempt.
  ConsumerState<_ParentUnlockForm> createState() => _ParentUnlockFormState();
}

/// Owns one PIN field without retaining it after this widget is disposed.
class _ParentUnlockFormState extends ConsumerState<_ParentUnlockForm> {
  final _pinController = TextEditingController();
  Timer? _cooldownTimer;
  Duration _remainingCooldown = Duration.zero;
  bool _isBusy = false;
  String? _errorText;

  @override
  /// Refuses input immediately when a cooldown is still stored from before.
  void initState() {
    super.initState();
    _syncCooldown();
  }

  @override
  /// Clears the entered PIN when the unlock prompt leaves the widget tree.
  void dispose() {
    _cooldownTimer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  @override
  /// Renders numeric PIN input, validation feedback, and an unlock action.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final isLocked = _remainingCooldown > Duration.zero;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TextField(
          controller: _pinController,
          autofocus: true,
          obscureText: true,
          enabled: !isLocked,
          keyboardType: TextInputType.number,
          maxLength: 8,
          decoration: InputDecoration(
            labelText: text.parentPin,
            errorText: isLocked
                ? parentPinCooldownMessage(text, _remainingCooldown)
                : _errorText,
          ),
          onSubmitted: (_) => _unlock(),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _isBusy || isLocked ? null : _unlock,
            icon: _isBusy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.unlock),
            label: Text(text.unlock),
          ),
        ),
      ],
    );
  }

  /// Reads the persisted cooldown and reopens input the moment it expires.
  void _syncCooldown() {
    final access = ref.read(parentAccessControllerProvider).value;
    final now = ref.read(parentSecurityClockProvider)();
    final remaining = access?.remainingCooldown(now) ?? Duration.zero;
    _cooldownTimer?.cancel();
    _cooldownTimer = remaining > Duration.zero
        ? Timer(remaining, _reopenInput)
        : null;
    _remainingCooldown = remaining;
  }

  /// Clears the refusal notice once the stored cooldown has fully elapsed.
  void _reopenInput() {
    if (!mounted) return;
    setState(() {
      _remainingCooldown = Duration.zero;
      _errorText = null;
    });
  }

  /// Verifies the entered PIN and updates the panel or modal result.
  Future<void> _unlock() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorText = null;
    });
    try {
      final result = await ref
          .read(parentAccessControllerProvider.notifier)
          .unlock(_pinController.text);
      if (!mounted) return;
      if (result.isUnlocked && widget.closeDialogOnSuccess) {
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _isBusy = false;
        _errorText = parentUnlockMessage(AppLocalizations.of(context), result);
        _syncCooldown();
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorText = AppLocalizations.of(context).somethingWentWrong;
      });
    }
  }
}

/// Localizes one PIN attempt outcome, including the remaining cooldown.
///
/// Returns null after a successful attempt so callers can clear their field
/// error. Rounds a cooldown up so a message never says zero.
String? parentUnlockMessage(AppLocalizations text, ParentUnlockResult result) {
  return switch (result.outcome) {
    ParentUnlockOutcome.unlocked => null,
    ParentUnlockOutcome.incorrectPin => text.incorrectParentPin,
    ParentUnlockOutcome.cooldown => parentPinCooldownMessage(
      text,
      result.remainingCooldown,
    ),
  };
}

/// Formats a remaining cooldown as whole seconds below a minute, else minutes.
String parentPinCooldownMessage(AppLocalizations text, Duration remaining) {
  final seconds = (remaining.inMilliseconds / 1000).ceil();
  if (seconds < Duration.secondsPerMinute) {
    return text.parentPinLockedSeconds(seconds);
  }
  return text.parentPinLockedMinutes(
    (seconds / Duration.secondsPerMinute).ceil(),
  );
}

/// Safe error state for a corrupt local parent-verifier record.
class _ParentAccessError extends ConsumerWidget {
  /// Creates the local-security error panel.
  const _ParentAccessError();

  @override
  /// Offers a read-only retry without removing configured protection.
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: EmptyState(
          icon: AppIcons.error,
          title: text.somethingWentWrong,
          action: FilledButton.tonal(
            onPressed: () => ref.invalidate(parentAccessControllerProvider),
            child: Text(text.retry),
          ),
        ),
      ),
    );
  }
}
