import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/app_icons.dart';
import 'package:miko_hero/shared/empty_state.dart';

/// Standard loading and recovery boundary for locally persisted application state.
class AppStateBoundary extends ConsumerWidget {
  /// Creates a boundary that renders feature content after state is available.
  const AppStateBoundary({
    required this.state,
    required this.builder,
    super.key,
  });

  /// Current asynchronous application state.
  final AsyncValue<AppState> state;

  /// Builds feature content from a successfully loaded immutable snapshot.
  final Widget Function(AppState state) builder;

  @override
  /// Avoids exposing corrupt local content while offering a safe reload action.
  Widget build(BuildContext context, WidgetRef ref) {
    return state.when(
      data: builder,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        final text = AppLocalizations.of(context);
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: EmptyState(
                icon: AppIcons.error,
                title: text.somethingWentWrong,
                action: FilledButton.tonal(
                  onPressed: () => ref.invalidate(appControllerProvider),
                  child: Text(text.retry),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
