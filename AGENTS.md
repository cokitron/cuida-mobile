# Cuida+ — Senior Care Mobile App — opencode SO

## Project

**Cuida+** is the mobile client of the Cuida senior-care platform (Mexico/`es-MX`
primary, `en-US` secondary). Flutter app for **caretakers and seniors** to coordinate
care — medications, schedules, status/SOS, and circle membership. The API layer is a
**separate repo** (`cuida-`); this repo is the **Flutter mobile app only**. Reference
implementation: the `carecircle` Flutter app.

Primary users are seniors (65+) and people with disabilities. **Accessibility (WCAG
2.2 AA+) is core UX and a gate on every change**, not an afterthought.

## Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.44+ / Dart 3.12+ |
| State | Riverpod (`flutter_riverpod ^3.3`) |
| Navigation | go_router `^17.3` |
| Backend | Supabase (`supabase_flutter ^2.15`) — Postgres + RLS + Realtime + Auth |
| Secure storage | `flutter_secure_storage ^10.3`; biometric via `local_auth ^3` |
| Push | `firebase_core` + `firebase_messaging` |
| Value types | `equatable ^2`; `Result<T>` sealed classes |
| Calendar UI | `table_calendar` |
| Testing | `flutter_test`, `mocktail`, `integration_test`, `widgetbook` |
| Lints | `flutter_lints ^6` |

## Architecture (Clean Architecture)

```
lib/
  main.dart            # Firebase + Supabase.initialize(publishableKey) + ProviderScope
  app.dart             # MaterialApp.router: theme + highContrastTheme + senior mode + router
  core/                # theme(tokens), router, network, error, di, accessibility, widgets, utils, notifications
  features/<feature>/
    data/{datasources,models,repositories}      # only datasources touch Supabase
    domain/{entities,repositories,usecases}      # entities carry computed logic (L11)
    presentation/{pages,providers,widgets}
```

Dependency rule: `presentation → domain ← data`. `Result<T>` at data/domain
boundaries; no raw `try/catch` leaking to widgets. Full detail:
`.opencode/context/standards/`.

## Non-negotiables (Cuida+ Hard Overrides)

1. `Semantics` on every interactive widget (WCAG 2.2 AA).
2. RLS on every new Supabase table via `get_user_circles()`.
3. `Result<T>` error handling — no raw try/catch in domain/data.
4. Realtime subscription watched in `build()`, auto-disposed on unmount.
5. `ref.invalidate()` after every mutation (not `ref.refresh()`).
6. `.map((e) => ...)` not `.cast<T>()` on Supabase lists.
7. `SECURITY DEFINER` on cross-RLS SQL functions.
8. `context.mounted` guard after every `await`.
9. Spanish-first UI; every string localized (es-MX + en-US).
10. No PHI in logs / notification previews.

## Commands

```bash
flutter pub get
flutter analyze                       # static gate — 0 issues (Lesson L15)
dart format .
flutter test                          # unit + widget
flutter test --coverage               # → coverage/lcov.info
flutter run -d chrome                 # quick boot smoke
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
flutter build apk --debug             # Android build smoke
flutter build web                     # web build smoke
```

## Local gates (install once per clone)

```bash
git config core.hooksPath .githooks   # pre-commit: format + analyze + test + secrets scan
```

The pre-commit hook is the mechanical gate: it blocks commits with unformatted Dart,
analyzer/lint issues, failing tests, or staged secrets (`.env`, Firebase config,
key blobs). `git commit --no-verify` bypasses it — that means shipping unverified
code; don't. There is no CI workflow yet (no remote); the hook + the gauntlet are
the only enforcement. A GitHub Actions CI file is the upgrade path once the repo
has a remote.

## Engineering discipline

This repo uses an opencode agent system under [`.opencode/`](./.opencode/README.md)
that enforces a spec-first, gauntlet-driven ATDD workflow (the same discipline as the
`cuida-` API repo). The human reviews the **SPEC** (before) and the **EVIDENCE**
(after), never the diff. `opencode.json` globs `AGENTS.md`, the gauntlet skill, and
`.opencode/context/standards/*.md` into context, and configures the Figma, Brave
Search, and Chrome DevTools MCPs plus the `ponytail` plugin.

## Git & commit hygiene

Conventional Commits, atomic (≤ ~300 lines), feature branches only, never commit to
`main`, never commit secrets or Firebase config, `Co-Authored-By: opencode/big-pickle`
trailer. Types: `feat` `fix` `refactor` `chore` `docs` `test` `ci` `style`. Scopes:
`auth` · `circles` · `meds` · `schedules` · `status` · `notifications` · `core` ·
`theme` · `a11y` · `l10n` · `opencode`. Break big work into: entity → repository →
provider → screen → tests.

### Forbidden

- Never amend or force-push. Never commit to `main` without a PR/merge.
- Never commit secrets, keys, `.env`, `google-services.json`, or `GoogleService-Info.plist`.
- Never commit `build/`, `.dart_tool/`, or generated `l10n` output that shouldn't be tracked.

## Stop — ask the human

Pricing, 911/SOS policy, compliance scope, escalation timing, dosage rules, paid cloud
/ production deploy, or any change with legal/privacy weight (location, data export).
