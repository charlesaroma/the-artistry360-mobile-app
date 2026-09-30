// ─── Splash ───────────────────────────────────────────────────────
// The Orbit A arrival on black (brand book, "First load"), while the saved
// session is checked. The router moves on once both are done.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/splash/view_models/splash_viewmodel.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.section),
          child: FittedBox(
            child: OrbitMark(
              height: 72,
              wordmark: true,
              motion: OrbitMotion.draw,
              onDone: () => ref.read(splashDoneProvider.notifier).finish(),
            ),
          ),
        ),
      ),
    );
  }
}
