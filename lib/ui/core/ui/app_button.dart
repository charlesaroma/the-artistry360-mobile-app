// ─── App Button ───────────────────────────────────────────────────
// The one button family, as on the web: primary (orange), light (Play),
// glass (secondary on artwork) and icon (round glass).
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/ember_press.dart';
import 'package:artistry360_stream/ui/core/ui/glass_panel.dart';

enum AppButtonStyle { primary, light, glass }

/// A pill button, at least 48 dp tall, with the brand's press feedback.
class AppButton extends StatelessWidget {
  const AppButton({super.key, required this.label, required this.onPressed, this.icon, this.style = AppButtonStyle.primary, this.loading = false, this.expand = false, this.large = false});

  const AppButton.light({super.key, required this.label, required this.onPressed, this.icon, this.loading = false, this.expand = false, this.large = false}) : style = AppButtonStyle.light;
  const AppButton.glass({super.key, required this.label, required this.onPressed, this.icon, this.loading = false, this.expand = false, this.large = false}) : style = AppButtonStyle.glass;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonStyle style;
  final bool loading;

  /// Fill the available width (forms, sheets).
  final bool expand;

  /// 56 dp tall with a bigger label: the one main action on a screen (Play).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final fg = style == AppButtonStyle.glass ? AppColors.textPrimary : Colors.black;
    final enabled = onPressed != null && !loading;

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: large ? 56 : 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
            else if (icon != null)
              Icon(icon, size: large ? 28 : 20, color: fg),
            if (loading || icon != null) const SizedBox(width: 8),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(color: fg, fontSize: large ? 17 : 15, fontWeight: large ? FontWeight.w700 : null))),
          ],
        ),
      ),
    );

    final body = switch (style) {
      AppButtonStyle.primary => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.brand,
            borderRadius: AppRadii.pillAll,
            boxShadow: [BoxShadow(color: AppColors.brand.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: content,
        ),
      AppButtonStyle.light => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.textPrimary,
            borderRadius: AppRadii.pillAll,
            // A soft light under the big button lifts it off dark artwork.
            boxShadow: large ? [BoxShadow(color: Colors.white.withValues(alpha: 0.18), blurRadius: 28, offset: const Offset(0, 8))] : null,
          ),
          child: content,
        ),
      AppButtonStyle.glass => GlassPanel(radius: AppRadii.pill, rim: false, child: content),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: AnimatedOpacity(
        opacity: enabled || loading ? 1 : 0.45,
        duration: AppDurations.fast,
        child: EmberPress(radius: AppRadii.pill, onTap: enabled ? onPressed : null, child: body),
      ),
    );
  }
}

/// A round 48 dp glass button with an icon and a tooltip; [selected] fills it orange.
class AppIconButton extends StatelessWidget {
  const AppIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed, this.selected = false, this.size = 48});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final inner = SizedBox.square(
      dimension: size,
      child: Icon(icon, size: size * 0.45, color: selected ? Colors.black : AppColors.textPrimary),
    );
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        toggled: selected ? true : null,
        label: tooltip,
        excludeSemantics: true,
        child: EmberPress(
          radius: AppRadii.pill,
          haptic: true,
          onTap: onPressed,
          child: selected
              ? DecoratedBox(decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle), child: inner)
              : GlassPanel(radius: AppRadii.pill, rim: false, child: inner),
        ),
      ),
    );
  }
}
