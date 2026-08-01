# 03 — Navigation (go_router)

**Version:** `go_router ^17.3`. Routing is declarative and centralized in
`lib/core/router/app_router.dart`, exposed as a Riverpod provider
(`appRouterProvider`) and passed to `MaterialApp.router` in `app.dart`.

## Rules

- **All routes declared in one config.** No ad-hoc `Navigator.push` that bypasses the
  router — it breaks deep links, guards, and back behavior.
- **Auth guard via `redirect`.** Unauthenticated users hitting a protected route are
  redirected to sign-in; authenticated users on the auth routes are sent home. Drive
  the guard off the auth/session provider so it reacts to sign-in/out.
- **Two shells, one router.** Coordinator and Senior modes are different navigation
  shells (bottom tabs + drawer vs. three large buttons — see `05-accessibility.md`).
  Select the shell from the per-circle senior flag (L12), not a separate app.
- **Type the params.** Prefer path params (`/circle/:id/meds`) with typed extraction;
  avoid passing whole objects through `extra` when an id + provider fetch is cleaner.
- **`context.mounted` after async** before `context.go(...)` (L8). For `Future.microtask`
  redirects: `if (context.mounted) context.go(...)`.

## Shape

```dart
final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authStateProvider);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: ref.watch(authListenableProvider),   // re-run redirect on auth change
    redirect: (context, state) {
      final signedIn = auth.valueOrNull?.isSignedIn ?? false;
      final onAuth = state.matchedLocation.startsWith('/auth');
      if (!signedIn && !onAuth) return '/auth/sign-in';
      if (signedIn && onAuth) return '/';
      return null;
    },
    routes: [ /* GoRoute(...) tree; ShellRoute per mode */ ],
    errorBuilder: (c, s) => const NotFoundScreen(),          // never a raw crash
  );
});
```

## Accessibility of navigation

- Focus order follows the route's visual reading order.
- Back and primary actions are reachable by screen reader and keyboard/switch.
- Route changes never happen on focus alone (WCAG 3.2.1) — only on explicit action.
- The help affordance sits in the same place on every screen (WCAG 3.2.6).

## Verification

```bash
flutter test     # widget tests pump a screen behind a MaterialApp.router with a test GoRouter
flutter analyze
```

Test guards by overriding the auth provider and asserting the redirected location.
