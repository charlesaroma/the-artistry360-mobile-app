// ─── Account Parts ────────────────────────────────────────────────
// The building blocks every Account screen uses: a page with a big title,
// grouped cards of rows, and a confirm dialog.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// A section page: back, a big title, then [children], padded above the tabs.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.title, required this.children, this.intro});
  final String title;
  final String? intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: readableInsets(context).copyWith(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.section),
        children: [
          Semantics(header: true, child: Text(title, style: AppText.title)),
          if (intro != null) ...[const SizedBox(height: AppSpace.sm), Text(intro!, style: AppText.small)],
          const SizedBox(height: AppSpace.xl),
          ...children,
        ],
      ),
    );
  }
}

/// A titled group of rows on one card.
class AccountGroup extends StatelessWidget {
  const AccountGroup({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.sm),
              child: Semantics(
                header: true,
                child: Text(title!.toUpperCase(), style: AppText.caption.copyWith(letterSpacing: 1.6, fontWeight: FontWeight.w700)),
              ),
            ),
          // A Material surface (not a coloured box), so rows show their ripple.
          Material(
            color: AppColors.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.cardAll,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 56, color: Colors.white.withValues(alpha: 0.06)),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One row: an icon, a title, an optional value or subtitle, and a chevron
/// when it opens something.
class AccountTile extends StatelessWidget {
  const AccountTile({super.key, required this.icon, required this.title, this.subtitle, this.trailing, this.onTap, this.danger = false});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Red: destructive rows (delete account).
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;
    return ListTile(
      onTap: onTap,
      minTileHeight: 56,
      leading: Icon(icon, color: danger ? AppColors.danger : AppColors.textSecondary),
      title: Text(title, style: AppText.bodyStrong.copyWith(fontSize: 15, color: color)),
      subtitle: subtitle == null ? null : Text(subtitle!, style: AppText.small.copyWith(fontSize: 13)),
      // A right-hand control never takes over the row at large text sizes.
      trailing: trailing == null
          ? (onTap == null ? null : const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted))
          : ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.4),
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerRight, child: trailing),
            ),
    );
  }
}

/// Asks before something that can't be undone. Resolves true on confirm.
Future<bool> confirmAction(BuildContext context, {required String title, required String message, required String confirm, bool danger = false}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surfaceElevated,
      title: Text(title, style: AppText.subheading),
      content: Text(message, style: AppText.small),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: danger ? AppColors.danger : AppColors.brand),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Shows a short message at the foot of the screen.
void say(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));
