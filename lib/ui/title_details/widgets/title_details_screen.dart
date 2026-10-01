// ─── Title Details Screen ─────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/community_card.dart';
import 'package:artistry360_stream/ui/core/ui/content_row.dart';
import 'package:artistry360_stream/ui/core/ui/skeleton.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/site_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/view_models/title_details_viewmodel.dart';
import 'package:artistry360_stream/ui/title_details/widgets/comments_section.dart';
import 'package:artistry360_stream/ui/title_details/widgets/credits_section.dart';
import 'package:artistry360_stream/ui/title_details/widgets/episodes_section.dart';
import 'package:artistry360_stream/ui/title_details/widgets/guidance_card.dart';
import 'package:artistry360_stream/ui/title_details/widgets/title_actions.dart';
import 'package:artistry360_stream/ui/title_details/widgets/title_stage.dart';

/// One title, as on the stream site: the stage, Play and the actions, then
/// Episodes (series), The story, Parental guidance, Cast & crew, Comments,
/// the community card and More like this.
class TitleDetailsScreen extends ConsumerWidget {
  const TitleDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ref.watch(titleProvider(id)).when(
            skipLoadingOnReload: true,
            loading: () => const _Skeleton(),
            error: (e, _) => SafeArea(child: ErrorView(error: e, onRetry: () => ref.invalidate(titleProvider(id)))),
            data: (film) => _Page(film),
          ),
    );
  }
}

class _Page extends ConsumerWidget {
  const _Page(this.film);
  final Film film;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final similar = ref.watch(similarTitlesProvider(film.id)).value ?? const [];
    final community = ref.watch(siteConfigProvider).value?.community;
    const gap = SizedBox(height: AppSpace.section + AppSpace.sm);
    // Sections read at a comfortable width; rows of posters still run edge to edge.
    final side = readableInsets(context);

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(child: TitleStage(film, actions: TitleActions(film))),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(0, AppSpace.sm, 0, MediaQuery.paddingOf(context).bottom + AppSpace.section),
        sliver: SliverList.list(children: [
          // ── Episodes ──
          if (film.isSeries) ...[gap, Padding(padding: side, child: EpisodesSection(film))],
          // ── The story ──
          if (film.description.isNotEmpty) ...[
            gap,
            Padding(
              padding: side,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Semantics(header: true, child: Text('The story', style: AppText.heading)),
                const SizedBox(height: AppSpace.md),
                Text(film.description, style: AppText.body.copyWith(color: AppColors.textSecondary)),
              ]),
            ),
          ],
          // ── Guidance ──
          gap,
          Padding(padding: side, child: GuidanceCard(film)),
          // ── Cast & crew ──
          if (film.cast.isNotEmpty || film.crew.isNotEmpty) ...[gap, CreditsSection(film)],
          // ── Comments ──
          gap,
          Padding(padding: side, child: CommentsSection(titleId: film.id)),
          // ── Community ──
          if (community != null && community.isShown) ...[gap, Padding(padding: side, child: CommunityCard(community))],
          // ── More like this ──
          if (similar.isNotEmpty) ...[
            gap,
            ContentRow(title: 'More like this', itemCount: similar.length, itemBuilder: (_, i) => TitlePoster(similar[i])),
          ],
        ]),
      ),
    ]);
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Shimmer(
      child: ListView(physics: const NeverScrollableScrollPhysics(), padding: EdgeInsets.zero, children: [
        SkeletonBox(height: (h * 0.66).clamp(460, 720), radius: 0),
        const Padding(
          padding: EdgeInsets.all(AppSpace.screen),
          child: Column(children: [
            SkeletonBox(height: 48, radius: AppRadii.pill),
            SizedBox(height: AppSpace.xl),
            SkeletonBox(height: 120, radius: AppRadii.card),
          ]),
        ),
      ]),
    );
  }
}
