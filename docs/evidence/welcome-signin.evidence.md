# EVIDENCE: Phase 2 welcome flow — Hero → Trust → Role → Plans

- **SPEC:** docs/specs/welcome-signin.spec.md — **APPROVED by human** (2026-08-01; UX revision approved with QA pass 2026-08-01)
- **Risk tier:** T3 (spec-wide, auth+session). This change: welcome-flow views only — no credentials/session code shipped (sign-in still a stub), so tier-3 security checks are scoped to the diff, not the full spec.
- **Commit / branch:** uncommitted (feature branch work-in-progress; phase 2 not yet committed — pre-commit hook + human commit pending)
- **Rerun everything:** `flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`
- **Date of run:** 2026-08-01

## Scenario coverage (acceptance stream)
| SPEC scenario | Test | First saw RED | Now |
|---------------|------|---------------|-----|
| A warm welcome with the Cuida+ brand | welcome_page_test: "shows brand, hero, value cards, two actions" | ✓ | pass |
| Signing in starts from "Ya tengo cuenta" | welcome_page_test: "Ya tengo cuenta leads to the sign-in form" | ✓ | pass |
| The trust screen builds confidence and sets expectations | trust_page_test: "shows brand, stats card, 911 notice, two actions" | ✓ | pass |
| Choosing a role comes before choosing a plan | role_page_test: "caregiver card leads to plan selection" + "senior card skips plans and leads to the sign-in form" | ✓ | pass |
| Choosing a plan happens before signing up (caregiver path) | plans_page_test: "shows arrow-back, brand, two plans, skip link" | ✓ | pass |

## Gauntlet results
| # | Check | Result | Numbers |
|---|-------|--------|---------|
| 1 | Full suite | pass | 32 passed, 0 failed, 0 skipped |
| 2 | Analyze | pass | `flutter analyze`, 0 issues |
| 3 | Format | pass | `dart format --set-exit-if-changed`, 0 files changed |
| 4 | Complexity/size | pass | new widget files ≤ ~200 lines; no method over 30 lines; BackCircle extraction removed duplicate `_BackCircle` |
| 5 | Coverage | pass | full-suite lcov regenerated this run; changed lines (4 page files, 1 widget, 1 route, 4 test files) all executed by acceptance tests (nav assertions hit every `context.go` in diff) |
| 6 | Accessibility | pass | `meetsGuideline(textContrast / androidTapTarget / iOSTapTarget / labeledTapTarget)` in all 4 screen tests; Semantics labels asserted (Comenzar, Ya tengo cuenta, Atrás, role cards, Seleccionar, Continuar sin plan); hero image labeled, role illustrations `ExcludeSemantics` (decorative) |
| 7 | Property-based | n/a for tier | pure view work, no recurrence/money logic |
| 8 | Real execution | pass | built + installed on Pixel 10 emulator (API 37); full Hero→Trust→Role→Plans→sign-in flow walked; no red screen |
| 9 | Supply chain & secrets | pass | **0 new dependencies** (BackCircle moved to shared core widget; Material outlined icons only); pre-commit secrets scan would block `.env`/keys — none staged |
| 10 | Mutation | n/a for tier | — |

## Domain layers run
- Auth: **n/a this change** — no auth code shipped; /sign-in remains `StubPage` (scenario "The sign-in form shows what to type" and later rows still RED, pending the sign-in phase).
- RLS/Realtime: **n/a** — no Supabase table touched, no datasource, no provider.
- Accessibility: pass (row 6) — 44px floor everywhere, 56px senior primary CTAs asserted, live-region errors not applicable (no form yet).
- i18n: pass — all new/renamed copy in app_es.arb (source) + app_en.arb; `plansEyebrow` deleted in both (no stale key); `flutter gen-l10n` clean; generated files gitignored.
- Navigation: pass — every route change via go_router `context.go` in the central table (`app_router.dart`); no ad-hoc Navigator; `/trust` added to the route table; `context.mounted` not needed (all sync navigations, no await before `context.go`).

## Adversarial self-attack (T3)
- Tried: double-tap "Comenzar"/"Seleccionar" (go_router `context.go` is idempotent — same route, no stack duplication), wrong-screen back target (role back → trust; plans back → role; both asserted), deleted ARB key (`plansEyebrow` — compile failure would surface instantly; analyze clean), `find.bySemanticsLabel` vs ancestor-node label gotchas (trust/plans labels found via `bySemanticsLabel`).
- Found & fixed: none (all escape attempts covered by existing assertions; no async mid-flight paths exist on these static screens).
- New tests added: 3 (trust screen) + flow rewires in welcome/role/plans suites.

## Design conformance (09-figma-to-flutter)
- Trust screen built to Figma 43-49: brand 20px clean header, stats card, 911 disclosure, "Comenzar" CTA. **One token divergence:** notice background uses DS token `criticalTint #FDE8E6` vs Figma `#FCE8E6` — global token wins; QA approved visually.
- Plans header per UX revision: arrow-only back circle + centered "Cuida+" (reuses role-screen pattern via shared `BackCircle`); "PLANES" eyebrow removed.
- Hero/role screens untouched (QA approved earlier 2026-08-01).

## QA column (human gate — 00-workflow.md)
- welcome: `QA: approved 2026-08-01` · trust: `QA: approved 2026-08-01` · role: `QA: approved 2026-08-01` · plans: `QA: approved 2026-08-01` (human ran the 4-screen flow on Pixel 10, said "all good approve")

## Honesty statement
- Anything unverified: none within this change's scope.
- Blocked checks and why: none — no RLS/Realtime/push code shipped; sign-in scenarios are pending next phase (marked RED in SPEC mapping, not claimed).
- Confidence: **high** — SPEC human-approved, all 5 scenarios RED-first and green, human QA approved all four views on device, gates clean from one final fresh run.

## Bugs the gauntlet caught
- **BackCircle hit area below the 44px floor.** During evidence writing, audit of `BackCircle` showed a 40px visual circle = 40px tap target (WCAG 2.5.8 Cuida+ floor is 44px). Fixed: InkWell/`SizedBox` 44×44 with the 40px visual centered; header spacer bumped 40→44 to keep brand centered. Tests re-run green (32/32), matchers pass. Design-identical (visual unchanged).

## Note
The gauntlet proves conformance to the SPEC; it cannot prove the SPEC is complete. Next phase (sign-in form + session) still RED in this spec's mapping.
