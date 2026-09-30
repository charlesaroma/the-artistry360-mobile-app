// ─── App ──────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/routing/router.dart';
import 'package:artistry360_stream/ui/core/themes/theme.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// The root widget, shared by every entry point (main*.dart).
class Artistry360App extends ConsumerWidget {
  const Artistry360App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
