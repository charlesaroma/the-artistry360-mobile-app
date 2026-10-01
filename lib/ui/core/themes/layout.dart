// ─── Layout ───────────────────────────────────────────────────────
// How screens adapt from phones to tablets: one breakpoint, a readable
// width for text, and poster sizes that grow on larger screens.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';

abstract final class AppLayout {
  /// A screen whose shorter side is at least this is a tablet.
  static const tablet = 600.0;

  /// Text lines longer than this are hard to read: reading screens, sheets
  /// and dialogs stay this wide and centred on tablets.
  static const readable = 680.0;

  /// The floating tab bar stays a comfortable width.
  static const tabBar = 520.0;
}

bool isTablet(BuildContext context) => MediaQuery.sizeOf(context).shortestSide >= AppLayout.tablet;

/// Side padding that keeps content [max] wide and centred, and never less
/// than the usual screen margin.
EdgeInsets readableInsets(BuildContext context, {double max = AppLayout.readable}) {
  final side = math.max(AppSpace.screen, (MediaQuery.sizeOf(context).width - max) / 2);
  return EdgeInsets.symmetric(horizontal: side);
}

/// A poster's width in rows: phone size, a little larger on tablets.
double posterWidth(BuildContext context) => switch (MediaQuery.sizeOf(context).width) {
      >= 1000 => 184,
      >= 700 => 164,
      _ => 132,
    };
