import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/error_view.dart';
import '../application/catalogue_providers.dart';
import 'poster_card.dart';

/// Phase A1 home: every published title in a grid, pull to refresh. The hero
/// and Studio-set rows (as on the stream site) come next.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titles = ref.watch(titlesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('The Artistry360', style: TextStyle(fontWeight: FontWeight.w700))),
      body: titles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(titlesProvider)),
        data: (list) => RefreshIndicator(
          onRefresh: () => ref.refresh(titlesProvider.future),
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              childAspectRatio: 0.52,
              crossAxisSpacing: 14,
              mainAxisSpacing: 18,
            ),
            itemCount: list.length,
            itemBuilder: (_, i) => PosterCard(film: list[i]),
          ),
        ),
      ),
    );
  }
}
