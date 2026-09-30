import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';

/// Clean 2:3 artwork with the title, year and rating below: the web card.
class PosterCard extends StatelessWidget {
  const PosterCard({super.key, required this.film});
  final Film film;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${film.title}${film.releaseYear != null ? ', ${film.releaseYear}' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(Routes.title(film.id)),
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 2 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    film.poster,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.surfaceCard),
                    loadingBuilder: (_, child, progress) => progress == null ? child : const ColoredBox(color: AppColors.surfaceCard),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(film.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Row(children: [
                if (film.releaseYear != null) Text('${film.releaseYear}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(width: 8),
                AgeBadge(film.ageRating),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
