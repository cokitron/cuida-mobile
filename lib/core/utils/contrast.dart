import 'dart:math';

import 'package:flutter/material.dart';

/// WCAG 2.x relative-luminance contrast ratio between two colors.
/// Ratio >= 7:1 = Cuida+ text standard; >= 4.5:1 = WCAG 2.2 AA.
double contrastRatio(Color a, Color b) {
  double luminance(Color c) {
    // c.r/.g/.b are doubles in 0..1 (Flutter 3.27+).
    double channel(double s) {
      return s <= 0.03928
          ? s / 12.92
          : pow((s + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * channel(c.r) +
        0.7152 * channel(c.g) +
        0.0722 * channel(c.b);
  }

  final la = luminance(a);
  final lb = luminance(b);
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Whether [foreground] on [background] meets the given [minimum] ratio.
bool meetsContrast(Color foreground, Color background, {double minimum = 7.0}) {
  return contrastRatio(foreground, background) >= minimum;
}
