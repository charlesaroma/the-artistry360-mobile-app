// ─── Profile Sheets ───────────────────────────────────────────────
// One sheet per change on Profile and sign-in. Each does one or two steps
// (details, then a code) and closes itself when done.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/member.dart';
import 'package:artistry360_stream/domain/use_cases/validate_input.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/app_sheet.dart';

enum ProfileChange { name, email, phone, password }

/// Opens the sheet for [change]. Resolves true when it was saved.
Future<bool> showProfileSheet(BuildContext context, ProfileChange change, Member member) async {
  final title = switch (change) {
    ProfileChange.name => 'Your name',
    ProfileChange.email => 'Change email',
    ProfileChange.phone => member.phone == null ? 'Add a phone number' : 'Change phone number',
    ProfileChange.password => member.hasPassword ? 'Change password' : 'Set a password',
  };
  return await showAppSheet<bool>(context, title: title, child: _ProfileSheet(change: change, member: member)) ?? false;
}

class _ProfileSheet extends ConsumerStatefulWidget {
  const _ProfileSheet({required this.change, required this.member});
  final ProfileChange change;
  final Member member;

  @override
  ConsumerState<_ProfileSheet> createState() => _ProfileSheetState();
}

class _ProfileSheetState extends ConsumerState<_ProfileSheet> {
  final _a = TextEditingController(); // name, new email, phone, or current password
  final _b = TextEditingController(); // password (email step), or new password
  final _code = TextEditingController();
  bool _codeStep = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.change == ProfileChange.name) _a.text = widget.member.name;
  }

  @override
  void dispose() {
    for (final c in [_a, _b, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final actions = ref.read(accountActionsProvider.notifier);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      switch ((widget.change, _codeStep)) {
        case (ProfileChange.name, _):
          await actions.updateName(_a.text);
          return navigator.pop(true);
        case (ProfileChange.email, false):
          await actions.requestEmailChange(newEmail: _a.text.trim(), password: _b.text);
          setState(() => _codeStep = true);
        case (ProfileChange.email, true):
          await actions.confirmEmailChange(newEmail: _a.text.trim(), code: _code.text);
          return navigator.pop(true);
        case (ProfileChange.phone, false):
          final phone = normalizePhone(_a.text) ?? (throw const Invalid('Enter a Ugandan mobile number, like 0772 123 456.'));
          await actions.requestPhoneChange(phone);
          setState(() => _codeStep = true);
        case (ProfileChange.phone, true):
          await actions.confirmPhoneChange(phone: normalizePhone(_a.text)!, code: _code.text);
          return navigator.pop(true);
        case (ProfileChange.password, _):
          await actions.setPassword(current: widget.member.hasPassword ? _a.text : null, next: _b.text);
          return navigator.pop(true);
      }
    } on Failure catch (e) {
      setState(() => _error = e is Invalid && e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    final fields = _codeStep
        ? [
            Text(widget.change == ProfileChange.email ? 'We sent a 6-digit code to ${_a.text.trim()}.' : 'We texted a 6-digit code to ${normalizePhone(_a.text)}.', style: AppText.small),
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Code', counterText: ''),
            ),
          ]
        : switch (widget.change) {
            ProfileChange.name => [TextField(controller: _a, autofocus: true, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Name'))],
            ProfileChange.email => [
                if (m.email.isNotEmpty) ...[Text('Now: ${m.email}', style: AppText.small), const SizedBox(height: AppSpace.md)],
                TextField(controller: _a, autofocus: true, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'New email')),
                if (m.hasPassword) ...[
                  const SizedBox(height: AppSpace.md),
                  TextField(controller: _b, obscureText: true, autofillHints: const [AutofillHints.password], decoration: const InputDecoration(labelText: 'Your password')),
                ],
              ],
            ProfileChange.phone => [TextField(controller: _a, autofocus: true, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile number', hintText: '0772 123 456'))],
            ProfileChange.password => [
                if (m.hasPassword) ...[
                  TextField(controller: _a, obscureText: true, autofillHints: const [AutofillHints.password], decoration: const InputDecoration(labelText: 'Current password')),
                  const SizedBox(height: AppSpace.md),
                ],
                TextField(controller: _b, obscureText: true, autofillHints: const [AutofillHints.newPassword], decoration: const InputDecoration(labelText: 'New password', helperText: 'At least 8 characters. Your other devices will be signed out.')),
              ],
          };

    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.sm, AppSpace.xl, MediaQuery.viewInsetsOf(context).bottom + AppSpace.md),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ...fields,
        if (_error != null) Padding(padding: const EdgeInsets.only(top: AppSpace.md), child: Text(_error!, style: AppText.small.copyWith(color: AppColors.danger))),
        const SizedBox(height: AppSpace.lg),
        AppButton(label: _codeStep ? 'Confirm' : (widget.change == ProfileChange.name || widget.change == ProfileChange.password ? 'Save' : 'Send code'), expand: true, loading: _busy, onPressed: _busy ? null : _submit),
      ]),
    );
  }
}
