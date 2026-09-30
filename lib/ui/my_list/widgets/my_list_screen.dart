// ─── My List Screen ───────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/content_row.dart';
import 'package:artistry360_stream/ui/core/ui/poster_grid.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/ui/title_poster.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';
import 'package:artistry360_stream/ui/my_list/view_models/my_list_viewmodel.dart';

/// What the member is watching and what they've saved.
class MyListScreen extends ConsumerWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(AppSpace.screen, pad.top + AppSpace.md, AppSpace.screen, AppSpace.lg),
            child: Semantics(header: true, child: Text('My List', style: AppText.title)),
          ),
        ),
        ...ref.watch(myListViewProvider).when(
              skipLoadingOnReload: true,
              loading: () => [const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
              error: (e, _) => [SliverFillRemaining(hasScrollBody: false, child: ErrorView(error: e, onRetry: () => ref.invalidate(myLibraryProvider)))],
              data: (v) => v.isEmpty
                  ? [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyState(
                          icon: Icons.bookmark_add_outlined,
                          message: 'Save films and series with the bookmark, and they wait for you here.',
                          actionLabel: 'Browse films',
                          onAction: () => context.go(Routes.films),
                        ),
                      ),
                    ]
                  : [
                      if (v.continueWatching.isNotEmpty)
                        SliverToBoxAdapter(
                          child: ContentRow(
                            title: 'Continue watching',
                            itemCount: v.continueWatching.length,
                            itemBuilder: (_, i) => TitlePoster(v.continueWatching[i]),
                          ),
                        ),
                      if (v.saved.isNotEmpty) ...[
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.lg, AppSpace.screen, AppSpace.md),
                          sliver: SliverToBoxAdapter(child: Semantics(header: true, child: Text('Saved', style: AppText.heading))),
                        ),
                        SliverPosterGrid(v.saved),
                      ],
                    ],
            ),
        SliverToBoxAdapter(child: SizedBox(height: pad.bottom + AppSpace.section)),
      ]),
    );
  }
}
