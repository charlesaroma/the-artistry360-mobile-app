// ─── Auth Parts ───────────────────────────────────────────────────
// Pieces every sign-in screen shares: the heading, the error line, the
// Google / Apple / phone buttons, and the "or" divider.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/brand/orbit_mark.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// The Orbit A mark, a title and one line under it.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const OrbitMark(height: 40),
        const SizedBox(height: AppSpace.xl),
        Semantics(header: true, child: Text(title, style: AppText.title)),
        const SizedBox(height: AppSpace.sm),
        Text(subtitle, style: AppText.small),
      ]);
}

/// A problem, read out by screen readers as soon as it appears.
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: AppSpace.md),
          child: Semantics(liveRegion: true, child: Text(message!, style: AppText.small.copyWith(color: AppColors.danger))),
        );
}

/// "or" between the form and the other ways in.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
        child: Row(children: [
          const Expanded(child: Divider()),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpace.md), child: Text('or', style: AppText.caption)),
          const Expanded(child: Divider()),
        ]),
      );
}

/// Continue with Google, with Apple (iPhone only; Apple requires it wherever
/// Google sign-in is offered), and with a phone number.
class OtherWaysIn extends ConsumerStatefulWidget {
  const OtherWaysIn({super.key, required this.onError});
  final ValueChanged<String?> onError;

  @override
  ConsumerState<OtherWaysIn> createState() => _OtherWaysInState();
}

class _OtherWaysInState extends ConsumerState<OtherWaysIn> {
  String? _busy;

  Future<void> _run(String which, Future<void> Function() signIn) async {
    setState(() => _busy = which);
    widget.onError(null);
    try {
      await signIn(); // the router moves on once the session has a member
    } on Failure catch (e) {
      widget.onError(e.message);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.read(sessionProvider.notifier);
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (ios) ...[
        _WayIn(label: 'Continue with Apple', icon: const Icon(Icons.apple, size: 22), busy: _busy == 'apple', onTap: () => _run('apple', session.signInWithApple)),
        const SizedBox(height: AppSpace.sm),
      ],
      _WayIn(
        label: 'Continue with Google',
        icon: Text('G', style: AppText.subheading.copyWith(color: const Color(0xFF4285F4), fontWeight: FontWeight.w800)),
        busy: _busy == 'google',
        onTap: () => _run('google', session.signInWithGoogle),
      ),
      const SizedBox(height: AppSpace.sm),
      _WayIn(label: 'Use a phone number', icon: const Icon(Icons.phone_iphone_rounded, size: 20), onTap: () => context.push(Routes.phone)),
    ]);
  }
}

class _WayIn extends StatelessWidget {
  const _WayIn({required this.label, required this.icon, required this.onTap, this.busy = false});
  final String label;
  final Widget icon;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: busy ? null : onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          foregroundColor: AppColors.textPrimary,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
          shape: const StadiumBorder(),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          SizedBox(width: 24, child: Center(child: busy ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)) : icon)),
          const SizedBox(width: AppSpace.sm),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong.copyWith(fontSize: 15))),
        ]),
      );
}
