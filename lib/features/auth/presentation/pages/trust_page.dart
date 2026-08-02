import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// Phase 2, view 2 — trust screen (Figma `s00-2-welcome-trust`, node 43-49).
///
/// UX revision 2026-08-01: clean brand header only (no "Confianza" pill),
/// social-proof stats card, critical 911 disclosure, "Comenzar" CTA +
/// "Ya tengo cuenta" link.
class TrustPage extends StatelessWidget {
  const TrustPage({super.key});

  static const _brandStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.teal600,
  );
  static const _statStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 36,
    fontWeight: FontWeight.w800,
    color: AppColors.teal600,
  );
  static const _statLabelStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const _statBodyStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.57,
    color: AppColors.textSecondary,
  );
  static const _noticeTitleStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.critical,
  );
  static const _noticeBodyStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.38,
    color: AppColors.critical,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Clean header: brand only, hairline bottom border (design).
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.spaceXl,
                  AppSpacing.spaceSm,
                  AppSpacing.spaceXl,
                  AppSpacing.spaceMd,
                ),
                child: Text(l.appName, style: _brandStyle),
              ),
              const Divider(height: 1, thickness: 1, color: AppColors.warm200),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.spaceXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Social proof.
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.spaceXl),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWhite,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppRadius.twoXl),
                        ),
                        border: Border.all(color: AppColors.warm200),
                      ),
                      child: Column(
                        children: [
                          Text(l.trustStat, style: _statStyle),
                          const SizedBox(height: AppSpacing.spaceSm),
                          Text(
                            l.trustStatLabel,
                            textAlign: TextAlign.center,
                            style: _statLabelStyle,
                          ),
                          const SizedBox(height: AppSpacing.spaceSm),
                          Text(
                            l.trustStatBody,
                            textAlign: TextAlign.center,
                            style: _statBodyStyle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    // Critical disclosure: no automatic 911.
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.spaceMd),
                      decoration: BoxDecoration(
                        color: AppColors.criticalTint,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppRadius.lg),
                        ),
                        border: Border.all(color: AppColors.critical),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 20,
                            color: AppColors.critical,
                          ),
                          const SizedBox(width: AppSpacing.spaceSm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.trustNoticeTitle,
                                  style: _noticeTitleStyle,
                                ),
                                const SizedBox(height: AppSpacing.space2xs),
                                Text(
                                  l.trustNoticeBody,
                                  style: _noticeBodyStyle,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spaceXl),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(60),
                        elevation: 4,
                        shadowColor: const Color(0x151A2332),
                        textStyle: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textInverse,
                        ),
                      ),
                      onPressed: () => context.go('/role'),
                      child: Text(l.welcomeStartCta),
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(64, 48),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.spaceLg,
                        ),
                        textStyle: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.teal600,
                        ),
                      ),
                      onPressed: () => context.go('/sign-in'),
                      child: Text(l.welcomeHaveAccountCta),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
