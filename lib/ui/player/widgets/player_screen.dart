// ─── Player Screen ────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/player/view_models/player_viewmodel.dart';

/// Asks the server for permission to play (a short-lived grant), then plays.
/// The video itself arrives in step 6; this already shows the real states:
/// the brand loader, "not in your plan", offline with Try again.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key, required this.titleId, this.episodeId});
  final String titleId;
  final String? episodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grant = ref.watch(playbackProvider(titleId, episodeId: episodeId));
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: grant.when(
              loading: () => const OrbitMark(height: 64, motion: OrbitMotion.spin),
              error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(playbackProvider(titleId, episodeId: episodeId))),
              data: (_) => Padding(
                padding: const EdgeInsets.all(AppSpace.section),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const OrbitMark(height: 64, motion: OrbitMotion.press),
                  const SizedBox(height: AppSpace.xl),
                  Text('Ready to play', style: AppText.subheading),
                  const SizedBox(height: AppSpace.sm),
                  Text('The player arrives in the next build.', style: AppText.small, textAlign: TextAlign.center),
                ]),
              ),
            ),
          ),
          Positioned(
            top: AppSpace.sm,
            left: AppSpace.md,
            child: AppIconButton(icon: Icons.close_rounded, tooltip: 'Close', onPressed: () => Navigator.of(context).maybePop()),
          ),
        ]),
      ),
    );
  }
}
