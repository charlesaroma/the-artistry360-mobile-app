// ─── Forgot Password Screen ───────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/auth/view_models/auth_viewmodel.dart';
import 'package:artistry360_stream/ui/auth/widgets/auth_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/auth_backdrop.dart';

/// Emails a reset link. The reply is the same whether or not the email has
/// an account, so the screen can't be used to find out who's a member.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final problem = emailProblem(_email.text);
    if (problem != null) return setState(() => _error = problem);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authStepsProvider.notifier).requestPasswordReset(_email.text.trim());
      setState(() => _sent = true);
    } on Failure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackdrop(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Align(alignment: Alignment.centerLeft, child: BackButton()),
        AuthHeading(
          title: _sent ? 'Check your email' : 'Reset your password',
          subtitle: _sent
              ? 'If ${_email.text.trim()} has an account, a link to choose a new password is on its way. It works for 1 hour.'
              : "Enter your account's email and we'll send you a link to choose a new password.",
        ),
        const SizedBox(height: AppSpace.xl),
        if (!_sent) ...[
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _send(),
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          AuthError(_error),
          const SizedBox(height: AppSpace.lg),
          AppButton(label: 'Send link', expand: true, loading: _busy, onPressed: _busy ? null : _send),
        ] else ...[
          AppButton(label: 'Back to sign in', expand: true, onPressed: () => context.go(Routes.signIn)),
          TextButton(onPressed: () => setState(() => _sent = false), child: Text('Use a different email', style: AppText.small.copyWith(color: AppColors.brand))),
        ],
      ]),
    );
  }
}
