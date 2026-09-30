// ─── Title Poster ─────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/ui/poster_card.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';

/// A [PosterCard] for a [Film], wired to My List, progress and genre names.
/// Every row and grid uses this, so a card behaves the same everywhere.
class TitlePoster extends ConsumerWidget {
  const TitlePoster(this.film, {super.key, this.rank});
  final Film film;
  final int? rank;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(myLibraryProvider.select((l) => l.value?.onList(film.id) ?? false));
    final progress = ref.watch(myLibraryProvider.select((l) {
      final p = l.value?.progress[film.id];
      return p != null && p.isUnfinished ? p.fraction : null;
    }));
    final genre = ref.watch(taxonomyProvider.select((t) {
      final tax = t.value;
      if (tax == null) return '';
      final byCategory = film.categoryIds.isEmpty ? '' : tax.categoryName(film.categoryIds.first);
      return byCategory.isNotEmpty ? byCategory : tax.typeName(film.type);
    }));

    return PosterCard(
      title: film.title,
      poster: film.poster,
      genre: genre,
      year: film.releaseYear,
      ageRating: film.ageRating,
      rank: rank,
      progress: progress,
      saved: saved,
      onTap: () => context.push(Routes.title(film.id)),
      onToggleSave: () => toggleMyList(context, ref, film),
    );
  }
}

/// Adds or removes [film] from My List and says so. Shared by cards, the
/// hero and the title page.
Future<void> toggleMyList(BuildContext context, WidgetRef ref, Film film) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final added = await ref.read(myLibraryProvider.notifier).toggleList(film.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(added ? 'Saved to My List' : 'Removed from My List'), duration: const Duration(seconds: 2)));
  } on Failure catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  }
}
