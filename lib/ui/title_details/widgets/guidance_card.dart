// ─── Guidance Card ────────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';

/// Parental guidance: the age rating, what it means, and any warnings.
class GuidanceCard extends StatelessWidget {
  const GuidanceCard(this.film, {super.key});
  final Film film;

  @override
  Widget build(BuildContext context) {
    final meaning = ratingMeaning(film.ageRating);
    if (meaning == null) return const SizedBox.shrink();
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.xl),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard.withValues(alpha: 0.6),
          borderRadius: AppRadii.cardAll,
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.shield_outlined, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: AppSpace.sm),
            Flexible(child: Semantics(header: true, child: Text('PARENTAL GUIDANCE', style: AppText.caption.copyWith(color: AppColors.textSecondary, letterSpacing: 1.8, fontWeight: FontWeight.w700)))),
          ]),
          const SizedBox(height: AppSpace.md),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AgeBadge(film.ageRating, large: true),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(meaning.$1, style: AppText.bodyStrong),
                const SizedBox(height: 2),
                Text(meaning.$2, style: AppText.small),
                const SizedBox(height: AppSpace.xs),
                Text(
                  film.advisories.isEmpty ? 'No content warnings.' : 'Contains ${advisoryLine(film.advisories).toLowerCase()}.',
                  style: AppText.small,
                ),
              ]),
            ),
          ]),
        ]),
      ),
    );
  }
}
