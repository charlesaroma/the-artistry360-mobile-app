// ─── Privacy Screen ───────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// The Privacy Policy, and deleting the account (App Store rule 5.1.1(v)).
/// A store subscription must be cancelled in the store first, or it keeps
/// charging; Apple requires saying so.
class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  final _confirm = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _confirm.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete(Member m) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(accountActionsProvider.notifier).deleteAccount(password: m.hasPassword ? _password.text : null);
    } on Failure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(sessionProvider).value;
    if (m == null) return const Scaffold();
    final storePlan = m.isSubscribed && m.subscription!.source != BillingSource.web;

    return AccountPage(title: 'Privacy and data', children: [
      AccountGroup(children: [
        AccountTile(icon: Icons.policy_outlined, title: 'Privacy Policy', subtitle: 'What we collect and why', onTap: () => context.push(Routes.legal('privacy'))),
      ]),
      AccountGroup(title: 'Delete account', children: [
        Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(
              'Deletes your account and everything tied to it: My List, progress, ratings and comments. '
              'Payment records are kept only as long as the law requires, without your details. An active plan stops at once, with no refund.',
              style: AppText.small,
            ),
            if (storePlan) ...[
              const SizedBox(height: AppSpace.md),
              Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadii.tile)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Cancel your store subscription first', style: AppText.bodyStrong.copyWith(fontSize: 14, color: AppColors.warning)),
                  const SizedBox(height: 4),
                  Text("Deleting your account doesn't stop the store from charging you.", style: AppText.small),
                  TextButton(
                    onPressed: () => WebLinks.openApp(WebLinks.storeSubscriptions(apple: m.subscription!.source == BillingSource.appStore)),
                    child: const Text('Open my subscriptions'),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: AppSpace.lg),
            if (m.hasPassword) ...[
              TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Your password')),
              const SizedBox(height: AppSpace.md),
            ],
            TextField(controller: _confirm, onChanged: (_) => setState(() {}), autocorrect: false, decoration: const InputDecoration(labelText: 'Type DELETE to confirm')),
            if (_error != null) Padding(padding: const EdgeInsets.only(top: AppSpace.sm), child: Text(_error!, style: AppText.small.copyWith(color: AppColors.danger))),
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: 'Delete my account',
              expand: true,
              loading: _busy,
              onPressed: confirmsDelete(_confirm.text) && !_busy ? () => _delete(m) : null,
            ),
          ]),
        ),
      ]),
    ]);
  }
}
