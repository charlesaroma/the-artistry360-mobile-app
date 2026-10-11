// ─── Live Updates View Model ──────────────────────────────────────
// Studio edits reach the app without a pull-to-refresh
// (docs/16-mobile-app.md, Realtime). The socket reports *what* changed; this
// maps it to a [LiveEntity] and bumps that entity's revision. Every provider
// that loads that data watches the revision, so a bump refetches exactly what
// is on screen and leaves the rest stale until it is next read.
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:artistry360_stream/config/dependencies.dart';
import 'package:artistry360_stream/config/environment.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

part 'live_updates_viewmodel.g.dart';

enum LiveEntity { titles, taxonomy, site, plans, faq, legal, member }

/// Which entities an "invalidate" event touches. A root on its own (as after a
/// reconnect) touches everything under it.
Set<LiveEntity> liveEntitiesFor(List<String> entity) {
  final root = entity.first;
  final name = entity.length > 1 ? entity[1] : null;
  if (root == 'member') return {LiveEntity.member};
  if (root != 'site') return const {};
  return switch (name) {
    null => LiveEntity.values.where((e) => e != LiveEntity.member).toSet(),
    'titles' => {LiveEntity.titles},
    'types' || 'categories' => {LiveEntity.taxonomy},
    'stream-site' => {LiveEntity.site},
    'plans' => {LiveEntity.plans},
    'faq' => {LiveEntity.faq},
    'legal' => {LiveEntity.legal},
    _ => const {},
  };
}

/// A counter per entity. Data providers `ref.watch` it; a bump refetches them.
@Riverpod(keepAlive: true)
class LiveRevision extends _$LiveRevision {
  @override
  int build(LiveEntity entity) => 0;

  void bump() => state++;
}

/// Listens for the app's lifetime (app.dart watches it). The demo flavor's
/// repository never reports a change.
@Riverpod(keepAlive: true)
class LiveUpdates extends _$LiveUpdates {
  @override
  void build() {
    final repo = ref.watch(liveUpdatesRepositoryProvider);
    final sub = repo.changes.listen(_refresh);
    repo.setSignedIn(ref.read(sessionProvider).value != null);
    ref.listen(sessionProvider, (_, next) => repo.setSignedIn(next.value != null));
    ref.onDispose(sub.cancel);
  }

  void _refresh(List<String> entity) {
    for (final e in liveEntitiesFor(entity)) {
      ref.read(liveRevisionProvider(e).notifier).bump();
    }
  }

  /// Everything the channels cover, e.g. when the app returns to the
  /// foreground after events may have been missed. A no-op in the demo flavor.
  void refreshAll() {
    if (ref.read(flavorProvider).useDemoData) return;
    _refresh(const ['site']);
    if (ref.read(sessionProvider).value != null) _refresh(const ['member']);
  }
}
