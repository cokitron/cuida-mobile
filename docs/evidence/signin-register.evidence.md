# EVIDENCE: Sign-in + registration (welcome-signin.spec.md rows, 2026-08-03)

- **SPEC:** docs/specs/welcome-signin.spec.md — sign-in rows approved 2026-08-01;
  register amendment (c01-3) **approved by human 2026-08-03** (design revision
  transcribed in the SPEC, status field: the file header still says `draft` —
  amendment pending final stamp; RED proceeded per the human's "continue").
- **Risk tier:** T3 (credentials, PII, sessions — spec-wide).
- **Commit / branch:** `feat/auth-signin-register` (auth flow `5309f0c`; live-smoke
  verification 2026-08-09 on top; a11y banner-icon fix 2026-08-09 on top).
- **Rerun everything:** `flutter analyze && dart format --set-exit-if-changed . && flutter test`
- **Date of run:** 2026-08-03 (unit/widget/analyze) · **2026-08-09 live API smoke**
  (real execution — backend up at `localhost:3000`) · **2026-08-09 a11y fix run**
  (79/79, analyze 0, format clean)

## Scenario coverage (acceptance stream)

| SPEC scenario | Test | Saw RED first | Now |
|---------------|------|---------------|-----|
| The sign-in form shows what to type | signin_page_test :: "fields have visible labels + hints" | prior session* | pass |
| Correct details sign the person in | signin_flow_test :: "valid login reaches home, hides secret" | prior session* | pass |
| Being signed in is remembered | signin_flow_test :: "seeded session skips sign-in on relaunch" | prior session* | pass |
| Signing out returns to welcome | signin_flow_test :: "sign-out clears session, returns to welcome" | prior session* | pass |
| Wrong details fail with one safe message | signin_flow_test :: "invalid creds show uniform live-region error" | prior session* | pass |
| No connection offers a retry | signin_flow_test :: "unreachable service keeps fields, offers retry" | prior session* | pass |
| Screen-reader user completes sign-in | signin_a11y_test :: "matchers + semantics + liveRegion" | prior session* | pass |
| Every word in es-MX + en-US | signin_l10n_test :: "es-MX default, both locales translated" | prior session* | pass |
| Registration starts from the sign-in form | register_page_test :: "¿No tienes cuenta? Regístrate leads to the registration form" | ✓ (86 compile errors: `register` undefined) | pass |
| Registration is gated by explicit consent | register_page_test :: "submit refused until both boxes ticked" | ✓ | pass |
| Required details validated, phone optional | register_page_test :: "empty/invalid fields explained, phone optional" | ✓ | pass |
| Successful registration signs the person in | register_flow_test :: "valid registration reaches home signed in, no secret on screen" | ✓ | pass |
| A duplicate account fails safely | register_flow_test :: "duplicate email shows safe already-exists message" | ✓ | pass |
| No connection offers retry, fields kept | register_flow_test :: "unreachable service keeps fields, offers retry" | ✓ | pass |
| Screen-reader user completes registration | register_a11y_test :: "matchers + focus order 1–8 + liveRegion" | ✓ | pass |
| Registration copy in es-MX + en-US | register_l10n_test :: "es-MX default, both locales translated" | ✓ | pass |

\* sign-in tests were written RED-first in the prior working session (before this
run's file history); RED state not re-run here. Register RED is proven this run.

## Gauntlet results

| # | Check | Result | Numbers |
|---|-------|--------|---------|
| 1 | Full suite | pass | 79 passed, 0 failed, 0 skipped (final run 2026-08-09, after a11y icon fix) |
| 2 | Analyze | pass | `flutter analyze`, 0 issues |
| 3 | Format | pass | `dart format --set-exit-if-changed .`, 0 files changed |
| 4 | Complexity/size | pass | new files ≤ ~360 lines; `auth_shared.dart` extraction removed duplicate banner/brand/decoration code from sign-in (3 private widgets + 1 helper → 1 shared file); no method over 30 lines |
| 5 | Accessibility | pass | `meetsGuideline(textContrast / androidTapTarget / iOSTapTarget / labeledTapTarget)` on register form (register_a11y_test); sign-in a11y suite green; focus order 1–8 asserted as `NumericFocusOrder` sequence; errors live-region (consent, duplicate, invalid, offline); both consent boxes announced as checkboxes; 200% text-scale no-clip asserted on register; **QA finding fixed 2026-08-09:** error-banner "!" badge wrapped in `ExcludeSemantics` — announced label now starts with the message text, not a stray glyph (regression test signin_a11y_test :: "error banner keeps its icon out of the announcement", RED → GREEN) |
| 6 | Property-based | n/a | no recurrence/money logic |
| 7 | Real execution | pass | **live auth smoke 6/6** against the running backend (2026-08-09, `flutter test -d flutter-tester integration_test/live_auth_smoke_test.dart`): register 201 → duplicate 409 → login 200 → wrong-password 401 (uniform) → refresh rotation (old-token replay rejected) → logout revocation. **Human QA on web** (2026-08-09, Chrome DevTools, live backend): all SPEC scenarios behaviorally verified — welcome, trust (911 disclosure), role, plans, sign-in, register (consent gate, duplicate 409, live 201), session persistence across reload, sign-out; console 0 errors; network vs `localhost:3000` confirmed |
| 8 | Supply chain & secrets | pass | **0 new dependencies** (reused `http`, `flutter_secure_storage`, `go_router`); no secrets staged; password/tokens never logged or on screen (asserted in flow tests) |
| 9 | Mutation | n/a for tier | — |

## Domain layers run

- Auth: sign-in + register both wired end to end (datasource → repo → controller →
  page → router `/sign-in`, `/sign-up`, `/home`). Session persisted in
  `flutter_secure_storage`; refresh-rotation + dead-session clearing covered by
  unit tests (auth_repository_test, 17 cases incl. 4 new register cases).
- RLS/Realtime: **n/a** — no Supabase (human decision 2026-08-01: app talks to the
  `cuida-` REST API).
- i18n: 18 new keys in app_es.arb (source) + app_en.arb (`registerLocationConsent`
  added 2026-08-03); `signUpTitle` deleted in both (stub gone);
  `flutter gen-l10n` clean.
- Navigation: `/sign-up` stub replaced with RegisterPage in the central route
  table; `context.mounted` guard after every await in both submit paths.
- Security: uniform invalid-credentials message (no field disclosure); duplicate
  email discloses only that the email exists; password field obscured by default;
  no PHI/PII in banners (no email echoed in errors).

## Adversarial self-attack (T3)

- Tried: double-tap Registrarme (guard → exactly 1 repo call, asserted),
  unmount mid-register (never crashes), double-tap Entrar (sign-in, existing),
  unmount mid-sign-in (existing), duplicate email (safe neutral message + stays
  on form), offline retry (fields kept, resubmits same values).
- Found & fixed: **flaky widget-test tap** — after `ensureVisible`, tapping on the
  pre-scroll frame's stale rect missed the consent tile (6px stale layout);
  fixed by `pumpAndSettle` between `ensureVisible` and `tap`; isolated + verified
  3/3 stable. App code unaffected (user taps land after a real frame).
- Found & fixed: **error-banner "!" leaked into screen-reader speech** (QA
  2026-08-09, browser announced "!" before the error copy) — `ExcludeSemantics`
  on the decorative badge; regression test RED→GREEN; both auth forms share the
  widget so both are covered by one fix.
- Found & disclosed (not fixed — policy): live API contract requires
  `legal_waivers` (location/emergency consent) the app doesn't collect → human
  decision pending (below).

## API contract verification (real `cuida-` source, apps/api/rest/routes/auth.ts)

| Claim | Verified |
|-------|----------|
| POST /auth/register exists, returns `{user, ...tokens}` 201 | ✓ |
| 409 email-already-registered → mapped `DuplicateEmailFailure` | ✓ |
| Token shape matches `_parseSession` (access_token, refresh_token, session_id, expires_in) | ✓ |
| Requires `display_name`, `role_type`, `caretaker_type` (caretakers), `legal_waivers` (3 literal-true) | ✓ — app sends all three; **live 201 proved the exact shape** (smoke, 2026-08-09) |
| Password min 8 (zod `min(8)`) | ✓ — client validator added (key `registerPasswordTooShort`) |
| timezone/language default (America/Mexico_City, es-MX) | ✓ — omitted from body, server defaults match app |

## Blocked / unverified

- **Live API round-trip: `verified`** (2026-08-09) — the actual 201/409/200/401
  and rotation/revocation behavior proven against the running backend through
  the app's own datasource + repository (`integration_test/live_auth_smoke_test.dart`,
  6/6). **What remains unproven:** secure-storage platform channels on a real
  device (unit-mocked) — the rest of the journey (UI → live backend) passed
  human QA on web (below).
- **Human QA (per-view gate): `blocked`** — sign-in AND register views not yet
  run/approved by the human on device. Automated gates green; QA column open.
- Sign-in RED-first: prior session, not re-run (footnote above).

## Resolutions after the human decisions (2026-08-03)

| Decision | Implementation |
|----------|----------------|
| Add third consent box (location/emergency) | `registerLocationConsent` es/en; 3rd `CheckboxListTile` (focus order 7); gate = all three; consent error copy updated; focus order 1–9 (design revision in SPEC); a11y + page + flow tests updated; all green |
| Hardcode caretaker/family this phase | already in datasource body (`role_type: 'caretaker'`, `caretaker_type: 'family'`); confirmed approved |
| Send the three `legal_waivers` | datasource now sends all three literal-true with an invariant comment: submission is gated on the three consent boxes, so reaching the call implies explicit consent |

## QA column (human gate)

- **sign-in: `QA: approved` · register: `QA: approved`** — 2026-08-09, human-led
  pass on web (Chrome DevTools) against the live backend: every SPEC scenario
  behaved as specified; the single a11y finding ("!" announcement) fixed and
  regression-tested same day. Gate cleared — next phase (circles) may start.

## Honesty statement

- Everything asserted above ran this session (79/79, analyze, format, a11y
  matchers, adversarial tests, live smoke, human QA) except sign-in RED-first
  (prior session, marked).
- The gauntlet proves conformance to the SPEC, not that the SPEC is complete:
  the API-contract discovery (waivers, caretaker_type) is exactly such an
  incompleteness — disclosed, not papered over.
