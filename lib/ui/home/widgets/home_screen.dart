import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/use_cases/build_home.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';
import 'package:artistry360_stream/ui/core/ui/poster_card.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/home/view_models/home_viewmodel.dart';

/// Home: a hero for the newest title, then rows, as on the stream site.
/// Pull down to refresh; offline shows Try again (SRS E-09).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(homeLayoutProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('The Artistry360', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [IconButton(tooltip: 'Search', icon: const Icon(Icons.search_rounded), onPressed: () => context.go(Routes.search))],
      ),
      body: layout.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(homeLayoutProvider)),
        data: (home) => RefreshIndicator(
          onRefresh: () => ref.refresh(homeLayoutProvider.future),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (home.hero.firstOrNull case final hero?) _Hero(film: hero),
              for (final row in home.rows) _Row(row: row),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.film});
  final Film film;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(film.heroImage, fit: BoxFit.cover, errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.surfaceCard)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Colors.transparent, Color(0xCC000000), AppColors.surface],
                stops: [0, 0.3, 0.75, 1],
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('FEATURED', style: TextStyle(color: AppColors.brand, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(film.title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.1)),
                const SizedBox(height: 8),
                Row(children: [
                  if (film.releaseYear != null) Text('${film.releaseYear}', style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(width: 10),
                  AgeBadge(film.ageRating),
                ]),
                const SizedBox(height: 8),
                Text(film.synopsis, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => context.go(Routes.title(film.id)),
                  icon: const Icon(Icons.info_outline_rounded),
                  label: const Text('More info'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});
  final HomeRow row;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(header: true, child: Text(row.label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: row.films.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => SizedBox(width: 130, child: PosterCard(film: row.films[i])),
            ),
          ),
        ],
      ),
    );
  }
}
