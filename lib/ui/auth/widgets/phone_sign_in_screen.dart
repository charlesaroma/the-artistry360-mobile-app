// ─── Phone Sign In Screen ─────────────────────────────────────────
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';
import 'package:artistry360_stream/ui/auth/view_models/auth_viewmodel.dart';
import 'package:artistry360_stream/ui/auth/widgets/auth_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/auth_backdrop.dart';
import 'package:artistry360_stream/ui/core/view_models/session_viewmodel.dart';

/// Two steps: a Ugandan mobile number, then the 6-digit code texted to it.
/// A new number creates an account; a known one signs in.
class PhoneSignInScreen extends ConsumerStatefulWidget {
  const PhoneSignInScreen({super.key});

  @override
  ConsumerState<PhoneSignInScreen> createState() => _PhoneSignInScreenState();
}

class _PhoneSignInScreenState extends ConsumerState<PhoneSignInScreen> {
  static const _resendAfter = 30;
  final _number = TextEditingController();
  final _code = TextEditingController();
  String? _phone; // set once a code is sent
  bool _busy = false;
  String? _error;
  int _wait = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _number.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _step(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Failure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _send() => _step(() async {
        final phone = normalizePhone(_number.text);
        if (phone == null) throw const Invalid('Enter a Ugandan mobile number, like 0772 123 456.');
        await ref.read(authStepsProvider.notifier).requestOtp(phone);
        setState(() => _phone = phone);
        _startWait();
      });

  void _startWait() {
    _timer?.cancel();
    setState(() => _wait = _resendAfter);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _wait <= 1) {
        t.cancel();
        if (mounted) setState(() => _wait = 0);
      } else {
        setState(() => _wait--);
      }
    });
  }

  Future<void> _verify() => _step(() async {
        if (!isOtpCode(_code.text)) throw const Invalid('Enter the 6-digit code.');
        await ref.read(sessionProvider.notifier).verifyOtp(phone: _phone!, code: _code.text.trim());
      });

  @override
  Widget build(BuildContext context) {
    final sent = _phone != null;
    return AuthBackdrop(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: Alignment.centerLeft, child: BackButton(onPressed: sent ? () => setState(() => _phone = null) : null)),
        AuthHeading(
          title: sent ? 'Enter the code' : 'Use your phone',
          subtitle: sent ? 'We texted a 6-digit code to $_phone.' : "We'll text you a code. Standard SMS rates may apply.",
        ),
        const SizedBox(height: AppSpace.xl),
        if (!sent)
          TextField(
            controller: _number,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            onSubmitted: (_) => _send(),
            decoration: const InputDecoration(labelText: 'Mobile number', hintText: '0772 123 456', prefixText: '🇺🇬  '),
          )
        else
          TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: AppText.title.copyWith(letterSpacing: 12),
            onChanged: (v) => v.length == 6 ? _verify() : null,
            decoration: const InputDecoration(counterText: '', hintText: '••••••'),
          ),
        AuthError(_error),
        const SizedBox(height: AppSpace.lg),
        AppButton(label: sent ? 'Continue' : 'Send code', expand: true, loading: _busy, onPressed: _busy ? null : (sent ? _verify : _send)),
        if (sent)
          TextButton(
            onPressed: _wait > 0 || _busy ? null : _send,
            child: Text(_wait > 0 ? 'Send a new code in ${_wait}s' : 'Send a new code', style: AppText.small.copyWith(color: _wait > 0 ? AppColors.textMuted : AppColors.brand)),
          ),
      ]),
    );
  }
}
