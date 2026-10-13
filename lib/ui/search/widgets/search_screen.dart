// ─── Search Screen ────────────────────────────────────────────────
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/core/ui/poster_grid.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/search/view_models/search_viewmodel.dart';

/// Search by title, story, cast or crew. Waits for a pause in typing, so each
/// keystroke doesn't start a search. Before typing, it offers the member's
/// recent searches.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _field = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => setState(() => _query = value.trim()));
  }

  void _use(String query) {
    _field
      ..text = query
      ..selection = TextSelection.collapsed(offset: query.length);
    setState(() => _query = query);
  }

  void _remember() {
    if (_query.isNotEmpty) ref.read(recentSearchesProvider.notifier).remember(_query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpace.lg),
          child: TextField(
            controller: _field,
            autofocus: true,
            onChanged: _onChanged,
            onSubmitted: (_) => _remember(),
            textInputAction: TextInputAction.search,
            style: AppText.body,
            decoration: InputDecoration(
              hintText: 'Films, series, documentaries, people',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _field.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
        ),
      ),
      body: _query.isEmpty ? _Recent(onPick: _use) : _results(),
    );
  }

  Widget _results() {
    return ref.watch(searchResultsProvider(_query)).when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: OrbitMark(height: 48, motion: OrbitMotion.spin)),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(titlesProvider)),
          data: (results) => results.isEmpty
              ? EmptyState(icon: Icons.search_off_rounded, message: 'Nothing matches "$_query".')
              // Opening a result is when a search is worth remembering.
              : Listener(
                  onPointerDown: (_) => _remember(),
                  child: CustomScrollView(slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.md, AppSpace.screen, AppSpace.md),
                      sliver: SliverToBoxAdapter(
                        child: Text('${results.length} ${results.length == 1 ? 'result' : 'results'}', style: AppText.small),
                      ),
                    ),
                    SliverPosterGrid(results),
                    SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + AppSpace.section)),
                  ]),
                ),
        );
  }
}

class _Recent extends ConsumerWidget {
  const _Recent({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider).value ?? const [];
    if (recent.isEmpty) {
      return const EmptyState(icon: Icons.search_rounded, message: 'Find a film, series or class by its name, its story or who is in it.');
    }
    final notifier = ref.read(recentSearchesProvider.notifier);
    return ListView(padding: const EdgeInsets.symmetric(vertical: AppSpace.sm), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.screen, AppSpace.sm, AppSpace.sm, AppSpace.xs),
        child: Row(children: [
          Expanded(child: Semantics(header: true, child: Text('Recent searches', style: AppText.subheading))),
          TextButton(onPressed: notifier.clear, style: TextButton.styleFrom(foregroundColor: AppColors.brand), child: const Text('Clear')),
        ]),
      ),
      for (final q in recent)
        ListTile(
          contentPadding: const EdgeInsets.only(left: AppSpace.screen, right: AppSpace.xs),
          leading: const Icon(Icons.history_rounded, color: AppColors.textMuted),
          title: Text(q, style: AppText.body),
          onTap: () => onPick(q),
          trailing: IconButton(tooltip: 'Remove "$q"', icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => notifier.forget(q)),
        ),
    ]);
  }
}
