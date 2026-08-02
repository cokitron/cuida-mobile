import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/stub_page.dart';
import '../../features/auth/presentation/pages/plans_page.dart';
import '../../features/auth/presentation/pages/role_page.dart';
import '../../features/auth/presentation/pages/trust_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../l10n/app_localizations.dart';

/// Cuida+ route table — every route lives here (standard 03: no ad-hoc
/// Navigator.push).
///
/// Auth redirect guard arrives with view 3 (sign-in flow); until then the
/// routes are ungated so each view can be QA'd on its own.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/welcome',
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) =>
            StubPage(title: AppLocalizations.of(context)!.signInTitle),
      ),
      // ponytail: registration is a later phase; stub until then.
      GoRoute(path: '/trust', builder: (context, state) => const TrustPage()),
      GoRoute(path: '/plans', builder: (context, state) => const PlansPage()),
      GoRoute(path: '/role', builder: (context, state) => const RolePage()),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) =>
            StubPage(title: AppLocalizations.of(context)!.signUpTitle),
      ),
      // ponytail: help content is a later phase; stub until then.
      GoRoute(
        path: '/help',
        builder: (context, state) =>
            StubPage(title: AppLocalizations.of(context)!.helpTitle),
      ),
      // ponytail: home content is a later phase; stub until then.
      GoRoute(
        path: '/home',
        builder: (context, state) => const StubPage(title: 'Cuida+'),
      ),
    ],
  );
});
