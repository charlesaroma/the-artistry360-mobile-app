// ─── App Chip ─────────────────────────────────────────────────────
// Small pills: category labels, filter choices, removable filter chips.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

/// A pill label. With [onTap] it's a choice (orange when [selected]); with
/// [onRemove] it shows a ✕ to clear it.
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, this.selected = false, this.onTap, this.onRemove});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.brand : AppColors.textSecondary;
    final chip = AnimatedContainer(
      duration: AppDurations.base,
      constraints: const BoxConstraints(minHeight: 36),
      padding: EdgeInsets.only(left: 14, right: onRemove != null ? 6 : 14),
      decoration: BoxDecoration(
        color: selected ? AppColors.brand.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.06),
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: selected ? AppColors.brand.withValues(alpha: 0.6) : AppColors.borderSubtle),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        // Shrinks with "…" rather than overflow, e.g. a long genre at large text sizes.
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption.copyWith(color: fg, fontSize: 13))),
        if (onRemove != null)
          IconButton(
            onPressed: onRemove,
            tooltip: 'Remove $label',
            visualDensity: VisualDensity.compact,
            iconSize: 16,
            color: fg,
            icon: const Icon(Icons.close_rounded),
          ),
      ]),
    );
    if (onTap == null) return chip;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(onTap: onTap, borderRadius: AppRadii.pillAll, child: chip),
    );
  }
}
