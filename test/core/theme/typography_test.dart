import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/core/theme/tokens.dart';
import 'package:cuida_plus/core/theme/typography.dart';

void main() {
  group('AppTextStyles — Figma DS Typography (node 35:131)', () {
    test('display styles use Outfit, navy, bold weights', () {
      expect(AppTextStyles.displayXl.fontFamily, 'Outfit');
      expect(AppTextStyles.displayXl.fontSize, 26);
      expect(AppTextStyles.displayXl.fontWeight, FontWeight.w800);
      expect(AppTextStyles.displayXl.color, AppColors.textPrimary);

      expect(AppTextStyles.displayLg.fontWeight, FontWeight.w700);
      expect(AppTextStyles.displayMd.fontSize, 20);
      expect(AppTextStyles.displayMd.fontWeight, FontWeight.w700);
      expect(AppTextStyles.displaySm.fontSize, 14);
      expect(AppTextStyles.displaySm.fontWeight, FontWeight.w600);
    });

    test('UI styles use DM Sans, bold/medium only', () {
      const samples = [
        AppTextStyles.uiLgBold,
        AppTextStyles.uiLgMedium,
        AppTextStyles.uiMdBold,
        AppTextStyles.uiMdMedium,
        AppTextStyles.uiSmBold,
        AppTextStyles.uiXsBold,
      ];
      for (final s in samples) {
        expect(s.fontFamily, 'DMSans');
        expect(s.fontWeight, anyOf(FontWeight.w700, FontWeight.w500));
      }
      expect(AppTextStyles.uiLgBold.fontSize, 18);
      expect(AppTextStyles.uiMdBold.fontSize, 16);
      expect(AppTextStyles.uiSmBold.fontSize, 14);
      expect(AppTextStyles.uiXsBold.fontSize, 12);
    });

    test('body styles use Rethink Sans', () {
      const samples = [
        AppTextStyles.bodyXl,
        AppTextStyles.bodyLg,
        AppTextStyles.bodyMd,
        AppTextStyles.bodySmSemi,
        AppTextStyles.bodySm,
        AppTextStyles.bodyXsCaps,
      ];
      for (final s in samples) {
        expect(s.fontFamily, 'RethinkSans');
      }
      expect(AppTextStyles.bodyXl.fontSize, 22);
      expect(AppTextStyles.bodyXl.fontWeight, FontWeight.w600);
      expect(AppTextStyles.bodyMd.fontSize, 16);
      expect(AppTextStyles.bodyMd.fontWeight, FontWeight.w400);
      expect(AppTextStyles.bodyXsCaps.fontSize, 11);
      expect(AppTextStyles.bodyXsCaps.fontWeight, FontWeight.w700);
    });
  });
}
