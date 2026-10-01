// ─── Home Screen ──────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/use_cases/browse_films.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/community_card.dart';
import 'package:artistry360_stream/ui/core/ui/content_row.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/site_viewmodel.dart';
import 'package:artistry360_stream/ui/home/view_models/home_viewmodel.dart';
import 'package:artistry360_stream/ui/home/widgets/home_hero.dart';
import 'package:artistry360_stream/ui/home/widgets/home_skeleton.dart';
import 'package:artistry360_stream/ui/home/widgets/home_top_bar.dart';

/// Home, as the Studio arranges it: the featured hero, then the rows (Most
/// watched with ranks, Continue watching with progress…), then the
/// community card. No plans or prices: it's a reader app.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref
      ..invalidate(titlesProvider)
      ..invalidate(siteConfigProvider);
    await ref.read(homeLayoutProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeLayoutProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(children: [
        home.when(
          skipLoadingOnRefresh: true,
          loading: () => const HomeSkeleton(),
          error: (e, _) => ErrorView(error: e, onRetry: _refresh),
          data: (home) => RefreshIndicator(
            onRefresh: _refresh,
            edgeOffset: MediaQuery.paddingOf(context).top + 56,
            child: CustomScrollView(
              controller: _scroll,
              slivers: [
                // ── Hero ──
                SliverToBoxAdapter(child: home.hero.isEmpty ? SizedBox(height: MediaQuery.paddingOf(context).top + 72) : HomeHero(home.hero)),
                // ── Rows ──
                for (final row in home.rows)
                  SliverPadding(
                    padding: const EdgeInsets.only(top: AppSpace.xxl),
                    sliver: SliverToBoxAdapter(
                      child: ContentRow(
                        title: row.label,
                        itemCount: row.films.length,
                        onSeeAll: () => context.go(_seeAll(row.spec.source)),
                        itemBuilder: (_, i) => TitlePoster(row.films[i], rank: row.ranked ? i + 1 : null),
                      ),
                    ),
                  ),
                // ── Community ──
                SliverPadding(
                  padding: readableInsets(context).copyWith(top: AppSpace.section, bottom: bottom + AppSpace.section),
                  sliver: SliverToBoxAdapter(child: CommunityCard(home.community)),
                ),
              ],
            ),
          ),
        ),
        Positioned(top: 0, left: 0, right: 0, child: HomeTopBar(scroll: _scroll)),
      ]),
    );
  }
}

/// Where a row's "See all" leads, like the web's `seeAllFor`.
String _seeAll(String source) {
  final i = source.indexOf(':');
  final (kind, value) = i < 0 ? (source, '') : (source.substring(0, i), source.substring(i + 1));
  return switch (kind) {
    'continue' => Routes.myList,
    'trending' => Routes.filmsWith(sort: FilmSort.popular.name),
    'type' => Routes.filmsWith(tab: tabForType(value).id),
    'category' => Routes.filmsWith(genres: [value]),
    'tier' => Routes.filmsWith(access: [value]),
    _ => Routes.films,
  };
}
