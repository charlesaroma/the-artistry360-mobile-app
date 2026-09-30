// ─── States ───────────────────────────────────────────────────────
// The empty and the offline/error states every data screen needs
// (docs/04-backend-readiness.md: skeleton, empty, error, data).
import 'package:flutter/material.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';

/// Nothing to show yet: an icon, one sentence, and an optional next step.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.section),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 48, color: AppColors.textMuted),
          const SizedBox(height: AppSpace.lg),
          Text(message, textAlign: TextAlign.center, style: AppText.body.copyWith(color: AppColors.textSecondary)),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpace.xl),
            AppButton.glass(label: actionLabel!, onPressed: onAction),
          ],
        ]),
      ),
    );
  }
}

/// Loading failed: says why in plain words and offers Try again (SRS E-09).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = error is Failure ? error as Failure : const Unknown();
    return EmptyState(
      icon: switch (failure) {
        Offline() => Icons.wifi_off_rounded,
        NotFound() => Icons.search_off_rounded,
        Locked() => Icons.lock_outline_rounded,
        _ => Icons.error_outline_rounded,
      },
      message: failure.message,
      // Retrying can't fix a missing or locked title.
      actionLabel: failure is NotFound || failure is Locked ? null : 'Try again',
      onAction: failure is NotFound || failure is Locked ? null : onRetry,
    );
  }
}
