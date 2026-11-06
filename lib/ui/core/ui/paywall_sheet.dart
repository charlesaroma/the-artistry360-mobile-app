// ─── Paywall Sheet ────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/film.dart';
import 'package:artistry360_stream/domain/models/store_catalog.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/app_sheet.dart';
import 'package:artistry360_stream/ui/core/ui/plan_card.dart';
import 'package:artistry360_stream/ui/core/ui/purchase_fine_print.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// Opens the ways to watch [film]: rent it, or pick a plan. Resolves true
/// once the member can watch it.
Future<bool> showPaywall(BuildContext context, Film film) async =>
    await showAppSheet<bool>(context, title: 'Watch ${film.title}', child: _Paywall(film)) ?? false;

class _Paywall extends ConsumerStatefulWidget {
  const _Paywall(this.film);
  final Film film;

  @override
  ConsumerState<_Paywall> createState() => _PaywallState();
}

class _PaywallState extends ConsumerState<_Paywall> {
  String? _planId;

  Future<void> _buy(Future<CheckoutResult> Function() purchase) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await purchase() == CheckoutResult.done) {
        navigator.pop(true);
        messenger.showSnackBar(SnackBar(content: Text("You're all set. Enjoy ${widget.film.title}.")));
      }
    } on Failure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(checkoutProvider);
    final checkout = ref.read(checkoutProvider.notifier);
    return ref.watch(storeCatalogProvider).when(
          loading: () => const Padding(padding: EdgeInsets.all(AppSpace.huge), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(storeCatalogProvider)),
          data: (catalog) {
            final rental = widget.film.access == AccessTier.payPerView ? catalog.films[widget.film.id] : null;
            final quote = rental?.quoteAt(DateTime.now());
            final plans = widget.film.access == AccessTier.subscription ? catalog.plans : const <Plan>[];
            final plan = plans.where((p) => p.id == _planId).firstOrNull ?? plans.where((p) => p.highlight).firstOrNull ?? plans.firstOrNull;
            if (rental == null && plan == null) {
              return const EmptyState(icon: Icons.lock_outline_rounded, message: "This title isn't on sale in the app right now.");
            }
            return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(AppSpace.xl, 0, AppSpace.xl, AppSpace.md), children: [
              // ── Rent this film ──
              if (rental != null) ...[
                Text('Rent this film', style: AppText.subheading),
                const SizedBox(height: AppSpace.xs),
                Text('Yours to watch for ${catalog.rentalHours} hours from when you pay.', style: AppText.small),
                if (quote!.stage.label.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(quote.changesAt == null ? quote.stage.label : '${quote.stage.label} until ${shortDate(quote.changesAt!)}', style: AppText.small.copyWith(color: AppColors.brand, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: AppSpace.lg),
                AppButton(
                  label: 'Rent for ${quote.priceLabel}',
                  icon: Icons.play_arrow_rounded,
                  expand: true,
                  loading: busy == rental.titleId,
                  onPressed: busy == null ? () => _buy(() => checkout.rent(rental)) : null,
                ),
              ],
              // ── Or a plan ──
              if (plan != null) ...[
                Text('Choose a plan', style: AppText.subheading),
                const SizedBox(height: AppSpace.xs),
                Text('Every film, series and documentary, with no ads.', style: AppText.small),
                const SizedBox(height: AppSpace.lg),
                for (final p in plans) ...[
                  PlanCard(plan: p, selected: p.id == plan.id, onTap: () => setState(() => _planId = p.id)),
                  const SizedBox(height: AppSpace.md),
                ],
                AppButton(
                  label: 'Subscribe · ${plan.priceLabel} / ${plan.interval.per}',
                  expand: true,
                  loading: busy == plan.id,
                  onPressed: busy == null ? () => _buy(() => checkout.subscribe(plan)) : null,
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              PurchaseFinePrint(subscription: plan != null),
            ]);
          },
        );
  }
}
