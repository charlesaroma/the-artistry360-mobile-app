// ─── Theme ────────────────────────────────────────────────────────
// Material's ThemeData dressed in the Artistry360 tokens, so stock widgets
// (fields, sheets, snackbars, switches) already look on-brand.
import 'package:flutter/material.dart';

import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.brand,
    onPrimary: Colors.black,
    secondary: AppColors.brand400,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.surfaceCard,
    outline: AppColors.border,
    error: AppColors.danger,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: AppColors.surface, fontFamily: 'Quicksand');

  OutlineInputBorder field(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: AppRadii.cardAll, borderSide: BorderSide(color: c, width: w));

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: AppText.display,
      headlineMedium: AppText.title,
      titleLarge: AppText.heading,
      titleMedium: AppText.subheading,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body.copyWith(fontSize: 15),
      bodySmall: AppText.small,
      labelLarge: AppText.bodyStrong,
      labelSmall: AppText.caption,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.subheading,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.lg),
      border: field(AppColors.border),
      enabledBorder: field(AppColors.border),
      focusedBorder: field(AppColors.brand, 1.5),
      errorBorder: field(AppColors.danger),
      focusedErrorBorder: field(AppColors.danger, 1.5),
      labelStyle: AppText.small,
      hintStyle: AppText.small.copyWith(color: AppColors.textMuted),
      errorStyle: AppText.caption.copyWith(color: AppColors.danger),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceElevated,
      contentTextStyle: AppText.small.copyWith(color: AppColors.textPrimary),
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.cardAll),
    ),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.transparent, surfaceTintColor: Colors.transparent),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.textMuted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.brand : AppColors.surfaceCard),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.brand),
    splashFactory: InkSparkle.splashFactory,
  );
}
