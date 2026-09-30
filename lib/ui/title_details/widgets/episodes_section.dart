// ─── Episodes Section ─────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/film_rules.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_image.dart';
import 'package:artistry360_stream/ui/core/ui/app_sheet.dart';
import 'package:artistry360_stream/ui/core/ui/ember_press.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/view_models/title_details_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/widgets/title_actions.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// A series' seasons and episodes: a season picker, then one row per
/// episode with its still, progress, length, or when it comes out.
class EpisodesSection extends ConsumerStatefulWidget {
  const EpisodesSection(this.film, {super.key});
  final Film film;

  @override
  ConsumerState<EpisodesSection> createState() => _EpisodesSectionState();
}

class _EpisodesSectionState extends ConsumerState<EpisodesSection> {
  int? _season;

  @override
  Widget build(BuildContext context) {
    final seasons = listedSeasons(widget.film);
    if (seasons.isEmpty) return const SizedBox.shrink();
    // Open on the season you'd continue, else the first.
    final continueId = ref.watch(playActionProvider(widget.film)).episodeId;
    _season ??= seasons.where((s) => s.episodes.any((e) => e.id == continueId)).firstOrNull?.number ?? seasons.first.number;
    final season = seasons.firstWhere((s) => s.number == _season, orElse: () => seasons.first);

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Semantics(header: true, child: Text('Episodes', style: AppText.heading))),
        if (seasons.length > 1)
          TextButton.icon(
            onPressed: () async {
              final picked = await showAppSheet<int>(
                context,
                title: 'Season',
                child: ListView(shrinkWrap: true, children: [
                  for (final s in seasons)
                    ListTile(
                      title: Text(s.title.isEmpty ? 'Season ${s.number}' : s.title, style: AppText.body),
                      subtitle: Text('${s.episodes.length} episode${s.episodes.length == 1 ? '' : 's'}', style: AppText.caption),
                      trailing: s.number == season.number ? const Icon(Icons.check_rounded, color: AppColors.brand) : null,
                      onTap: () => Navigator.pop(context, s.number),
                    ),
                ]),
              );
              if (picked != null) setState(() => _season = picked);
            },
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.expand_more_rounded),
            label: Text(season.title.isEmpty ? 'Season ${season.number}' : season.title),
            style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary, minimumSize: const Size(48, 48)),
          )
        else
          Text(season.title.isEmpty ? 'Season ${season.number}' : season.title, style: AppText.small),
      ]),
      const SizedBox(height: AppSpace.md),
      for (final e in season.episodes) _EpisodeRow(film: widget.film, episode: e),
    ]);
  }
}

class _EpisodeRow extends ConsumerWidget {
  const _EpisodeRow({required this.film, required this.episode});
  final Film film;
  final Episode episode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final out = isReleased(episode, DateTime.now());
    final allowed = ref.watch(playActionProvider(film)).allowed;
    final progress = ref.watch(myLibraryProvider.select((l) => l.value?.episodes[episode.id]));
    final status = !out && episode.releaseAt != null ? 'Coming ${shortDate(episode.releaseAt!)}' : formatDuration(episode.durationSeconds);

    void play() {
      if (!out) return;
      if (allowed) {
        context.push(Routes.watch(film.id, episodeId: episode.id));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(TitleActions.lockedMessage)));
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Semantics(
        button: out,
        label: '${episode.label}, ${episode.title}, $status',
        excludeSemantics: true,
        child: EmberPress(
          radius: AppRadii.tile,
          onTap: out ? play : null,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Still ──
            SizedBox(
              width: 132,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.tile),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(fit: StackFit.expand, children: [
                    AppImage(episode.still.isEmpty ? film.heroImage : episode.still, decodeWidth: 132),
                    ColoredBox(color: Colors.black.withValues(alpha: out ? 0.15 : 0.55)),
                    Center(child: Icon(out ? Icons.play_circle_fill_rounded : Icons.schedule_rounded, size: 30, color: Colors.white.withValues(alpha: 0.9))),
                    if (progress != null)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 3,
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progress.done ? 1 : progress.fraction,
                          child: const ColoredBox(color: AppColors.brand),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            // ── Words ──
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${episode.number}. ${episode.title}', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(status, style: AppText.caption.copyWith(color: out ? AppColors.textMuted : AppColors.brand)),
                if (episode.synopsis.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(episode.synopsis, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.small.copyWith(fontSize: 13)),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
