// ─── Sign Up Screen ───────────────────────────────────────────────
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';
import 'package:artistry360_stream/routing/routes.dart';
import 'package:artistry360_stream/ui/auth/widgets/auth_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/auth_backdrop.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// A new account: name, email, password. The server's field errors show
/// under the right field.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  Map<String, String> _fields = const {};
  late final _terms = TapGestureRecognizer()..onTap = () => context.push(Routes.legal('terms'));
  late final _privacy = TapGestureRecognizer()..onTap = () => context.push(Routes.legal('privacy'));

  @override
  void dispose() {
    for (final c in [_name, _email, _password]) {
      c.dispose();
    }
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _fields = const {});
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).signUp(name: _name.text, email: _email.text, password: _password.text);
    } on Invalid catch (e) {
      setState(() {
        _error = e.message;
        _fields = e.fieldErrors;
      });
      _form.currentState!.validate();
    } on Failure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final link = AppText.small.copyWith(color: AppColors.brand, decoration: TextDecoration.underline);
    return AuthBackdrop(
      child: AutofillGroup(
        child: Form(
          key: _form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const AuthHeading(title: 'Create your account', subtitle: 'Films, series and class replays from The Artistry360, on your phone.'),
            const SizedBox(height: AppSpace.xl),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Your name'),
              validator: (v) => _fields['name'] ?? nameProblem(v ?? ''),
            ),
            const SizedBox(height: AppSpace.md),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => _fields['email'] ?? emailProblem(v ?? ''),
            ),
            const SizedBox(height: AppSpace.md),
            TextFormField(
              controller: _password,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(labelText: 'Password', helperText: 'At least 8 characters'),
              validator: (v) => _fields['password'] ?? passwordProblem(v ?? ''),
            ),
            AuthError(_error),
            const SizedBox(height: AppSpace.lg),
            AppButton(label: 'Create account', expand: true, loading: _busy, onPressed: _busy ? null : _submit),
            const SizedBox(height: AppSpace.md),
            Text.rich(
              TextSpan(style: AppText.small, children: [
                const TextSpan(text: 'By creating an account you agree to our '),
                TextSpan(text: 'Terms of Use', style: link, recognizer: _terms),
                const TextSpan(text: ' and '),
                TextSpan(text: 'Privacy Policy', style: link, recognizer: _privacy),
                const TextSpan(text: '. You must be 18 or older.'),
              ]),
              textAlign: TextAlign.center,
            ),
            const OrDivider(),
            OtherWaysIn(onError: (e) => setState(() => _error = e)),
            const SizedBox(height: AppSpace.lg),
            Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('Have an account?', style: AppText.small),
              TextButton(onPressed: () => context.go(Routes.signIn), child: const Text('Sign in')),
            ]),
          ]),
        ),
      ),
    );
  }
}
