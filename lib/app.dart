// ─── App ──────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/routing/router.dart';
import 'package:artistry360_stream/ui/core/themes/theme.dart';

/// The root widget, shared by every entry point (main*.dart).
class Artistry360App extends ConsumerWidget {
  const Artistry360App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'The Artistry360',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
