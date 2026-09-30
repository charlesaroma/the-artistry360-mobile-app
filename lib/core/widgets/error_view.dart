import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../api/api_error.dart';

/// Loading failed: say why in plain words and offer Retry (SRS E-09,
/// "graceful offline state and retry").
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final api = error is ApiError ? error as ApiError : null;
    final offline = api?.isOffline ?? false;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded, size: 48, color: Brand.textMuted),
            const SizedBox(height: 16),
            Text(api?.message ?? 'Something went wrong. Try again.', textAlign: TextAlign.center, style: const TextStyle(color: Brand.textSecondary)),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
