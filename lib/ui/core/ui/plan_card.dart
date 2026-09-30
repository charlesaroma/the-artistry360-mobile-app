// ─── Plan Card ────────────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:artistry360_stream/domain/models/store_catalog.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/ember_press.dart';

/// A plan to choose: name, price per period, benefits, and "Most popular"
/// on the Studio's pick. [selected] draws the orange ring and check.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.plan, required this.selected, required this.onTap, this.current = false});
  final Plan plan;
  final bool selected;
  final VoidCallback onTap;

  /// The member's plan today.
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${plan.name}, ${plan.priceLabel} per ${plan.interval.per}${current ? ', your plan' : ''}',
      excludeSemantics: true,
      child: EmberPress(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.base,
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: selected ? AppColors.brand.withValues(alpha: 0.10) : AppColors.surfaceCard,
            borderRadius: AppRadii.cardAll,
            border: Border.all(color: selected ? AppColors.brand : Colors.white.withValues(alpha: 0.08), width: selected ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(plan.name, style: AppText.subheading)),
              if (current) _Badge('Your plan', color: AppColors.success) else if (plan.highlight) const _Badge('Most popular'),
              const SizedBox(width: AppSpace.sm),
              Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, color: selected ? AppColors.brand : AppColors.textMuted),
            ]),
            const SizedBox(height: AppSpace.xs),
            Text.rich(TextSpan(children: [
              TextSpan(text: plan.priceLabel, style: AppText.heading.copyWith(fontSize: 20)),
              TextSpan(text: ' / ${plan.interval.per}', style: AppText.small),
            ])),
            if (plan.benefits.isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              for (final b in plan.benefits)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.check_rounded, size: 16, color: AppColors.brand),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(child: Text(b, style: AppText.small)),
                  ]),
                ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text, {this.color = AppColors.brand});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: AppRadii.pillAll),
        child: Text(text, style: AppText.caption.copyWith(color: color, fontWeight: FontWeight.w700)),
      );
}
