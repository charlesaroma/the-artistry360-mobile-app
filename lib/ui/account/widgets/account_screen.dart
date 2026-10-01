// ─── Account Screen ───────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// The Account tab: the member, then every setting in groups. Everything
/// happens in the app; nothing links to the website (docs/06-account.md).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(sessionProvider).value;
    if (member == null) return const Scaffold();
    void go(String route) => context.push(route);

    return Scaffold(
      body: ListView(
        padding: readableInsets(context).copyWith(top: MediaQuery.paddingOf(context).top + AppSpace.md, bottom: MediaQuery.paddingOf(context).bottom + AppSpace.section),
        children: [
          Semantics(header: true, child: Text('Account', style: AppText.title)),
          const SizedBox(height: AppSpace.lg),
          _Header(member),
          const SizedBox(height: AppSpace.xl),
          AccountGroup(title: 'Membership', children: [
            AccountTile(icon: Icons.workspace_premium_outlined, title: 'Membership and payments', subtitle: _planLine(ref, member), onTap: () => go(Routes.membership)),
          ]),
          AccountGroup(title: 'Your account', children: [
            AccountTile(icon: Icons.person_outline_rounded, title: 'Profile and sign-in', subtitle: 'Name, email, phone, password', onTap: () => go(Routes.profile)),
            AccountTile(icon: Icons.devices_rounded, title: 'Devices', subtitle: 'Where you are signed in', onTap: () => go(Routes.devices)),
          ]),
          AccountGroup(title: 'This app', children: [
            AccountTile(icon: Icons.play_circle_outline_rounded, title: 'Playback', subtitle: 'Auto next, subtitles, data use', onTap: () => go(Routes.playback)),
            AccountTile(icon: Icons.notifications_none_rounded, title: 'Notifications', onTap: () => go(Routes.notifications)),
          ]),
          AccountGroup(title: 'Activity and privacy', children: [
            AccountTile(icon: Icons.history_rounded, title: 'Viewing activity', onTap: () => go(Routes.activity)),
            AccountTile(icon: Icons.shield_outlined, title: 'Privacy and data', onTap: () => go(Routes.privacy)),
          ]),
          AccountGroup(title: 'Help', children: [
            AccountTile(icon: Icons.help_outline_rounded, title: 'Help and support', onTap: () => go(Routes.help)),
            AccountTile(icon: Icons.gavel_rounded, title: 'Legal', subtitle: 'Terms, privacy, refunds and more', onTap: () => go(Routes.legalList)),
            AccountTile(
              icon: Icons.info_outline_rounded,
              title: 'About',
              subtitle: 'Version ${ref.watch(appVersionProvider).value ?? ''}',
              onTap: () => showLicensePage(context: context, applicationName: 'The Artistry360', applicationVersion: ref.read(appVersionProvider).value),
            ),
          ]),
          OutlinedButton.icon(
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: AppColors.textPrimary, shape: const StadiumBorder()),
          ),
        ],
      ),
    );
  }

  /// "Monthly · renews 23 Oct", "Monthly · ends 23 Oct", or "No plan".
  static String _planLine(WidgetRef ref, Member m) {
    final sub = m.subscription;
    if (sub == null || !sub.isActive) return 'No plan · see plans';
    final name = ref.watch(storeCatalogProvider).value?.plans.where((p) => p.id == sub.planId).firstOrNull?.name ?? 'Plan';
    return '$name · ${sub.cancelAtPeriodEnd ? 'ends' : 'renews'} ${shortDate(sub.renewsAt)}';
  }
}

class _Header extends StatelessWidget {
  const _Header(this.member);
  final Member member;

  @override
  Widget build(BuildContext context) {
    final initials = member.name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2).map((w) => w[0].toUpperCase()).join();
    return Row(children: [
      CircleAvatar(
        radius: 30,
        backgroundColor: AppColors.brand.withValues(alpha: 0.18),
        child: Text(initials.isEmpty ? '?' : initials, style: AppText.heading.copyWith(color: AppColors.brand)),
      ),
      const SizedBox(width: AppSpace.lg),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(member.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.subheading),
          Text(member.email.isNotEmpty ? member.email : (member.phone ?? ''), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.small),
          const SizedBox(height: AppSpace.xs),
          _PlanBadge(active: member.isSubscribed),
        ]),
      ),
    ]);
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.success : AppColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: AppRadii.pillAll),
      child: Text(active ? 'Member' : 'Free account', style: AppText.caption.copyWith(color: color, fontWeight: FontWeight.w700)),
    );
  }
}
