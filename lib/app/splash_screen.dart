// ─── Splash ───────────────────────────────────────────────────────
// The Orbit A arrival on black (brand book, "First load"), while the saved
// session is checked. The router moves on once both are done.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/design/brand/orbit_mark.dart';
import '../core/design/tokens.dart';

part 'splash_screen.g.dart';

/// True once the logo animation has played, so the router never cuts it short.
@Riverpod(keepAlive: true)
class SplashDone extends _$SplashDone {
  @override
  bool build() => false;
  void finish() => state = true;
}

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
