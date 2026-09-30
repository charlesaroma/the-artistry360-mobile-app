// ─── Help Screen ──────────────────────────────────────────────────
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/config/links.dart';
import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/ui/account/view_models/account_viewmodel.dart';
import 'package:artistry360_stream/ui/account/widgets/account_parts.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/app_sheet.dart';

/// Answers first, then a person: WhatsApp or email, or a problem report
/// that carries the app version and phone, so support can help faster.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final faq = ref.watch(faqProvider).value ?? const [];
    return AccountPage(title: 'Help and support', children: [
      if (faq.isNotEmpty)
        AccountGroup(title: 'Questions', children: [
          for (final q in faq)
            ExpansionTile(
              shape: const Border(),
              iconColor: AppColors.brand,
              title: Text(q.question, style: AppText.bodyStrong.copyWith(fontSize: 15)),
              childrenPadding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
              children: [Text(q.answer, style: AppText.small)],
            ),
        ]),
      AccountGroup(title: 'Talk to us', children: [
        AccountTile(icon: Icons.forum_outlined, title: 'WhatsApp', subtitle: '+256 773 897 080', onTap: () => WebLinks.openApp(WebLinks.supportWhatsApp())),
        AccountTile(icon: Icons.mail_outline_rounded, title: 'Email', subtitle: 'theartistry360@gmail.com', onTap: () => WebLinks.openApp(WebLinks.supportEmail())),
        AccountTile(
          icon: Icons.bug_report_outlined,
          title: 'Report a problem',
          subtitle: 'Sends your app version and phone model with it',
          onTap: () => showAppSheet<void>(context, title: 'Report a problem', child: const _ReportSheet()),
        ),
      ]),
    ]);
  }
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet();

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final version = ref.read(appVersionProvider).value ?? '';
      // Only what helps fix the problem: no account details beyond who sent it.
      final diagnostics = 'app $version · ${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
      await ref.read(accountActionsProvider.notifier).reportProblem(_text.text, diagnostics: diagnostics);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text("Thanks. We've got it and will reply by email.")));
    } on Failure catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.sm, AppSpace.xl, MediaQuery.viewInsetsOf(context).bottom + AppSpace.md),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _text,
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: 'What happened, and what were you doing?', errorText: _error),
        ),
        const SizedBox(height: AppSpace.md),
        AppButton(label: 'Send', expand: true, loading: _busy, onPressed: _busy ? null : _send),
      ]),
    );
  }
}
