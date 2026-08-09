import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// Shared chrome for the auth screens (sign-in c01-2, register c01-3):
/// brand mark, live-region banners, the warm input decoration and the
/// screen-specific type roles. Extracted from the sign-in view so the
/// registration form renders identically.

/// 32px teal rounded square with the "+" (Figma c01-2 brand mark).
class AuthBrandMark extends StatelessWidget {
  const AuthBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context)!.appName,
      image: true,
      child: ExcludeSemantics(
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.teal600,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.sm)),
          ),
          child: const Text(
            '+',
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textInverse,
            ),
          ),
        ),
      ),
    );
  }
}

/// Live-region failure banner (WCAG 4.1.3) — uniform message per SPEC.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.criticalTint,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(color: AppColors.critical),
        ),
        child: Row(
          children: [
            // Decorative warning badge — the message text carries meaning, so
            // the "!" must never leak into screen-reader speech (WCAG 4.1.3).
            ExcludeSemantics(
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.critical,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '!',
                  style: TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textInverse,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.spaceSm),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                  color: AppColors.critical,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Offline banner with a retry action — fields stay filled (SPEC scenario).
class AuthOfflineBanner extends StatelessWidget {
  const AuthOfflineBanner({
    super.key,
    required this.title,
    required this.body,
    required this.retryLabel,
    required this.onRetry,
  });

  final String title;
  final String body;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.warm200.withValues(alpha: 0.4),
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(color: AppColors.warm200),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off,
              size: 24,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    body,
                    style: const TextStyle(
                      fontFamily: 'DMSans',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.spaceXs),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.teal600,
                minimumSize: const Size(48, 48),
              ),
              child: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Warm input decoration shared by both auth forms (Figma c01-2/c01-3).
InputDecoration authInputDecoration({
  required String label,
  required String hint,
  bool error = false,
  Widget? suffix,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColors.surfaceWhite,
    border: OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      borderSide: BorderSide(
        color: error ? AppColors.critical : AppColors.warm200,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      borderSide: BorderSide(
        color: error ? AppColors.critical : AppColors.warm200,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(AppRadius.md)),
      borderSide: const BorderSide(color: AppColors.teal600, width: 2),
    ),
    labelStyle: const TextStyle(
      fontFamily: 'DMSans',
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    hintStyle: const TextStyle(
      fontFamily: 'DMSans',
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
    ),
  );
}

// Screen-specific type roles from Figma c01-2/c01-3 (not global roles).
const authBrandStyle = TextStyle(
  fontFamily: 'Outfit',
  fontSize: 20,
  fontWeight: FontWeight.w800,
  color: AppColors.textPrimary,
);
const authTitleStyle = TextStyle(
  fontFamily: 'Outfit',
  fontSize: 26,
  fontWeight: FontWeight.w800,
  height: 1.26,
  color: AppColors.textPrimary,
);
const authSubtitleStyle = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 16,
  fontWeight: FontWeight.w500,
  height: 1.37,
  color: AppColors.textSecondary,
);
