// ─── Legal Screen ─────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/legal_doc.dart';
import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/states.dart';
import 'package:artistry360_stream/ui/legal/view_models/legal_viewmodel.dart';

/// A legal page drawn in the app, from the same text as the website: the
/// summary first, then each section (paragraphs, lists and tables).
class LegalScreen extends ConsumerWidget {
  const LegalScreen({super.key, required this.slug});
  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = ref.watch(legalDocProvider(slug));
    return Scaffold(
      appBar: AppBar(title: Text(doc.value?.title ?? '')),
      body: doc.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(legalDocProvider(slug))),
        data: (d) => ListView(
          padding: readableInsets(context).copyWith(top: AppSpace.sm, bottom: MediaQuery.paddingOf(context).bottom + AppSpace.xl),
          children: [
            Text('Last updated ${d.updated}', style: AppText.caption),
            if (d.summary.isNotEmpty) ...[const SizedBox(height: AppSpace.lg), _Summary(d.summary)],
            for (final s in d.sections) ...[
              const SizedBox(height: AppSpace.xxl),
              Semantics(header: true, child: Text(s.title, style: AppText.subheading)),
              const SizedBox(height: AppSpace.sm),
              for (final b in s.blocks) Padding(padding: const EdgeInsets.only(bottom: AppSpace.md), child: _Block(b)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.points);
  final List<String> points;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpace.lg),
        decoration: BoxDecoration(color: AppColors.brand.withValues(alpha: 0.08), borderRadius: AppRadii.cardAll, border: Border.all(color: AppColors.brand.withValues(alpha: 0.3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('IN SHORT', style: AppText.eyebrow),
          const SizedBox(height: AppSpace.sm),
          for (final p in points) _Bullet(p),
        ]),
      );
}

class _Block extends StatelessWidget {
  const _Block(this.block);
  final LegalBlock block;

  @override
  Widget build(BuildContext context) => switch (block) {
        LegalParagraph(:final text) => Text(text, style: AppText.body.copyWith(color: AppColors.textSecondary, fontSize: 15)),
        LegalList(:final items) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final i in items) _Bullet(i)]),
        LegalTable(:final head, :final rows) => _Table(head: head, rows: rows),
      };
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.sm),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(padding: EdgeInsets.only(top: 9, right: AppSpace.md), child: CircleAvatar(radius: 2.5, backgroundColor: AppColors.brand)),
          Expanded(child: Text(text, style: AppText.body.copyWith(color: AppColors.textSecondary, fontSize: 15))),
        ]),
      );
}

/// Tables read as stacked cards on a phone: each row's first cell as a
/// heading, the rest beneath it.
class _Table extends StatelessWidget {
  const _Table({required this.head, required this.rows});
  final List<String> head;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final r in rows)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: AppSpace.sm),
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(AppRadii.tile)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(r.first, style: AppText.bodyStrong.copyWith(fontSize: 14)),
              for (var i = 1; i < r.length; i++) ...[
                const SizedBox(height: 4),
                if (i < head.length) Text(head[i].toUpperCase(), style: AppText.caption.copyWith(letterSpacing: 1.2)),
                Text(r[i], style: AppText.small),
              ],
            ]),
          ),
      ]);
}
