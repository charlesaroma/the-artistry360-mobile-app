// ─── Rate Buttons ─────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:artistry360_stream/domain/models/failure.dart';
import 'package:artistry360_stream/domain/models/library.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/view_models/library_viewmodel.dart';

/// I like this, Love this!, Not for me: thumbs up first, as on the web.
/// Tapping the chosen one again clears it.
class RateButtons extends ConsumerWidget {
  const RateButtons({super.key, required this.titleId});
  final String titleId;

  static const _options = [
    (Rating.like, Icons.thumb_up_alt_outlined, Icons.thumb_up_alt_rounded, 'I like this'),
    (Rating.love, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Love this!'),
    (Rating.meh, Icons.thumb_down_alt_outlined, Icons.thumb_down_alt_rounded, 'Not for me'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(myLibraryProvider.select((l) => l.value?.ratings[titleId]));
    return Semantics(
      container: true,
      label: 'Rate this title',
      child: Row(children: [
        for (final (rating, icon, on, label) in _options) ...[
          AppIconButton(
            icon: current == rating ? on : icon,
            tooltip: label,
            selected: current == rating,
            onPressed: () async {
              try {
                await ref.read(myLibraryProvider.notifier).rate(titleId, rating);
              } on Failure catch (e) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
              }
            },
          ),
          const SizedBox(width: AppSpace.sm),
        ],
      ]),
    );
  }
}
