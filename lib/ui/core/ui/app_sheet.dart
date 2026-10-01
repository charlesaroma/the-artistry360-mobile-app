// ─── App Sheet ────────────────────────────────────────────────────
// The one bottom sheet: glass, a grab handle, a title, at most 85% tall.
// Used for filters, the season picker and player settings.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/layout.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/glass_panel.dart';

/// Opens [child] in a glass sheet titled [title]; resolves with what it pops.
Future<T?> showAppSheet<T>(BuildContext context, {required String title, required Widget child}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    // On tablets the sheet stays a readable width, centred.
    constraints: const BoxConstraints(maxWidth: AppLayout.readable),
    builder: (context) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.sm),
        child: GlassPanel(
          radius: AppRadii.stage,
          rim: false,
          // A Material surface, so the sheet's rows (lists, checkboxes) show their ripple.
          child: Material(
            color: AppColors.surfaceElevated.withValues(alpha: 0.75),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: AppSpace.sm),
              Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.borderHover, borderRadius: AppRadii.pillAll)),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.lg, AppSpace.xl, AppSpace.sm),
                child: Align(alignment: Alignment.centerLeft, child: Semantics(header: true, child: Text(title, style: AppText.subheading))),
              ),
              Flexible(child: child),
              SizedBox(height: MediaQuery.paddingOf(context).bottom + AppSpace.sm),
            ]),
          ),
        ),
      ),
    ),
  );
}
