// ─── Home Hero ────────────────────────────────────────────────────
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/motion.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';
import 'package:artistry360_stream/ui/core/ui/film_grain.dart';
import 'package:artistry360_stream/ui/core/ui/glass_panel.dart';
import 'package:artistry360_stream/ui/core/ui/ken_burns.dart';
import 'package:artistry360_stream/ui/core/ui/meta_line.dart';
import 'package:artistry360_stream/ui/core/ui/stagger.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';

/// The Studio's featured titles, full bleed, as on the stream site. Every
/// 9 s (or on a swipe) the next one arrives with a focus pull: it sharpens
/// out of a blur while the old one blurs away, and the copy follows in step.
/// A glass pill shows which title is up and how long until the next.
/// Under reduced motion it stays put until swiped.
class HomeHero extends ConsumerStatefulWidget {
  const HomeHero(this.films, {super.key});
  final List<Film> films;

  static const rotate = Duration(seconds: 9);

  @override
  ConsumerState<HomeHero> createState() => _HomeHeroState();
}

class _HomeHeroState extends ConsumerState<HomeHero> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(vsync: this, duration: HomeHero.rotate)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _show(_index + 1);
    });
  int _index = 0;

  /// Moves on by itself only when motion is welcome: under reduced motion
  /// the carousel waits for a swipe or a tap (WCAG 2.2.2, pause moving content).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.films.length < 2 || reduceMotion(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _show(int i) {
    final n = widget.films.length;
    if (n < 2) return;
    setState(() => _index = i % n); // Dart's % is never negative: -1 wraps to the last
    if (reduceMotion(context)) {
      _clock.value = 0;
    } else {
      _clock.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final film = widget.films[_index.clamp(0, widget.films.length - 1)];
    final size = MediaQuery.sizeOf(context);
    final still = reduceMotion(context);

    return GestureDetector(
      // Swipe for the next or previous title; vertical drags still scroll.
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() > 200) _show(_index + (v < 0 ? 1 : -1));
      },
      child: SizedBox(
        height: (size.height * 0.74).clamp(520, 780),
        child: Stack(fit: StackFit.expand, children: [
          // ── Artwork: focus pull between titles ──
          RepaintBoundary(
            child: AnimatedSwitcher(
              duration: still ? AppDurations.slow : AppDurations.hero,
              switchInCurve: AppCurves.cinema,
              switchOutCurve: AppCurves.cinema,
              // Fill the hero: the default layout sizes the picture to itself.
              layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
              transitionBuilder: (child, t) => FadeTransition(
                opacity: t,
                child: still
                    ? child
                    : AnimatedBuilder(
                        animation: t,
                        child: child,
                        builder: (_, c) => ImageFiltered(
                          imageFilter: ImageFilter.blur(sigmaX: 18 * (1 - t.value), sigmaY: 18 * (1 - t.value)),
                          child: Transform.scale(scale: 1 + 0.06 * (1 - t.value), child: c),
                        ),
                      ),
              ),
              child: KenBurns(key: ValueKey(film.id), child: AppImage(film.heroImage, decodeWidth: size.width)),
            ),
          ),
          const IgnorePointer(child: FilmGrain()),
          // ── Shade: status bar on top, copy at the foot ──
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x8C000000), Color(0x00000000), Color(0x66000000), AppColors.surface],
                  stops: [0, 0.28, 0.62, 1],
                ),
              ),
            ),
          ),
          // ── Copy ──
          Positioned(
            left: AppSpace.screen,
            right: (size.width - AppSpace.screen - 600).clamp(AppSpace.screen, double.infinity),
            bottom: widget.films.length > 1 ? 76 : AppSpace.section,
            child: _Copy(key: ValueKey('copy-${film.id}'), film: film),
          ),
          // ── Which title, and how long until the next ──
          if (widget.films.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpace.lg,
              child: Center(child: _Picker(count: widget.films.length, index: _index, clock: _clock, onSelect: _show, titles: [for (final f in widget.films) f.title])),
            ),
        ]),
      ),
    );
  }
}

class _Copy extends ConsumerWidget {
  const _Copy({super.key, required this.film});
  final Film film;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(myLibraryProvider.select((l) => l.value?.onList(film.id) ?? false));
    final type = ref.watch(taxonomyProvider.select((t) => t.value?.typeName(film.type) ?? ''));
    final length = film.isSeries ? '${film.seasons.length} season${film.seasons.length == 1 ? '' : 's'}' : formatDuration(film.durationSeconds);
    void open() => context.push(Routes.title(film.id));

    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Stagger(index: 0, child: Text('FEATURED', style: AppText.eyebrow)),
      const SizedBox(height: AppSpace.sm),
      Stagger(
        index: 1,
        offset: 28,
        child: Semantics(header: true, child: Text(film.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.display.copyWith(fontSize: 36))),
      ),
      const SizedBox(height: AppSpace.md),
      Stagger(
        index: 2,
        child: MetaLine(
          likedPercent: likedPercent(film.ratings),
          parts: [if (type.isNotEmpty) type, if (film.releaseYear != null) '${film.releaseYear}', if (length.isNotEmpty) length],
          ageRating: film.ageRating,
        ),
      ),
      const SizedBox(height: AppSpace.md),
      Stagger(index: 3, child: Text(film.synopsis, maxLines: 3, overflow: TextOverflow.ellipsis, style: AppText.lead.copyWith(fontSize: 15))),
      const SizedBox(height: AppSpace.xl),
      Stagger(
        index: 4,
        child: Row(children: [
          AppButton.light(label: 'Play', icon: Icons.play_arrow_rounded, onPressed: open),
          const SizedBox(width: AppSpace.sm),
          Flexible(child: AppButton.glass(label: 'More info', icon: Icons.info_outline_rounded, onPressed: open)),
          const SizedBox(width: AppSpace.sm),
          AppIconButton(
            icon: saved ? Icons.check_rounded : Icons.add_rounded,
            tooltip: saved ? 'Remove from My List' : 'Save to My List',
            selected: saved,
            onPressed: () => toggleMyList(context, ref, film),
          ),
        ]),
      ),
    ]);
  }
}

/// Glass pill of segments; the current one fills over the 9 s.
class _Picker extends StatelessWidget {
  const _Picker({required this.count, required this.index, required this.clock, required this.onSelect, required this.titles});
  final int count;
  final int index;
  final Animation<double> clock;
  final ValueChanged<int> onSelect;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: AppRadii.pill,
      rim: false,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < count; i++)
          Semantics(
            button: true,
            selected: i == index,
            label: 'Show ${titles[i]}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(i),
              child: AnimatedContainer(
                duration: AppDurations.slow,
                curve: AppCurves.outSoft,
                width: i == index ? 44 : 20,
                height: 36,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ClipRRect(
                  borderRadius: AppRadii.pillAll,
                  child: SizedBox(
                    height: 4,
                    child: Stack(fit: StackFit.expand, children: [
                      ColoredBox(color: Colors.white.withValues(alpha: 0.25)),
                      if (i == index)
                        AnimatedBuilder(
                          animation: clock,
                          builder: (_, _) => FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: clock.value,
                            child: const ColoredBox(color: AppColors.textPrimary),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
