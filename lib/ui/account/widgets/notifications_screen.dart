// ─── Notifications Screen ─────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/account.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// What the app may notify about. Account and billing messages always come.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(notificationSettingsProvider).value ?? const NotificationPrefs();
    Future<void> set(NotificationPrefs Function(NotificationPrefs) change) async {
      try {
        await ref.read(notificationSettingsProvider.notifier).set(change);
      } on Failure catch (e) {
        if (context.mounted) say(context, e.message);
      }
    }

    SwitchListTile row(String title, String hint, bool value, ValueChanged<bool>? onChanged) => SwitchListTile(
          value: value,
          onChanged: onChanged,
          title: Text(title, style: AppText.bodyStrong.copyWith(fontSize: 15)),
          subtitle: Text(hint, style: AppText.small.copyWith(fontSize: 13)),
        );

    return AccountPage(title: 'Notifications', intro: 'Your phone asks for permission the first time one is turned on.', children: [
      AccountGroup(children: [
        row('New releases', 'New films, series and class replays.', p.newReleases, (v) => set((x) => x.copyWith(newReleases: v))),
        row('Reminders', "Live classes, and titles you saved when they're out.", p.reminders, (v) => set((x) => x.copyWith(reminders: v))),
        row('Account and billing', 'Receipts, renewals and security alerts. Always on.', true, null),
      ]),
    ]);
  }
}
