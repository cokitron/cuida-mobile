import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/stub_page.dart';
import '../../features/auth/presentation/pages/home_page.dart';
import '../../features/auth/presentation/pages/plans_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/role_page.dart';
import '../../features/auth/presentation/pages/signin_page.dart';
import '../../features/auth/presentation/pages/trust_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../l10n/app_localizations.dart';

/// Cuida+ route table — every route lives here (standard 03: no ad-hoc
/// Navigator.push). Session-gated: `/home` redirects unauthenticated users
/// to sign-in; `/sign-in` sends signed-in users home.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: ref.watch(authListenableProvider),
    redirect: (context, state) {
      final session = ref.read(authControllerProvider).value;
      final signedIn = session != null;
      if (!signedIn && state.matchedLocation == '/home') return '/sign-in';
      if (signedIn && state.matchedLocation != '/home') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(path: '/trust', builder: (context, state) => const TrustPage()),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(path: '/plans', builder: (context, state) => const PlansPage()),
      GoRoute(path: '/role', builder: (context, state) => const RolePage()),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const RegisterPage(),
      ),
      // ponytail: help content is a later phase; stub until then.
      GoRoute(
        path: '/help',
        builder: (context, state) =>
            StubPage(title: AppLocalizations.of(context)!.helpTitle),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    ],
  );
});
