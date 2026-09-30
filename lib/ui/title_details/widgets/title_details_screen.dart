import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/use_cases/check_access.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/age_badge.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/view_models/title_details_viewmodel.dart';

/// The title page. Reader-app rule (docs/README.md): a title the member can't
/// watch says so neutrally, with no price, Buy button or link to checkout.
class TitleDetailsScreen extends ConsumerWidget {
  const TitleDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final film = ref.watch(titleProvider(id));
    return Scaffold(
      appBar: AppBar(),
      body: film.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(titleProvider(id))),
        data: (f) => _Details(film: f, member: ref.watch(sessionProvider).value),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.film, required this.member});
  final Film film;
  final Member? member;

  @override
  Widget build(BuildContext context) {
    final allowed = canWatch(film, member);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.network(film.heroImage, fit: BoxFit.cover, errorBuilder: (_, _, _) => const ColoredBox(color: AppColors.surfaceCard)),
          ),
        ),
        const SizedBox(height: 20),
        Text(film.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
        const SizedBox(height: 10),
        Row(children: [
          if (film.releaseYear != null) Text('${film.releaseYear}', style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(width: 10),
          AgeBadge(film.ageRating),
          if (film.access == AccessTier.free) ...[
            const SizedBox(width: 10),
            const Text('Free with ads', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ]),
        const SizedBox(height: 20),
        if (allowed)
          FilledButton.icon(
            // The player (signed HLS from POST streaming/playback) arrives in phase A2.
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('The player arrives in the next build.'))),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Play'),
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(16)),
            child: const Row(children: [
              Icon(Icons.lock_outline_rounded, color: AppColors.textMuted),
              SizedBox(width: 12),
              Expanded(child: Text("This title isn't included in your plan.", style: TextStyle(color: AppColors.textSecondary))),
            ]),
          ),
        const SizedBox(height: 24),
        Text(film.description.isEmpty ? film.synopsis : film.description, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
        if (film.advisories.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Contains ${film.advisories.join(', ').toLowerCase()}.', style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        ],
      ],
    );
  }
}
