import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/back_circle.dart';
import '../../../../l10n/app_localizations.dart';

/// Phase 2, view 4 — plan selection (Figma `welcome-plans`, node 43-83).
///
/// Two plans: Básico (white card, outlined CTA) and Familia (featured teal
/// card, filled CTA). UX revision 2026-08-01: arrow-only back + centered
/// brand header; every selection path routes to the sign-in stub.
class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  // Screen-specific type roles from Figma 43-83 (not global roles).
  static const _brandStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.teal600,
  );
  static const _planNameStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );
  static const _planDescStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
  static const _featureStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  static const _featureMutedStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  static const _priceAloneStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.teal600,
  );
  static const _priceAmountStyle = TextStyle(
    fontFamily: 'Outfit',
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.teal600,
  );
  static const _priceUnitStyle = TextStyle(
    fontFamily: 'DMSans',
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.teal600,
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
              // Header: arrow-only back circle, centered brand (matches
              // role selection; UX revision 2026-08-01).
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BackCircle(
                    onTap: () => context.go('/role'),
                    label: l.plansBack,
                  ),
                  Text(l.appName, style: _brandStyle),
                  const SizedBox(width: 44), // keeps the brand centered
                ],
              ),
              const SizedBox(height: AppSpacing.spaceSm),
              Text(l.plansTitle, style: AppTextStyles.displayLg),
              const SizedBox(height: AppSpacing.spaceMd),
              _PlanCard.basic(l),
              const SizedBox(height: AppSpacing.spaceMd),
              _PlanCard.family(l),
              const SizedBox(height: AppSpacing.spaceSm),
              // Ghost link: skip planning entirely (registration later).
              TextButton(
                onPressed: () => context.go('/sign-in'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(64, 48),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.spaceLg,
                  ),
                  foregroundColor: AppColors.textSecondary,
                  textStyle: const TextStyle(
                    fontFamily: 'DMSans',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(l.planSkipCta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A plan card from Figma 43-83. `basic` is a white card with an outlined
/// CTA; `family` is the featured card (teal fill, teal border, shadow) with
/// a filled CTA and a "Recomendado" tag.
class _PlanCard extends StatelessWidget {
  const _PlanCard.basic(AppLocalizations l) : _l = l, featured = false;

  const _PlanCard.family(AppLocalizations l) : _l = l, featured = true;

  final AppLocalizations _l;
  final bool featured;

  static const _cardPadding = AppSpacing.spaceXl; // design 20 ≈ xl
  static const _cardGap = AppSpacing.spaceMd; // 16
  static const _featureGap = AppSpacing.spaceXs; // 10 ≈ xs

  @override
  Widget build(BuildContext context) {
    final name = featured ? _l.planFamilyName : _l.planBasicName;
    final desc = featured ? _l.planFamilyDesc : _l.planBasicDesc;
    final price = featured ? _l.planFamilyPrice : _l.planBasicPrice;
    final priceUnit = featured ? _l.planFamilyPriceUnit : null;
    final features = featured
        ? [_l.planFamilyFeat1, _l.planFamilyFeat2, _l.planFamilyFeat3]
        : [_l.planBasicFeat1, _l.planBasicFeat2, _l.planBasicFeat3];

    return Container(
      padding: const EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: featured ? AppColors.teal100 : AppColors.surfaceWhite,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadius.xl)),
        border: Border.all(
          color: featured ? AppColors.teal600 : AppColors.warm200,
          width: featured ? 2 : 1,
        ),
        boxShadow: featured
            ? const [
                BoxShadow(
                  color: Color(0x150F6B6B),
                  blurRadius: 16,
                  offset: Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (featured) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.spaceXs,
                          vertical: AppSpacing.space2xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.teal600,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(AppRadius.xs),
                          ),
                        ),
                        child: Text(
                          _l.planFamilyTag.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'DMSans',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textInverse,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spaceSm),
                    ],
                    Text(name, style: PlansPage._planNameStyle),
                    const SizedBox(height: AppSpacing.space2xs),
                    Text(desc, style: PlansPage._planDescStyle),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spaceMd),
              if (priceUnit == null)
                Text(price, style: PlansPage._priceAloneStyle)
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(price, style: PlansPage._priceAmountStyle),
                    Text(priceUnit, style: PlansPage._priceUnitStyle),
                  ],
                ),
            ],
          ),
          const SizedBox(height: _cardGap),
          Divider(
            height: 1,
            thickness: 1,
            color: featured
                ? AppColors.teal600.withValues(alpha: 0.2)
                : AppColors.warm200,
          ),
          const SizedBox(height: _cardGap),
          for (var i = 0; i < features.length; i++) ...[
            Row(
              children: [
                Icon(
                  Icons.check,
                  size: 16,
                  color: featured || i < 2
                      ? AppColors.teal600
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.spaceXs),
                Expanded(
                  child: Text(
                    features[i],
                    style: featured
                        ? PlansPage._featureStyle
                        : (i < 2
                              ? PlansPage._featureStyle
                              : PlansPage._featureMutedStyle),
                  ),
                ),
              ],
            ),
            if (i < features.length - 1) const SizedBox(height: _featureGap),
          ],
          const SizedBox(height: _cardGap),
          if (featured)
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => context.go('/sign-in'),
              child: Text(_l.planSelectCta),
            )
          else
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => context.go('/sign-in'),
              child: Text(_l.planSelectCta),
            ),
        ],
      ),
    );
  }
}
