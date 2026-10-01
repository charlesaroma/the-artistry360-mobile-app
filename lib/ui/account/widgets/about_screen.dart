// ─── About Screen ─────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';

/// Who makes the app and which version this is, in plain words. The
/// open-source licences (required, but technical) sit in one row at the end.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).value ?? '';
    return AccountPage(title: 'About', children: [
      // ── The app ──
      Center(
        child: Column(children: [
          const SizedBox(height: AppSpace.lg),
          const OrbitMark(height: 44, wordmark: true),
          const SizedBox(height: AppSpace.lg),
          if (version.isNotEmpty) Text('Version $version', style: AppText.small),
          const SizedBox(height: AppSpace.md),
          Text(
            'Films, series and class replays from The Artistry360, made in Kampala.',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpace.xxl),
        ]),
      ),
      AccountGroup(children: [
        AccountTile(icon: Icons.description_outlined, title: 'Terms of Use', onTap: () => context.push(Routes.legal('terms'))),
        AccountTile(icon: Icons.policy_outlined, title: 'Privacy Policy', onTap: () => context.push(Routes.legal('privacy'))),
        AccountTile(icon: Icons.support_agent_rounded, title: 'Help and support', onTap: () => context.push(Routes.help)),
      ]),
      AccountGroup(children: [
        AccountTile(
          icon: Icons.code_rounded,
          title: 'Open-source licences',
          subtitle: 'The software libraries this app is built with',
          onTap: () => showLicensePage(context: context, applicationName: 'The Artistry360', applicationVersion: version),
        ),
      ]),
      Text('© ${DateTime.now().year} Thee Artistry360 (U) SMC Ltd, Kampala, Uganda', textAlign: TextAlign.center, style: AppText.caption),
    ]);
  }
}
