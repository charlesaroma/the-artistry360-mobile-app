// ─── Typography ───────────────────────────────────────────────────
// Quicksand, bundled as one variable font (assets/fonts). A variable font
// needs its weight set on the 'wght' axis, so every style goes through [q].

import 'package:flutter/painting.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';

/// A Quicksand style with the weight applied to the variable font.
TextStyle q(double size, FontWeight weight, {double? height, double? spacing, Color color = AppColors.textPrimary}) => TextStyle(
      fontFamily: 'Quicksand',
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      height: height,
      letterSpacing: spacing,
      color: color,
    );

/// The type scale (docs/05-design-system.md). Recolour with `.copyWith(color:)`.
abstract final class AppText {
  static final display = q(40, FontWeight.w700, height: 1.02, spacing: -1);
  static final title = q(30, FontWeight.w700, height: 1.08, spacing: -0.6);
  static final heading = q(22, FontWeight.w700, height: 1.2, spacing: -0.2);
  static final subheading = q(18, FontWeight.w700, height: 1.35);
  static final lead = q(17, FontWeight.w400, height: 1.6, color: AppColors.textSecondary);
  static final body = q(16, FontWeight.w400, height: 1.6);
  static final bodyStrong = q(16, FontWeight.w600, height: 1.5);
  static final small = q(14, FontWeight.w500, height: 1.5, color: AppColors.textSecondary);
  static final caption = q(12, FontWeight.w600, height: 1.4, color: AppColors.textMuted);

  /// Small uppercase label in brand orange: "FEATURED", section labels.
  static final eyebrow = q(12, FontWeight.w700, spacing: 2.2, color: AppColors.brand);
}
