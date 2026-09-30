// ─── Auth Backdrop ────────────────────────────────────────────────
// The sign-in screens' stage: a dimmed cinema still with Ken Burns and
// grain, and the form on glass in front, as on the web.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';
import 'package:artistry360_stream/ui/core/ui/film_grain.dart';
import 'package:artistry360_stream/ui/core/ui/glass_panel.dart';
import 'package:artistry360_stream/ui/core/ui/ken_burns.dart';

const _still = 'https://images.unsplash.com/photo-1478720568477-152d9b164e26?auto=format&fit=crop&q=70&w=1080';

/// Puts [child] on a glass card over the cinema still, scrollable above the keyboard.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(fit: StackFit.expand, children: [
        // ── Stage ──
        const KenBurns(child: AppImage(_still)),
        // Dimmed with an overlay, not Opacity: cheaper over a moving image.
        const ColoredBox(color: Color(0x99000000)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [AppColors.surface, Color(0xB3000000), Color(0x66000000)],
            ),
          ),
        ),
        const FilmGrain(),

        // ── Form ──
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: GlassPanel(radius: 32, padding: const EdgeInsets.all(AppSpace.xxl + 4), child: child),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
