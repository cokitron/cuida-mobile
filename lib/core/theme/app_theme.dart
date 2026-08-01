import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

/// Cuida+ light theme built from the Figma design tokens.
///
/// Warm cream surfaces, teal primary actions, navy text, three font
/// families (Outfit / DMSans / RethinkSans).
ThemeData buildCuidaTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.teal600,
    onPrimary: AppColors.textInverse,
    primaryContainer: AppColors.teal100,
    onPrimaryContainer: AppColors.navy,
    secondary: AppColors.navy,
    onSecondary: AppColors.textInverse,
    surface: AppColors.warm50,
    onSurface: AppColors.textPrimary,
    surfaceContainerHighest: AppColors.warm100,
    outline: AppColors.warm300,
    outlineVariant: AppColors.warm200,
    error: AppColors.critical,
    onError: AppColors.textInverse,
  );

  const body = TextStyle(
    fontFamily: 'RethinkSans',
    color: AppColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.warm50,
    textTheme: TextTheme(
      // Display — Outfit
      displayLarge: AppTextStyles.displayXl,
      displayMedium: AppTextStyles.displayLg,
      displaySmall: AppTextStyles.displayMd,
      headlineSmall: AppTextStyles.displaySm,
      // UI — DM Sans
      titleLarge: AppTextStyles.uiLgBold,
      titleMedium: AppTextStyles.uiLgMedium,
      titleSmall: AppTextStyles.uiSmBold,
      labelLarge: AppTextStyles.uiMdBold,
      labelMedium: AppTextStyles.uiSmBold,
      labelSmall: AppTextStyles.uiXsBold,
      // Body — Rethink Sans
      bodyLarge: AppTextStyles.bodyLg,
      bodyMedium: AppTextStyles.bodyMd,
      bodySmall: AppTextStyles.bodySm,
      headlineMedium: body.copyWith(fontSize: 22, fontWeight: FontWeight.w600),
    ),
    // DS Button/Primary: teal-600 pill, white DM Sans Bold 18, >= 56dp tall.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal600,
        foregroundColor: AppColors.textInverse,
        minimumSize: const Size(64, TouchTargets.caretaker),
        shape: const StadiumBorder(),
        textStyle: AppTextStyles.uiLgBold.copyWith(
          color: AppColors.textInverse,
        ),
      ),
    ),
    // DS Button/Secondary: teal outline, transparent fill, pill.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.teal600,
        minimumSize: const Size(64, TouchTargets.caretaker),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.teal600, width: 1.5),
        textStyle: AppTextStyles.uiLgBold.copyWith(color: AppColors.teal600),
      ),
    ),
    // DS Button/Ghost: no border, no fill.
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.teal600,
        minimumSize: const Size(64, TouchTargets.caretaker),
        textStyle: AppTextStyles.uiLgBold.copyWith(color: AppColors.teal600),
      ),
    ),
    // DS cards: white fill, warm border, 16px radius.
    cardTheme: const CardThemeData(
      color: AppColors.surfaceWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
        side: BorderSide(color: AppColors.warm200),
      ),
    ),
  );
}
