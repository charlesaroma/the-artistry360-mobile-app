import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// The age rating as a small bordered badge in its colour, as on the web.
class AgeBadge extends StatelessWidget {
  const AgeBadge(this.rating, {super.key});
  final String? rating;

  @override
  Widget build(BuildContext context) {
    final r = rating;
    if (r == null) return const SizedBox.shrink();
    final color = Brand.ratingColors[r] ?? Brand.textSecondary;
    return Semantics(
      label: 'Rated $r',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: 0.7)), borderRadius: BorderRadius.circular(5)),
        child: ExcludeSemantics(child: Text(r, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700))),
      ),
    );
  }
}
