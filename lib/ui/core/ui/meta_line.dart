// ─── Meta Line ────────────────────────────────────────────────────
// "94% liked it · Film · 2025 · 1:33:00 · 13+": one dot-separated line.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';

/// The title's facts on one wrapping line. Takes plain values so it stays in
/// the design system (no feature types).
class MetaLine extends StatelessWidget {
  const MetaLine({super.key, this.likedPercent, required this.parts, this.ageRating});

  /// Shown first, in green, when there are enough ratings.
  final int? likedPercent;

  /// e.g. ['Film', '2025', '1:33:00'].
  final List<String> parts;
  final String? ageRating;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (likedPercent != null) Text('$likedPercent% liked it', style: AppText.small.copyWith(color: AppColors.success, fontWeight: FontWeight.w700)),
      for (final p in parts) Text(p, style: AppText.small),
      if (ageRating != null) AgeBadge(ageRating),
    ];
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const _Dot(),
          items[i],
        ],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) =>
      Container(width: 4, height: 4, decoration: const BoxDecoration(color: AppColors.textMuted, shape: BoxShape.circle));
}
