// ─── Home Skeleton ────────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/poster_card.dart';
import 'package:artistry360_stream/ui/core/ui/skeleton.dart';

/// Home's shape while it loads: the hero, then two rows of cards.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Shimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          SkeletonBox(height: (size.height * 0.74).clamp(520, 780), radius: 0),
          for (var r = 0; r < 2; r++) ...[
            const SizedBox(height: AppSpace.section),
            const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpace.screen), child: SkeletonBox(width: 160, height: 22)),
            const SizedBox(height: AppSpace.md),
            SizedBox(
              height: PosterCard.heightFor(132),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpace.md),
                itemBuilder: (_, _) => const SkeletonBox(width: 132, radius: AppRadii.card),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
