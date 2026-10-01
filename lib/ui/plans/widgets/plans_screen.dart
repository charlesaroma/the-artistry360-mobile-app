// ─── Plans Screen ─────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/core/ui/plan_card.dart';
import 'package:artistry360_stream/ui/core/ui/purchase_fine_print.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// Every plan the Studio offers, with the store's prices: choose one and
/// subscribe through Apple or Google. The member's current plan is marked.
class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  String? _planId;

  Future<void> _subscribe() async {
    final plans = ref.read(storeCatalogProvider).value?.plans ?? const [];
    final plan = plans.where((p) => p.id == _planId).firstOrNull ?? plans.firstOrNull;
    if (plan == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await ref.read(checkoutProvider.notifier).subscribe(plan) == CheckoutResult.done) {
        messenger.showSnackBar(SnackBar(content: Text('Welcome to ${plan.name}. Everything is unlocked.')));
      }
    } on Failure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = ref.watch(sessionProvider.select((s) => s.value?.subscription));
    final current = sub != null && sub.isActive ? sub.planId : null;
    final busy = ref.watch(checkoutProvider);

    return Scaffold(
      appBar: AppBar(),
      body: ref.watch(storeCatalogProvider).when(
            loading: () => const Center(child: OrbitMark(height: 56, motion: OrbitMotion.spin)),
            error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(storeCatalogProvider)),
            data: (catalog) {
              final plans = catalog.plans;
              _planId ??= current ?? plans.where((p) => p.highlight).firstOrNull?.id ?? plans.firstOrNull?.id;
              final chosen = plans.where((p) => p.id == _planId).firstOrNull;
              return ListView(
                padding: readableInsets(context).copyWith(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.xl),
                children: [
                  // ── Header ──
                  Semantics(header: true, child: Text(current == null ? 'Choose your plan' : 'Your plan', style: AppText.title)),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    current == null
                        ? 'Every film, series and class replay. No ads. Watch on the app and the web.'
                        : 'Renews ${shortDate(sub!.renewsAt)}. Switch plans here; cancel any time in your store subscriptions.',
                    style: AppText.lead.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  // ── Plans ──
                  for (final p in plans) ...[
                    PlanCard(plan: p, selected: p.id == _planId, current: p.id == current, onTap: () => setState(() => _planId = p.id)),
                    const SizedBox(height: AppSpace.md),
                  ],
                  const SizedBox(height: AppSpace.sm),
                  AppButton(
                    label: chosen == null ? 'Subscribe' : (chosen.id == current ? 'This is your plan' : 'Subscribe · ${chosen.priceLabel} / ${chosen.interval.per}'),
                    expand: true,
                    large: true,
                    loading: busy != null,
                    onPressed: chosen == null || chosen.id == current || busy != null ? null : _subscribe,
                  ),
                  const SizedBox(height: AppSpace.lg),
                  const PurchaseFinePrint(),
                ],
              );
            },
          ),
    );
  }
}
