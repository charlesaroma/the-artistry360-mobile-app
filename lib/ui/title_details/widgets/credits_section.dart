// ─── Credits Section ──────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// Cast, then crew, as a scrolling line of people.
class CreditsSection extends StatelessWidget {
  const CreditsSection(this.film, {super.key});
  final Film film;

  @override
  Widget build(BuildContext context) {
    final people = [...film.cast, ...film.crew];
    if (people.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
        child: Semantics(header: true, child: Text('Cast & crew', style: AppText.heading)),
      ),
      const SizedBox(height: AppSpace.md),
      SizedBox(
        height: 124,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
          itemCount: people.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpace.lg),
          itemBuilder: (_, i) => _Person(people[i]),
        ),
      ),
    ]);
  }
}

class _Person extends StatelessWidget {
  const _Person(this.credit);
  final Credit credit;

  @override
  Widget build(BuildContext context) {
    final initials = credit.name.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();
    return SizedBox(
      width: 84,
      child: Semantics(
        label: '${credit.name}, ${credit.role}',
        excludeSemantics: true,
        child: Column(children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [AppColors.brand.withValues(alpha: 0.35), AppColors.surfaceCard], begin: Alignment.topLeft, end: Alignment.bottomRight),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Text(initials, style: AppText.subheading),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(credit.name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: AppColors.textPrimary)),
          Text(credit.role, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: AppText.caption),
        ]),
      ),
    );
  }
}
