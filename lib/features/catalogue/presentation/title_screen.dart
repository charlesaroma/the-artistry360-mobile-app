import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/age_badge.dart';
import '../../../core/widgets/error_view.dart';
import '../../auth/application/session.dart';
import '../../auth/data/member.dart';
import '../application/catalogue_providers.dart';
import '../data/film.dart';

/// The title page. Reader-app rule (docs/README.md): a title the member can't
/// watch says so neutrally, with no price, Buy button or link to checkout.
class TitleScreen extends ConsumerWidget {
  const TitleScreen({super.key, required this.id});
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

/// Only a hint for the button: the server checks access again at playback.
bool canWatch(Film f, Member? m) => switch (f.access.tier) {
      'free' => m != null,
      'subscription' => m?.isSubscribed ?? false,
      'ppv' => m?.purchases.contains(f.id) ?? false,
      _ => false,
    };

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
            child: Image.network(film.backdrop.isEmpty ? film.poster : film.backdrop, fit: BoxFit.cover, errorBuilder: (_, _, _) => const ColoredBox(color: Brand.surfaceCard)),
          ),
        ),
        const SizedBox(height: 20),
        Text(film.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.15)),
        const SizedBox(height: 10),
        Row(children: [
          if (film.releaseYear != null) Text('${film.releaseYear}', style: const TextStyle(color: Brand.textSecondary)),
          const SizedBox(width: 10),
          AgeBadge(film.ageRating),
          if (film.access.tier == 'free') ...[
            const SizedBox(width: 10),
            const Text('Free with ads', style: TextStyle(color: Brand.success, fontSize: 12, fontWeight: FontWeight.w600)),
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
            decoration: BoxDecoration(color: Brand.surfaceCard, borderRadius: BorderRadius.circular(16)),
            child: const Row(children: [
              Icon(Icons.lock_outline_rounded, color: Brand.textMuted),
              SizedBox(width: 12),
              Expanded(child: Text("This title isn't included in your plan.", style: TextStyle(color: Brand.textSecondary))),
            ]),
          ),
        const SizedBox(height: 24),
        Text(film.description.isEmpty ? film.synopsis : film.description, style: const TextStyle(color: Brand.textSecondary, height: 1.5)),
        if (film.advisories.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Contains ${film.advisories.join(', ').toLowerCase()}.', style: const TextStyle(color: Brand.textMuted, fontSize: 13)),
        ],
      ],
    );
  }
}
