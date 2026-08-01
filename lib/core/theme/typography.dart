import 'package:flutter/material.dart';

import 'tokens.dart';

/// Typographic roles from the Figma DS Typography doc (node 35:131).
/// Three families: Outfit (display), DMSans (UI/controls), RethinkSans (body).
/// Line heights are the DS values normalized (e.g. 32.76 / 26 = 1.26).
abstract final class AppTextStyles {
  // Display — Outfit (Bold / ExtraBold only, navy)
  static const TextStyle displayXl = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.26,
    color: AppColors.textPrimary,
  );
  static const TextStyle displayLg = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.26,
    color: AppColors.textPrimary,
  );
  static const TextStyle displayMd = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.26,
    color: AppColors.textPrimary,
  );
  static const TextStyle displaySm = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.26,
    color: AppColors.textPrimary,
  );

  // UI — DM Sans (buttons, labels, badges, nav)
  static const TextStyle uiLgBold = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle uiLgMedium = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle uiMdBold = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle uiMdMedium = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle uiSmBold = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle uiXsBold = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  // Body — Rethink Sans (reading text)
  static const TextStyle bodyXl = TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodyLg = TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodySmSemi = TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodySm = TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.3,
    color: AppColors.textPrimary,
  );
  static const TextStyle bodyXsCaps = TextStyle(
    fontFamily: 'RethinkSans',
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
  );
}
