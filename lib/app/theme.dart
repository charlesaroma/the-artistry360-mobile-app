import 'package:flutter/material.dart';

/// Brand tokens, one-for-one with the websites' `src/index.css`
/// (Artistry orange on warm black; docs/brand in the website repo).
class Brand {
  const Brand._();

  static const orange = Color(0xFFF67D12);
  static const orangeLight = Color(0xFFFF9E44);
  static const orangeDark = Color(0xFFD96A0A);

  static const surface = Color(0xFF000000);
  static const surfaceSecondary = Color(0xFF0B0A09);
  static const surfaceElevated = Color(0xFF131110);
  static const surfaceCard = Color(0xFF1C1A17);

  static const textPrimary = Color(0xFFFAF7F2);
  static const textSecondary = Color(0xFFB8B0A6);
  static const textMuted = Color(0xFF8A8279);

  static const border = Color(0xFF2A2622);
  static const borderSubtle = Color(0xFF34302B);

  static const success = Color(0xFF22C55E);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFEAB308);
  static const info = Color(0xFF3B82F6);
  static const gold = Color(0xFFF5B83D);

  /// Age-rating colours, as on the web (`utils/ageRatings.js`).
  static const ratingColors = {'G': success, 'PG': info, '13+': gold, '16+': orange, '18+': danger};
}

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: Brand.orange,
    onPrimary: Colors.black,
    secondary: Brand.orangeLight,
    surface: Brand.surface,
    onSurface: Brand.textPrimary,
    surfaceContainerHighest: Brand.surfaceCard,
    outline: Brand.border,
    error: Brand.danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: Brand.surface);
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: Brand.textPrimary, displayColor: Brand.textPrimary),
    appBarTheme: const AppBarTheme(backgroundColor: Brand.surface, foregroundColor: Brand.textPrimary, elevation: 0, centerTitle: false),
    cardTheme: CardThemeData(color: Brand.surfaceCard, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    // Buttons at least 48 dp tall: the web's 44 px touch-target rule, at Material's size.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Brand.orange,
        foregroundColor: Colors.black,
        minimumSize: const Size(64, 48),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Brand.textPrimary,
        minimumSize: const Size(64, 48),
        side: const BorderSide(color: Brand.borderSubtle),
        shape: const StadiumBorder(),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Brand.surfaceCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Brand.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Brand.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Brand.orange, width: 1.5)),
      labelStyle: const TextStyle(color: Brand.textSecondary),
    ),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: Brand.surfaceSecondary, indicatorColor: Color(0x33F67D12)),
  );
}
