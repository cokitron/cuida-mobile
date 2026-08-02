import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Circular white back button with a teal arrow (Figma 46-4 header pattern).
/// Label is read by screen readers; the circle itself is the visual.
class BackCircle extends StatelessWidget {
  const BackCircle({super.key, required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceWhite,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.warm200),
              ),
              child: const Icon(
                Icons.arrow_back,
                size: 20,
                color: AppColors.teal600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
