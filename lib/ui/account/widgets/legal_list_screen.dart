// ─── Legal List Screen ────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';

/// Every legal page, shown in the app from the website's own text.
class LegalListScreen extends StatelessWidget {
  const LegalListScreen({super.key});

  static const _docs = [
    ('terms', 'Terms of Use', Icons.description_outlined),
    ('privacy', 'Privacy Policy', Icons.policy_outlined),
    ('refunds', 'Refunds and cancellation', Icons.currency_exchange_rounded),
    ('community', 'Community guidelines', Icons.groups_outlined),
    ('cookies', 'Cookies and ads', Icons.cookie_outlined),
    ('copyright', 'Copyright', Icons.copyright_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return AccountPage(title: 'Legal', children: [
      AccountGroup(children: [
        for (final (slug, title, icon) in _docs) AccountTile(icon: icon, title: title, onTap: () => context.push(Routes.legal(slug))),
      ]),
    ]);
  }
}
