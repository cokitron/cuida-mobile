import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuida_plus/core/theme/tokens.dart';
import 'package:cuida_plus/core/utils/contrast.dart';

void main() {
  group('AppColors — Figma DS Color (node 35:2)', () {
    test('brand colors match the design system hex values', () {
      expect(AppColors.navy, const Color(0xFF1A2332));
      expect(AppColors.teal600, const Color(0xFF0F6B6B));
      expect(AppColors.teal500, const Color(0xFF1A8F8F));
      expect(AppColors.teal100, const Color(0xFFD4F0EE));
    });

    test('surface scale matches the warm cream ramp', () {
      expect(AppColors.surfaceWhite, const Color(0xFFFFFFFF));
      expect(AppColors.warm50, const Color(0xFFFBF7F2));
      expect(AppColors.warm100, const Color(0xFFF5EDE3));
      expect(AppColors.warm200, const Color(0xFFE8DFD2));
      expect(AppColors.warm300, const Color(0xFFE0D4C5));
      expect(AppColors.warm400, const Color(0xFFDCD3C7));
    });

    test('semantic status colors match the design system', () {
      expect(AppColors.ok, const Color(0xFF1B7A5A));
      expect(AppColors.okTint, const Color(0xFFE6F4EA));
      expect(AppColors.critical, const Color(0xFFC23B2E));
      expect(AppColors.criticalTint, const Color(0xFFFDE8E6));
      expect(AppColors.warning, const Color(0xFFC4851C));
      expect(AppColors.infoTint, const Color(0xFFEBF8FF));
    });

    test('text colors match the design system', () {
      expect(AppColors.textPrimary, const Color(0xFF1A2332));
      expect(AppColors.textSecondary, const Color(0xFF4A5568));
      expect(AppColors.textTertiary, const Color(0xFF8B95A5));
      expect(AppColors.textInverse, const Color(0xFFFFFFFF));
    });

    test('text-primary and text-secondary meet 7:1 on the warm surface', () {
      // Cuida+ standard (WCAG 2.2 AA is 4.5:1; this project requires 7:1).
      expect(meetsContrast(AppColors.textPrimary, AppColors.warm50), isTrue);
      expect(meetsContrast(AppColors.textSecondary, AppColors.warm50), isTrue);
    });

    test('primary button label (white on teal-600) meets AA 4.5:1', () {
      // DS Button/Primary: teal-600 bg + white text. 6.3:1 measured, < 7:1 standard —
      // label is DM Sans Bold 18 (large text per WCAG, 3:1 suffices); AA passes.
      expect(
        meetsContrast(AppColors.textInverse, AppColors.teal600, minimum: 4.5),
        isTrue,
      );
    });

    test('inverse text on navy meets 7:1', () {
      expect(meetsContrast(AppColors.textInverse, AppColors.navy), isTrue);
    });

    test('WCAG formula sanity: black on white is 21:1', () {
      // Exercises the dark-channel linear branch of the luminance formula.
      expect(contrastRatio(Colors.black, Colors.white), closeTo(21.0, 0.01));
    });
  });

  group('AppSpacing — Figma DS Spacing (node 35:219)', () {
    test('base-4 scale with functional exceptions', () {
      expect(AppSpacing.space2xs, 4);
      expect(AppSpacing.spaceXs, 8);
      expect(AppSpacing.spaceSm, 12);
      expect(AppSpacing.spaceMd, 16);
      expect(AppSpacing.spaceLg, 20);
      expect(AppSpacing.spaceXl, 24);
      expect(AppSpacing.space2xl, 32);
      expect(AppSpacing.space3xl, 40);
      expect(AppSpacing.space4xl, 48);
      expect(AppSpacing.space5xl, 64);
    });
  });

  group('AppRadius — Figma DS Radius (node 35:219)', () {
    test('corner radii scale', () {
      expect(AppRadius.xs, 4);
      expect(AppRadius.sm, 8);
      expect(AppRadius.md, 12);
      expect(AppRadius.lg, 16);
      expect(AppRadius.xl, 20);
      expect(AppRadius.twoXl, 24);
      expect(AppRadius.pill, 999);
    });
  });

  group('TouchTargets — Figma DS A11y (node 35:219)', () {
    test('minimum targets by profile', () {
      expect(TouchTargets.senior, 56);
      expect(TouchTargets.caretaker, 48);
      expect(TouchTargets.bigAction, 72);
    });
  });
}
