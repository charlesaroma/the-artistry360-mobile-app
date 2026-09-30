// ─── Purchase Fine Print ──────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/view_models/payments_viewmodel.dart';

/// What the stores require next to any purchase: how renewal and cancelling
/// work, who charges, and working links to the Terms and Privacy Policy
/// (App Store rule 3.1.2), plus Restore purchases.
class PurchaseFinePrint extends ConsumerWidget {
  const PurchaseFinePrint({super.key, this.subscription = true});

  /// A plan is on offer (renewal wording); false for a film rental only.
  final bool subscription;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final store = ios ? 'App Store' : 'Google Play';
    final account = ios ? 'Apple Account' : 'Google account';
    final text = subscription
        ? 'Payment is charged to your $account when you confirm. Plans renew automatically at the same price until you cancel, '
            'at least 24 hours before the renewal date, in your $store subscriptions. Films are rented for 48 hours from first play.'
        : 'Payment is charged to your $account when you confirm. The film is yours to watch for 48 hours from when you first press Play.';

    Widget link(String label, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary, minimumSize: const Size(44, 40), padding: const EdgeInsets.symmetric(horizontal: 8)),
          child: Text(label, style: AppText.caption.copyWith(color: AppColors.textSecondary, decoration: TextDecoration.underline)),
        );

    return Column(children: [
      Text(text, textAlign: TextAlign.center, style: AppText.caption.copyWith(height: 1.5)),
      const SizedBox(height: AppSpace.xs),
      Wrap(alignment: WrapAlignment.center, children: [
        link('Terms of Use', () => context.push(Routes.legal('terms'))),
        link('Privacy Policy', () => context.push(Routes.legal('privacy'))),
        link('Restore purchases', () async {
          final messenger = ScaffoldMessenger.of(context);
          try {
            await ref.read(checkoutProvider.notifier).restore();
            messenger.showSnackBar(const SnackBar(content: Text('Checking your purchases. Anything found is added to your account.')));
          } on Failure catch (e) {
            messenger.showSnackBar(SnackBar(content: Text(e.message)));
          }
        }),
      ]),
    ]);
  }
}
