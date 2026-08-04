import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/session.dart';
import '../providers/auth_providers.dart';

/// Phase 2 — home shell stub that satisfies the SPEC contract: it confirms
/// who is signed in (name + role), never shows any secret, and offers
/// sign-out. Circles/meds content arrives in later phases.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final session = ref.watch(authControllerProvider).value;
    if (session == null) {
      // Router guard should have redirected; never render secrets.
      return const Scaffold(body: SizedBox.shrink());
    }
    final roleLabel = session.role == CareRole.senior
        ? l.homeRoleSenior
        : l.homeRoleCaretaker;
    return Scaffold(
      backgroundColor: AppColors.warm50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.spaceXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  _HomeBrandMark(),
                  SizedBox(width: AppSpacing.spaceSm),
                  Text('Cuida+', style: _brandStyle),
                ],
              ),
              const Spacer(),
              Text(
                '${l.homeGreeting} ${session.displayName}',
                textAlign: TextAlign.center,
                style: _greetingStyle,
              ),
              const SizedBox(height: AppSpacing.spaceSm),
              // Role chip — the SPEC's "by name and role".
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spaceMd,
                    vertical: AppSpacing.spaceXs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.teal100,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(
                    roleLabel,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.teal600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.spaceLg),
              Text(
                l.homeWelcome,
                textAlign: TextAlign.center,
                style: _welcomeStyle,
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () async {
                  await ref.read(authControllerProvider.notifier).signOut();
                  if (!context.mounted) return; // L8 guard
                  context.go('/welcome');
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(TouchTargets.senior),
                  side: const BorderSide(color: AppColors.teal600, width: 2),
                  foregroundColor: AppColors.teal600,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(l.homeSignOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBrandMark extends StatelessWidget {
  const _HomeBrandMark();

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

const _brandStyle = TextStyle(
  fontFamily: 'Outfit',
  fontSize: 20,
  fontWeight: FontWeight.w800,
  color: AppColors.textPrimary,
);
const _greetingStyle = TextStyle(
  fontFamily: 'Outfit',
  fontSize: 26,
  fontWeight: FontWeight.w800,
  height: 1.26,
  color: AppColors.textPrimary,
);
const _welcomeStyle = TextStyle(
  fontFamily: 'DMSans',
  fontSize: 16,
  fontWeight: FontWeight.w500,
  color: AppColors.textSecondary,
);
