// ─── App ──────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/routing/router.dart';
import 'package:artistry360_stream/ui/core/themes/theme.dart';
import 'package:artistry360_stream/ui/core/view_models/live_updates_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// The root widget, shared by every entry point (main*.dart).
class Artistry360App extends ConsumerStatefulWidget {
  const Artistry360App({super.key});

  @override
  ConsumerState<Artistry360App> createState() => _Artistry360AppState();
}

class _Artistry360AppState extends ConsumerState<Artistry360App> {
  /// Back from the background after this long: events may have been missed
  /// while the socket was asleep, so refresh what the channels cover.
  static const _staleAfter = Duration(seconds: 30);

  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: () {
        final hiddenAt = _hiddenAt;
        _hiddenAt = null;
        if (hiddenAt != null && DateTime.now().difference(hiddenAt) >= _staleAfter) {
          ref.read(liveUpdatesProvider.notifier).refreshAll();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Studio edits arrive over the socket for as long as the app runs.
    ref.watch(liveUpdatesProvider);
    // A purchase confirmed outside a button press (a renewal, a restore, a
    // parent's approval) updates who is signed in, wherever the member is.
    ref.listen(purchaseUpdatesProvider, (_, next) => next.whenData(ref.read(sessionProvider.notifier).replace));
    return MaterialApp.router(
      title: 'The Artistry360',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
