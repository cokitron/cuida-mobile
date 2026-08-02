import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// Phase 2, view 1 — warm branded entry (Figma `welcome-hero`, node 43-6).
///
/// Layout per the design: hero image, brand + tagline, three value cards,
/// one primary CTA ("Comenzar mi plan") and one link ("Ya tengo cuenta").
/// Registration is a later phase — the primary CTA routes to a stub.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  // Screen-specific type sizes from Figma 43-6 (not global roles).
  static const _brandStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.26,
    color: AppColors.teal600,
  );
  static const _taglineStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColors.textPrimary,
  );
  static const _cardTitleStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.26,
    color: AppColors.textPrimary,
  );
  static const _cardBodyStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.43,
    color: AppColors.textSecondary,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.spaceXl,
            AppSpacing.spaceSm,
            AppSpacing.spaceXl,
            AppSpacing.spaceMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero image — alt text for screen readers (perceivable 1.1.1).
              Semantics(
                image: true,
                label: l.welcomeHeroImage,
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadius.twoXl),
                  ),
                  child: Image.asset(
                    'assets/images/hero-welcome.png',
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.spaceMd),
              Text(l.appName, style: _brandStyle),
              const SizedBox(height: AppSpacing.space2xs),
              Text(l.welcomeTagline, style: _taglineStyle),
              const SizedBox(height: AppSpacing.spaceXl),
              _BenefitCard(
                icon: Icons.calendar_month_outlined,
                title: l.benefit1Title,
                body: l.benefit1Body,
              ),
              const SizedBox(height: AppSpacing.spaceSm),
              _BenefitCard(
                icon: Icons.wifi,
                title: l.benefit2Title,
                body: l.benefit2Body,
              ),
              const SizedBox(height: AppSpacing.spaceSm),
              _BenefitCard(
                icon: Icons.favorite_outline,
                title: l.benefit3Title,
                body: l.benefit3Body,
              ),
              const SizedBox(height: AppSpacing.spaceMd),
              FilledButton(
                style: FilledButton.styleFrom(
                  // Design: 60dp pill with a soft teal shadow.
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
                onPressed: () => context.go('/trust'),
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
      ),
    );
  }
}

/// Value-prop card from Figma 43-6: teal-100 icon disc + title + body on
/// a white card with a warm border. Read as one unit by screen readers.
class _BenefitCard extends StatelessWidget {
  const _BenefitCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.lg)),
          border: Border.all(color: AppColors.warm200),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.teal100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: AppColors.teal600),
            ),
            const SizedBox(width: AppSpacing.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: WelcomePage._cardTitleStyle),
                  const SizedBox(height: AppSpacing.space2xs),
                  Text(body, style: WelcomePage._cardBodyStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
