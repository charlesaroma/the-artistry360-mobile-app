// ─── Design Tokens ────────────────────────────────────────────────
// One-for-one with the websites' `src/index.css` (docs/05-design-system.md).
// Features use these names; they never type a raw hex value, size or duration.
import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// The Artistry360 palette: Artistry orange on warm black.
abstract final class AppColors {
  // ── Brand: Artistry orange ──
  static const brand50 = Color(0xFFFFF6EC);
  static const brand100 = Color(0xFFFFE9D1);
  static const brand200 = Color(0xFFFFCF9F);
  static const brand300 = Color(0xFFFFB266);
  static const brand400 = Color(0xFFFF9E44);
  static const brand = Color(0xFFF67D12); // 500
  static const brand600 = Color(0xFFD96A0A);
  static const brand700 = Color(0xFFB3540B);
  static const brand800 = Color(0xFF8F4310);
  static const brand900 = Color(0xFF743811);
  static const brand950 = Color(0xFF3F1A04);

  // ── Surfaces: warm black, layered ──
  static const surface = Color(0xFF000000);
  static const surfaceSecondary = Color(0xFF0B0A09);
  static const surfaceElevated = Color(0xFF131110);
  static const surfaceCard = Color(0xFF1C1A17);

  // ── Text ──
  static const textPrimary = Color(0xFFFAF7F2);
  static const textSecondary = Color(0xFFB8B0A6);
  static const textMuted = Color(0xFF8A8279);
  static const textDisabled = Color(0xFF4A443E);

  // ── Borders ──
  static const border = Color(0xFF2A2622);
  static const borderSubtle = Color(0xFF34302B);
  static const borderHover = Color(0xFF6B635A);

  // ── Semantic ──
  static const success = Color(0xFF22C55E);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFEAB308);
  static const info = Color(0xFF3B82F6);
  static const gold = Color(0xFFF5B83D);
  static const whatsapp = Color(0xFF25D366);

  /// Age-rating colours, as on the web (`utils/ageRatings.js`).
  static const ratings = {'G': success, 'PG': info, '13+': gold, '16+': brand, '18+': danger};
}

/// Spacing on a 4-point grid.
abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 32;
  static const double huge = 48;

  /// Side padding of every screen.
  static const double screen = 20;
}

abstract final class AppRadii {
  static const double tile = 12;
  static const double card = 16;
  static const double stage = 24;
  static const double pill = 999;

  static const cardAll = BorderRadius.all(Radius.circular(card));
  static const stageAll = BorderRadius.all(Radius.circular(stage));
  static const pillAll = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);
  static const cinematic = Duration(milliseconds: 700);
  static const hero = Duration(milliseconds: 1400);
}

abstract final class AppCurves {
  /// Page moves and big transitions (the web's `ease-cinema`).
  static const cinema = Cubic(0.7, 0, 0.2, 1);

  /// Entrances (the web's `ease-out-soft`).
  static const outSoft = Cubic(0.22, 1, 0.36, 1);
}
