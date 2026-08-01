import 'package:flutter/material.dart';

/// Design tokens extracted from the Cuida+ Figma Design System docs
/// (file `mzSAeCCR6XutqzQbYNuXGw`, nodes 35:2 / 35:131 / 35:219).
///
/// Source of truth: the Figma DS documentation. Do not hand-tune values
/// here — update them from the design system and prove it in tests.
abstract final class AppColors {
  // Brand — DS "Core Brand"
  static const Color navy = Color(0xFF1A2332); // text-primary, dark surfaces
  static const Color teal600 = Color(0xFF0F6B6B); // primary action, headers
  static const Color teal500 = Color(0xFF1A8F8F); // hover / lighter teal
  static const Color teal100 = Color(0xFFD4F0EE); // status tint

  // Surfaces — DS "Surfaces"
  static const Color surfaceWhite = Color(0xFFFFFFFF); // cards, modals, inputs
  static const Color warm50 = Color(0xFFFBF7F2); // main screen background
  static const Color warm100 = Color(0xFFF5EDE3); // secondary areas
  static const Color warm200 = Color(0xFFE8DFD2); // borders, separators
  static const Color warm300 = Color(0xFFE0D4C5); // darker borders
  static const Color warm400 = Color(0xFFDCD3C7); // disabled states

  // Semantic status — DS "Semantic Status"
  static const Color ok = Color(0xFF1B7A5A); // success, "Estoy bien"
  static const Color okTint = Color(0xFFE6F4EA); // success background
  static const Color critical = Color(0xFFC23B2E); // error, "Me caí"
  static const Color criticalTint = Color(0xFFFDE8E6); // error background
  static const Color warning = Color(0xFFC4851C); // pending, warning
  static const Color infoTint = Color(0xFFEBF8FF); // info background

  // Text — DS "Text Colors"
  static const Color textPrimary = navy; // titles, headings
  static const Color textSecondary = Color(0xFF4A5568); // body, descriptions
  static const Color textTertiary = Color(0xFF8B95A5); // placeholders, disabled
  static const Color textInverse = Color(0xFFFFFFFF); // on teal / dark
}

/// Base-4 spacing scale with functional exceptions (DS "Spacing & Sizing").
abstract final class AppSpacing {
  static const double space2xs = 4; // micro: icon <-> text
  static const double spaceXs = 8; // compact: inline elements
  static const double spaceSm = 12; // BigAction stack gap
  static const double spaceMd = 16; // card padding, section gaps
  static const double spaceLg = 20; // horizontal screen padding
  static const double spaceXl = 24; // major section gaps
  static const double space2xl = 32; // large block separation
  static const double space3xl = 40; // header vertical padding
  static const double space4xl = 48; // main section margins
  static const double space5xl = 64; // max section separation
}

/// Corner radius scale (DS "Spacing & Sizing"). Pill = fully rounded.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16; // standard card radius
  static const double xl = 20;
  static const double twoXl = 24;
  static const double pill = 999;
}

/// Minimum touch target sizes by profile (DS "Targets mínimos (A11y)").
abstract final class TouchTargets {
  static const double senior = 56; // senior profile minimum
  static const double caretaker = 48; // caretaker profile minimum
  static const double bigAction = 72; // BigAction cards (home)
}
