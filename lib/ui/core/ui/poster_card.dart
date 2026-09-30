// ─── Poster Card ──────────────────────────────────────────────────
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';
import 'package:artistry360_stream/ui/core/ui/ember_press.dart';

/// The web's poster card: clean 2:3 artwork (no title on it), the title and
/// genre below, a My List bookmark, and optional rank, year and progress.
/// Plain values in, so it works anywhere; [TitlePoster] connects it to data.
class PosterCard extends StatelessWidget {
  const PosterCard({
    super.key,
    required this.title,
    required this.poster,
    required this.onTap,
    this.genre = '',
    this.year,
    this.ageRating,
    this.rank,
    this.progress,
    this.saved = false,
    this.onToggleSave,
  });

  final String title;
  final String poster;
  final VoidCallback onTap;
  final String genre;
  final int? year;
  final String? ageRating;

  /// "#1"–"#10" on Most watched.
  final int? rank;

  /// 0–1 watched, for a bar along the artwork's foot.
  final double? progress;
  final bool saved;
  final VoidCallback? onToggleSave;

  /// The card's height for a given width: 2:3 art plus the text block.
  static double heightFor(double width) => width * 1.5 + 66;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      // ── Card ──
      Semantics(
        button: true,
        label: [title, if (year != null) '$year', if (rank != null) 'number $rank'].join(', '),
        excludeSemantics: true,
        child: EmberPress(
          onTap: onTap,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: AppRadii.cardAll,
              boxShadow: [BoxShadow(color: Color(0x73000000), blurRadius: 30, offset: Offset(0, 10))],
            ),
            child: ClipRRect(
              borderRadius: AppRadii.cardAll,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                // The art takes what the text leaves, so larger text never overflows.
                Expanded(child: _Art(poster: poster, rank: rank, year: year, progress: progress)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.small.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    Row(children: [
                      if (genre.isNotEmpty) Flexible(child: Text(genre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption)),
                      if (genre.isNotEmpty && ageRating != null) const SizedBox(width: 6),
                      if (ageRating != null) AgeBadge(ageRating),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
      // ── Bookmark: its own target, beside the card's ──
      if (onToggleSave != null)
        Positioned(left: 2, top: 2, child: _Bookmark(saved: saved, title: title, onTap: onToggleSave!)),
    ]);
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.poster, this.rank, this.year, this.progress});
  final String poster;
  final int? rank;
  final int? year;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      return Stack(fit: StackFit.expand, children: [
        AppImage(poster, decodeWidth: box.maxWidth),
        if (rank != null)
          Positioned(left: 8, bottom: 10, child: _Tag('#$rank', background: AppColors.brand, foreground: Colors.black)),
        if (year != null) Positioned(right: 8, bottom: 10, child: _Tag('$year', background: const Color(0xBF000000))),
        if (progress != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 3,
            child: ColoredBox(
              color: Colors.white.withValues(alpha: 0.2),
              child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: progress!.clamp(0, 1), child: const ColoredBox(color: AppColors.brand)),
            ),
          ),
      ]);
    });
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {required this.background, this.foreground = AppColors.textPrimary});
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(text, style: AppText.caption.copyWith(color: foreground, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
        ),
      );
}

class _Bookmark extends StatelessWidget {
  const _Bookmark({required this.saved, required this.title, required this.onTap});
  final bool saved;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: saved,
      label: saved ? 'Remove $title from My List' : 'Save $title to My List',
      excludeSemantics: true,
      // 44 dp target around a 36 dp chip.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: AnimatedContainer(
            duration: AppDurations.base,
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: saved ? AppColors.brand : const Color(0x99000000), borderRadius: BorderRadius.circular(AppRadii.tile)),
            child: Icon(saved ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined, size: 18, color: saved ? Colors.black : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
