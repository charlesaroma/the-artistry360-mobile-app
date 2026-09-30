// ─── Home Top Bar ─────────────────────────────────────────────────
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';

/// The logo and search over the hero. Clear at the top; as Home scrolls,
/// glass fades in behind it so it stays readable over the rows.
class HomeTopBar extends StatelessWidget {
  const HomeTopBar({super.key, required this.scroll});
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnimatedBuilder(
      animation: scroll,
      builder: (context, child) {
        final t = scroll.hasClients ? (scroll.offset / 220).clamp(0.0, 1.0) : 0.0;
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20 * t, sigmaY: 20 * t),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.7 * t),
                border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.06 * t))),
              ),
              child: child,
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpace.screen, top + AppSpace.sm, AppSpace.sm, AppSpace.sm),
        child: Row(children: [
          const OrbitMark(height: 30, wordmark: true),
          const Spacer(),
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(Routes.search),
            icon: const Icon(Icons.search_rounded, size: 26, color: AppColors.textPrimary),
          ),
        ]),
      ),
    );
  }
}
