# Cuida+ — Senior Care Flutter App

## Identity

Flutter mobile client for the Cuida senior-care platform (Mexico, `es-MX` primary,
`en-US` secondary). Users: caretakers and seniors (65+) with disabilities.
**Accessibility (WCAG 2.2 AA+) is core UX and a gate on every change.**

API is a separate repo (`cuida-`). This repo = Flutter app only.

## Stack

Flutter 3.44+ / Dart 3.12+ · Riverpod `^3.3` · go_router `^17.3` ·
`supabase_flutter ^2.15` · `flutter_secure_storage ^10.3` · `local_auth ^3` ·
`firebase_core` + `firebase_messaging` · `equatable ^2` · `table_calendar` ·
Testing: `flutter_test`, `mocktail`, `integration_test`, `widgetbook`

## Architecture (Clean Architecture)

```
lib/
  main.dart · app.dart
  core/{theme,router,network,error,di,accessibility,widgets,utils,notifications}
  features/<feature>/{data/{datasources,models,repositories},domain/{entities,repositories,usecases},presentation/{pages,providers,widgets}}
```

Dependency rule: `presentation → domain ← data`. `Result<T>` at boundaries.

## Hard Overrides (non-negotiable on every change)

1. `Semantics` on every interactive widget (WCAG 2.2 AA)
2. RLS on every new Supabase table via `get_user_circles()`
3. `Result<T>` error handling — no raw try/catch in domain/data
4. Realtime subscription in `build()` via `ref.watch`, auto-disposed on unmount
5. `ref.invalidate()` after every mutation (never `ref.refresh()`)
6. `.map((e) => ...)` not `.cast<T>()` on Supabase lists
7. `SECURITY DEFINER` on cross-RLS SQL functions
8. `context.mounted` guard after every `await`
9. Spanish-first UI; every string localized (es-MX + en-US)
10. No PHI in logs / notification previews

## Commands

```bash
flutter analyze                       # 0 issues — primary gate
dart format --set-exit-if-changed .
flutter test --coverage
flutter run -d chrome                 # quick smoke
flutter build apk --debug             # Android build smoke
```

## Git

Conventional Commits, atomic ≤ ~300 lines, feature branches only, never commit to
`main`, never commit secrets/Firebase config. `Co-Authored-By: kiro` trailer.

## Stop — ask the human

Pricing, 911/SOS policy, compliance scope, escalation timing, dosage rules, paid
cloud / production deploy, or any change with legal/privacy weight.
