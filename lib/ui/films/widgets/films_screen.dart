// ─── Films Screen ─────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/use_cases/browse_films.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/core/ui/content_row.dart';
import 'package:artistry360_stream/ui/core/ui/poster_grid.dart';
import 'package:artistry360_stream/ui/core/ui/skeleton.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/films/view_models/films_viewmodel.dart';
import 'package:artistry360_stream/ui/films/widgets/featured_banner.dart';
import 'package:artistry360_stream/ui/films/widgets/films_filter_bar.dart';

/// Browse everything: type tabs, genre and access filters, sorting. With no
/// filter, a featured banner and a row per genre lead into the full grid;
/// with one, just the matching grid (or a clear "nothing matches").
class FilmsScreen extends ConsumerWidget {
  const FilmsScreen({super.key, required this.filter});
  final FilmFilter filter;

  /// Reads the filter from /films?tab=&genre=&access=&sort=.
  static FilmFilter filterFrom(Map<String, String> q) {
    List<String> list(String k) => (q[k] ?? '').split(',').where((s) => s.isNotEmpty).toList();
    return FilmFilter(
      tab: tabOf(q['tab']).id,
      genres: list('genre'),
      access: list('access').where(accessLabels.containsKey).toList(),
      sort: FilmSort.values.where((s) => s.name == q['sort']).firstOrNull ?? FilmSort.newest,
    );
  }

  void _change(BuildContext context, FilmFilter f) => context.go(
        Routes.filmsWith(tab: f.tab, genres: f.genres, access: f.access, sort: f.sort == FilmSort.newest ? null : f.sort.name),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(filmsViewProvider(filter));
    final tab = tabOf(filter.tab);
    final pad = MediaQuery.paddingOf(context);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(titlesProvider);
          await ref.read(filmsViewProvider(filter).future);
        },
        child: CustomScrollView(slivers: [
          // ── Header ──
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(AppSpace.screen, pad.top + AppSpace.md, AppSpace.sm, AppSpace.sm),
              child: Row(children: [
                Expanded(child: Semantics(header: true, child: Text('Films', style: AppText.title))),
                IconButton(tooltip: 'Search', onPressed: () => context.push(Routes.search), icon: const Icon(Icons.search_rounded, size: 26)),
              ]),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: FilmsFilterBar(filter: filter, genres: view.value?.genres ?? const [], onChange: (f) => _change(context, f)),
          ),
          // ── Content ──
          ...view.when(
            skipLoadingOnReload: true,
            loading: () => [const SliverToBoxAdapter(child: _GridSkeleton())],
            error: (e, _) => [SliverFillRemaining(hasScrollBody: false, child: ErrorView(error: e, onRetry: () => ref.invalidate(titlesProvider)))],
            data: (v) {
              if (v.films.isEmpty) {
                return [SliverFillRemaining(hasScrollBody: false, child: _NoMatches(onClear: () => _change(context, filter.cleared())))];
              }
              return [
                if (v.featured case final f?)
                  SliverPadding(padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.lg, AppSpace.screen, 0), sliver: SliverToBoxAdapter(child: FeaturedBanner(f))),
                for (final (genre, films) in v.genreRows)
                  SliverPadding(
                    padding: const EdgeInsets.only(top: AppSpace.xxl),
                    sliver: SliverToBoxAdapter(
                      child: ContentRow(
                        title: genre.name,
                        itemCount: films.length,
                        onSeeAll: () => _change(context, filter.copyWith(genres: [genre.id])),
                        itemBuilder: (_, i) => TitlePoster(films[i]),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.xxl, AppSpace.screen, AppSpace.md),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      filter.isFiltered ? '${v.films.length} ${v.films.length == 1 ? 'title' : 'titles'}' : 'All ${tab.id.isEmpty ? 'titles' : tab.label.toLowerCase()}',
                      style: filter.isFiltered ? AppText.small : AppText.heading,
                    ),
                  ),
                ),
                SliverPosterGrid(v.films),
              ];
            },
          ),
          SliverToBoxAdapter(child: SizedBox(height: pad.bottom + AppSpace.section)),
        ]),
      ),
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpace.section),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Opacity(opacity: 0.35, child: OrbitMark(height: 72)),
        const SizedBox(height: AppSpace.xl),
        Text('Nothing matches these filters', style: AppText.subheading, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.sm),
        Text('Try another genre, or clear the filters to see everything.', style: AppText.small, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.xl),
        AppButton.glass(label: 'Clear filters', onPressed: onClear),
      ]),
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.screen),
        child: Column(children: [
          const SkeletonBox(height: 240, radius: AppRadii.stage),
          const SizedBox(height: AppSpace.xxl),
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: AppSpace.md),
              const Expanded(child: SkeletonBox(height: 220, radius: AppRadii.card)),
            ],
          ]),
        ]),
      ),
    );
  }
}
