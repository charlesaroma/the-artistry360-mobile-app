// ─── Age Badge ────────────────────────────────────────────────────
// The age rating as a small bordered tag in its colour, as on the web.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// G, PG, 13+, 16+ or 18+; nothing when [rating] is null.
class AgeBadge extends StatelessWidget {
  const AgeBadge(this.rating, {super.key, this.large = false});
  final String? rating;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final r = rating;
    if (r == null) return const SizedBox.shrink();
    final color = AppColors.ratings[r] ?? AppColors.textSecondary;
    return Semantics(
      label: 'Rated $r',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: large ? 8 : 5, vertical: large ? 3 : 1),
        decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: 0.7)), borderRadius: BorderRadius.circular(6)),
        child: Text(r, style: AppText.caption.copyWith(color: color, fontSize: large ? 14 : 11, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
