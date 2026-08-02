import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/back_circle.dart';
import '../../../../l10n/app_localizations.dart';

/// Phase 2, view 3 — role selection (Figma `role-selection`, node 46-4).
///
/// UX revision 2026-08-01: caregivers choose a plan next; seniors skip plans
/// and go straight to sign-in (invitation-code flow, later phase).
class RolePage extends StatelessWidget {
  const RolePage({super.key});

  // Screen-specific type roles from Figma 46-4 (not global roles).
  static const _brandStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.teal600,
  );
  static const _titleStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.19,
    color: AppColors.textPrimary,
  );
  static const _subtitleStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.37,
    color: AppColors.textSecondary,
  );
  static const _cardTitleStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const _cardBodyStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.38,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: SafeArea(
        child: Column(
          children: [
            // Header: back circle, centered brand, symmetric spacer.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spaceXs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackCircle(
                    onTap: () => context.go('/trust'),
                    label: l.roleBack,
                  ),
                  Text(l.appName, style: _brandStyle),
                  const SizedBox(width: 44), // keeps the brand centered
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.spaceXl,
                  AppSpacing.spaceLg,
                  AppSpacing.spaceXl,
                  AppSpacing.spaceXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.roleTitle, style: _titleStyle),
                    const SizedBox(height: AppSpacing.spaceXs),
                    Text(l.roleSubtitle, style: _subtitleStyle),
                    const SizedBox(height: AppSpacing.spaceXl),
                    _RoleCard(
                      imageAsset: 'assets/images/role-caretaker.png',
                      title: l.roleCaretaker,
                      body: l.roleCaretakerDesc,
                      onTap: () => context.go('/plans'),
                    ),
                    const SizedBox(height: AppSpacing.spaceLg),
                    _RoleCard(
                      imageAsset: 'assets/images/role-senior.png',
                      title: l.roleSenior,
                      body: l.roleSeniorDesc,
                      onTap: () => context.go('/sign-in'),
                    ),
                    const SizedBox(height: AppSpacing.spaceMd),
                    // Help affordance — consistent place (WCAG 3.2.6).
                    TextButton.icon(
                      onPressed: () => context.go('/help'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.teal600,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spaceMd,
                          vertical: AppSpacing.spaceXs,
                        ),
                        textStyle: const TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.teal600,
                      ),
                      label: Text(l.roleHelp),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tappable role card from Figma 46-4: 80px illustration, title, profile
/// explanation, chevron. Read by a screen reader as one unit.
class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.imageAsset,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final String imageAsset;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      // One announced unit: "Soy cuidador, <explanation>".
      label: '$title, $body',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.spaceMd),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
            border: Border.all(color: AppColors.warm200),
            boxShadow: const [
              BoxShadow(
                color: Color(0x061A2332),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Decorative illustration — card label carries the meaning.
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppRadius.sm),
                ),
                child: ExcludeSemantics(
                  child: Image.asset(
                    imageAsset,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: RolePage._cardTitleStyle),
                    const SizedBox(height: AppSpacing.space2xs),
                    Text(body, style: RolePage._cardBodyStyle),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spaceXs),
              const Icon(
                Icons.chevron_right,
                size: 24,
                color: AppColors.teal600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
