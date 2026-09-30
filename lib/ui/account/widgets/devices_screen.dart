// ─── Devices Screen ───────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/utils/dates.dart';

/// Where the account is signed in: sign one out, or all of them.
class DevicesScreen extends ConsumerWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(accountActionsProvider.notifier);
    Future<void> run(Future<void> Function() action, String done) async {
      try {
        await action();
        if (context.mounted) say(context, done);
      } on Failure catch (e) {
        if (context.mounted) say(context, e.message);
      }
    }

    return AccountPage(
      title: 'Devices',
      intro: "If you don't recognise one, sign it out and change your password.",
      children: [
        ...ref.watch(devicesProvider).when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [ErrorView(error: e, onRetry: () => ref.invalidate(devicesProvider))],
              data: (list) => [
                AccountGroup(children: [
                  for (final d in list)
                    AccountTile(
                      icon: switch (d.kind) {
                        DeviceKind.phone => Icons.phone_iphone_rounded,
                        DeviceKind.tablet => Icons.tablet_mac_rounded,
                        DeviceKind.tv => Icons.tv_rounded,
                        DeviceKind.browser => Icons.laptop_mac_rounded,
                      },
                      title: d.name,
                      subtitle: [if (d.current) 'This device' else 'Active ${timeAgo(d.lastActive)}', if (d.place.isNotEmpty) d.place].join(' · '),
                      trailing: d.current
                          ? null
                          : TextButton(
                              onPressed: () => run(() => actions.signOutDevice(d.id), '${d.name} was signed out.'),
                              child: const Text('Sign out'),
                            ),
                    ),
                ]),
              ],
            ),
        OutlinedButton(
          onPressed: () async {
            final ok = await confirmAction(context, title: 'Sign out everywhere?', message: 'Every device, this one included, will need to sign in again.', confirm: 'Sign out everywhere', danger: true);
            if (ok) await run(actions.signOutEverywhere, 'Signed out everywhere.');
          },
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: AppColors.danger, shape: const StadiumBorder()),
          child: const Text('Sign out everywhere'),
        ),
      ],
    );
  }
}
