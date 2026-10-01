// ─── App Shell ────────────────────────────────────────────────────
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// The four tabs in a floating glass bar. Each tab keeps its own history;
/// tapping the current tab again returns it to its first screen. Content
/// scrolls under the bar (screens pad by `MediaQuery.paddingOf(context).bottom`).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  static const _tabs = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.movie_outlined, Icons.movie_rounded, 'Films'),
    (Icons.bookmark_outline_rounded, Icons.bookmark_rounded, 'My List'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Account'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: shell,
      bottomNavigationBar: _GlassTabBar(
        index: shell.currentIndex,
        onSelect: (i) {
          HapticFeedback.selectionClick();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
      ),
    );
  }
}

class _GlassTabBar extends StatelessWidget {
  const _GlassTabBar({required this.index, required this.onSelect});
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    // Tab labels grow with the phone's text size only up to 130%, as system
    // tab bars do; beyond that they'd no longer fit, and the icons still say
    // where each tab goes.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpace.md, 0, AppSpace.md, bottom > 0 ? bottom - 6 : AppSpace.md),
        // A comfortable width, centred on tablets.
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.tabBar),
            child: ClipRRect(
              borderRadius: AppRadii.pillAll,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated.withValues(alpha: 0.72),
                    borderRadius: AppRadii.pillAll,
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Row(
                      children: [
                        for (var i = 0; i < AppShell._tabs.length; i++)
                          Expanded(
                            child: _Tab(tab: AppShell._tabs[i], selected: i == index, onTap: () => onSelect(i)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.selected, required this.onTap});
  final (IconData, IconData, String) tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.brand : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.$3,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Padding(
          // Sized by its content (at least the bar's 64), so larger text fits.
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.1 : 1,
                duration: AppDurations.base,
                curve: AppCurves.outSoft,
                child: Icon(selected ? tab.$2 : tab.$1, color: color, size: 24),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: AppDurations.base,
                style: AppText.caption.copyWith(color: color, fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w600),
                child: Text(tab.$3, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
