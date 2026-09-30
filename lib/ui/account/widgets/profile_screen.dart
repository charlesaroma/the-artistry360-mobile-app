// ─── Profile Screen ───────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/account/widgets/profile_sheets.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// Name, email, phone and password, and the ways to sign in. Sensitive
/// changes ask for the password or a code; the server checks again.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(sessionProvider).value;
    if (m == null) return const Scaffold();
    Future<void> open(ProfileChange c, String done) async {
      if (await showProfileSheet(context, c, m) && context.mounted) say(context, done);
    }

    return AccountPage(title: 'Profile and sign-in', children: [
      AccountGroup(title: 'Profile', children: [
        AccountTile(icon: Icons.badge_outlined, title: 'Name', subtitle: m.name, onTap: () => open(ProfileChange.name, 'Name saved.')),
        AccountTile(icon: Icons.mail_outline_rounded, title: 'Email', subtitle: m.email.isEmpty ? 'Add an email' : m.email, onTap: () => open(ProfileChange.email, 'Email changed. We let your old address know.')),
        AccountTile(icon: Icons.phone_iphone_rounded, title: 'Phone', subtitle: m.phone ?? 'Add a phone number', onTap: () => open(ProfileChange.phone, 'Phone number saved.')),
      ]),
      AccountGroup(title: 'Sign-in', children: [
        AccountTile(
          icon: Icons.password_rounded,
          title: m.hasPassword ? 'Change password' : 'Set a password',
          subtitle: m.hasPassword ? null : 'Also sign in with your email',
          onTap: () => open(ProfileChange.password, 'Password saved. Your other devices were signed out.'),
        ),
        for (final method in const [SignInMethod.google, SignInMethod.apple, SignInMethod.phone]) _MethodTile(member: m, method: method),
      ]),
    ]);
  }
}

class _MethodTile extends ConsumerWidget {
  const _MethodTile({required this.member, required this.method});
  final Member member;
  final SignInMethod method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = member.methods.contains(method);
    final name = switch (method) {
      SignInMethod.google => 'Google',
      SignInMethod.apple => 'Apple',
      SignInMethod.phone => 'Phone number',
      SignInMethod.password => 'Password',
    };
    final actions = ref.read(accountActionsProvider.notifier);
    return AccountTile(
      icon: switch (method) {
        SignInMethod.apple => Icons.apple,
        SignInMethod.phone => Icons.sms_outlined,
        _ => Icons.account_circle_outlined,
      },
      title: name,
      subtitle: on ? 'Connected' : 'Not connected',
      trailing: method == SignInMethod.phone && !on
          ? null
          : TextButton(
              onPressed: on && !member.canRemove(method)
                  ? null
                  : () async {
                      if (on && !await confirmAction(context, title: 'Disconnect $name?', message: "You won't be able to sign in with $name any more.", confirm: 'Disconnect')) return;
                      try {
                        on ? await actions.disconnect(method) : await actions.connect(method);
                        if (context.mounted) say(context, on ? '$name disconnected.' : '$name connected.');
                      } on Failure catch (e) {
                        if (context.mounted) say(context, e.message);
                      }
                    },
              style: TextButton.styleFrom(foregroundColor: on ? AppColors.textSecondary : AppColors.brand),
              child: Text(on ? 'Disconnect' : 'Connect'),
            ),
    );
  }
}
