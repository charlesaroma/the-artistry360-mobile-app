// ─── Content Row ──────────────────────────────────────────────────
// A titled horizontal row, as on the web: heading, "See all ›", then a
// scrolling track whose far edge fades so the next card peeks.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/ui/poster_card.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// A row heading with an optional "See all ›".
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onSeeAll, this.padding = const EdgeInsets.symmetric(horizontal: AppSpace.screen)});
  final String title;
  final VoidCallback? onSeeAll;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(children: [
        Expanded(child: Semantics(header: true, child: Text(title, style: AppText.heading))),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(foregroundColor: AppColors.brand, minimumSize: const Size(48, 48)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('See all', style: AppText.small.copyWith(color: AppColors.brand, fontWeight: FontWeight.w700)),
              const Icon(Icons.chevron_right_rounded, size: 18),
            ]),
          ),
      ]),
    );
  }
}

/// [SectionHeader] over a horizontal list of [itemCount] cards [itemWidth] wide.
class ContentRow extends StatelessWidget {
  const ContentRow({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.itemWidth,
    this.height,
    this.onSeeAll,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  /// Defaults to the poster width for this screen ([posterWidth]).
  final double? itemWidth;

  /// Defaults to a poster card's height plus room for its shadow.
  final double? height;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final width = itemWidth ?? posterWidth(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title, onSeeAll: onSeeAll),
        const SizedBox(height: AppSpace.md),
        SizedBox(
          height: height ?? PosterCard.heightFor(width) + 22,
          // The right edge fades out: there's more this way.
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => const LinearGradient(
              colors: [Colors.white, Colors.white, Colors.transparent],
              stops: [0, 0.9, 1],
            ).createShader(r),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              // Room below for the cards' shadows.
              padding: const EdgeInsets.fromLTRB(AppSpace.screen, 4, AppSpace.screen, 18),
              itemCount: itemCount,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.md),
              itemBuilder: (context, i) => SizedBox(width: width, child: itemBuilder(context, i)),
            ),
          ),
        ),
      ],
    );
  }
}
