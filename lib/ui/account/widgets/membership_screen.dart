// ─── Membership Screen ────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/view_models/catalogue_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// The plan (change, cancel, resume), films rented, payment history and
/// Restore purchases. Store plans are cancelled in the store (their rule);
/// website plans right here.
class MembershipScreen extends ConsumerWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(sessionProvider).value;
    if (member == null) return const Scaffold();
    final titles = ref.watch(titlesProvider).value ?? const [];
    final rented = [for (final id in member.purchases) titles.where((t) => t.id == id).firstOrNull?.title ?? id];

    return AccountPage(title: 'Membership', children: [
      _PlanCard(member),
      if (rented.isNotEmpty)
        AccountGroup(title: 'Films you rented', children: [
          for (final t in rented) AccountTile(icon: Icons.movie_outlined, title: t, subtitle: 'Watch for 24 hours after paying'),
        ]),
      const _History(),
      AccountGroup(children: [
        AccountTile(
          icon: Icons.restore_rounded,
          title: 'Restore purchases',
          subtitle: 'Paid in the app but something is locked?',
          onTap: () async {
            try {
              await ref.read(checkoutProvider.notifier).restore();
              if (context.mounted) say(context, 'Checking your purchases. Anything found is added to your account.');
            } on Failure catch (e) {
              if (context.mounted) say(context, e.message);
            }
          },
        ),
      ]),
    ]);
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard(this.member);
  final Member member;

  Future<void> _run(BuildContext context, Future<void> Function() action, String done) async {
    try {
      await action();
      if (context.mounted) say(context, done);
    } on Failure catch (e) {
      if (context.mounted) say(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sub = member.subscription;
    final actions = ref.read(accountActionsProvider.notifier);
    if (sub == null || !sub.isActive) {
      return AccountGroup(title: 'Your plan', children: [
        const AccountTile(icon: Icons.workspace_premium_outlined, title: 'No plan', subtitle: 'Free titles only, with ads'),
        Padding(padding: const EdgeInsets.all(AppSpace.lg), child: AppButton(label: 'See plans', expand: true, onPressed: () => context.push(Routes.plans))),
      ]);
    }
    final plan = ref.watch(storeCatalogProvider).value?.plans.where((p) => p.id == sub.planId).firstOrNull;
    final where = switch (sub.source) {
      BillingSource.appStore => 'Billed through the App Store',
      BillingSource.googlePlay => 'Billed through Google Play',
      BillingSource.web => 'Billed on the website (PesaPal)',
    };

    return AccountGroup(title: 'Your plan', children: [
      AccountTile(
        icon: Icons.workspace_premium_rounded,
        title: plan == null ? 'Your plan' : '${plan.name} · ${plan.priceLabel} / ${plan.interval.per}',
        subtitle: '${sub.cancelAtPeriodEnd ? 'Ends' : 'Renews'} ${shortDate(sub.renewsAt)} · $where',
      ),
      AccountTile(icon: Icons.swap_horiz_rounded, title: 'Change plan', onTap: () => context.push(Routes.plans)),
      if (sub.source == BillingSource.web && sub.cancelAtPeriodEnd)
        AccountTile(
          icon: Icons.play_circle_outline_rounded,
          title: 'Keep my plan',
          subtitle: 'Undo the cancellation before ${shortDate(sub.renewsAt)}',
          onTap: () => _run(context, actions.resumePlan, 'Your plan will renew as usual.'),
        )
      else if (sub.source == BillingSource.web)
        AccountTile(
          icon: Icons.cancel_outlined,
          title: 'Cancel plan',
          danger: true,
          onTap: () async {
            final ok = await confirmAction(
              context,
              title: 'Cancel your plan?',
              message: "You'll keep watching until ${shortDate(sub.renewsAt)}, then it won't renew. No refund for the rest of the period.",
              confirm: 'Cancel plan',
              danger: true,
            );
            if (ok && context.mounted) await _run(context, actions.cancelPlan, 'Cancelled. You can watch until ${shortDate(sub.renewsAt)}.');
          },
        )
      else
        AccountTile(
          icon: Icons.open_in_new_rounded,
          title: 'Cancel or manage in ${sub.source == BillingSource.appStore ? 'the App Store' : 'Google Play'}',
          subtitle: 'Store plans can only be changed there',
          onTap: () => WebLinks.openApp(WebLinks.storeSubscriptions(apple: sub.source == BillingSource.appStore)),
        ),
    ]);
  }
}

class _History extends ConsumerWidget {
  const _History();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(paymentHistoryProvider);
    return AccountGroup(title: 'Payment history', children: [
      ...history.when(
        loading: () => [const Padding(padding: EdgeInsets.all(AppSpace.lg), child: Center(child: CircularProgressIndicator()))],
        error: (e, _) => [AccountTile(icon: Icons.error_outline_rounded, title: e is Failure ? e.message : "History didn't load.", onTap: () => ref.invalidate(paymentHistoryProvider))],
        data: (list) => list.isEmpty
            ? [const AccountTile(icon: Icons.receipt_long_outlined, title: 'No payments yet')]
            : [
                for (final p in list)
                  AccountTile(
                    icon: Icons.receipt_long_outlined,
                    title: p.description,
                    subtitle: '${shortDate(p.date)} · ${p.method}${p.refunded ? ' · refunded' : ''}',
                    trailing: Text(p.amountLabel, style: AppText.bodyStrong.copyWith(fontSize: 14)),
                  ),
              ],
      ),
    ]);
  }
}
