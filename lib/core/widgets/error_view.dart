import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../errors/failure.dart';

/// Loading failed: say why in plain words and offer Retry (SRS E-09,
/// "graceful offline state and retry"). Reads domain failures only.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = error is Failure ? error as Failure : const Unknown();
    final icon = switch (failure) {
      Offline() => Icons.wifi_off_rounded,
      NotFound() => Icons.search_off_rounded,
      _ => Icons.error_outline_rounded,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Brand.textMuted),
            const SizedBox(height: 16),
            Text(failure.message, textAlign: TextAlign.center, style: const TextStyle(color: Brand.textSecondary)),
            if (failure is! NotFound) ...[
              const SizedBox(height: 20),
              FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
