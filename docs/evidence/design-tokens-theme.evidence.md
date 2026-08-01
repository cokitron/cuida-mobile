# EVIDENCE: Design tokens & theme foundation (Phase 1)

- **SPEC:** docs/specs/design-tokens-theme.spec.md — **APPROVED by human** (verbal, recorded 2026-07-31)
- **Risk tier:** T1 (pure/local presentation change; no data or auth path)
- **Branch:** main (uncommitted working tree — `bae99b2` initial scaffold)
- **Rerun everything:** `flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`
- **Date of run:** 2026-07-31

## Scenario coverage (acceptance stream)

| SPEC scenario | Test | First saw RED | Now |
|---------------|------|---------------|-----|
| S1+S2 — warm surface, brand colors | app_theme_test: "renders the Cuida+ theme, not the demo purple" | ✓ (files missing) | pass |
| S3 — typography roles | typography_test: display/UI/body families | ✓ (files missing) | pass |
| S4 — buttons per DS | app_theme_test: "buttons are teal pills" | ✓ (files missing) | pass |
| S5 — ≥7:1 on warm surfaces | tokens_test: "text-primary/secondary meet 7:1" | ✓ (ratio bug: 1.005) | pass |
| S6 — a11y gate | app_theme_test: "accessibility gate" | ✓ (files missing) | pass |

Unit stream: tokens_test locks every token value to the Figma DS docs (17 tests total).

## Gauntlet results

| # | Check | Result | Numbers |
|---|-------|--------|---------|
| 1 | Full suite | pass | 17 passed, 0 failed, 0 skipped |
| 2 | Analyze | pass | `flutter analyze`, 0 issues |
| 3 | Format | pass | `dart format --set-exit-if-changed .`, 0 files changed |
| 4 | Complexity/size | pass (beyond tier) | max file 140 lines (typography.dart); no method > 30 lines; no `dynamic`; no try/catch; 0 new dependencies |
| 5 | Changed-line coverage | pass (beyond tier) | 37/37 executable lines in changed lib files (100%): contrast 16/16, app 8/8, app_theme 13/13; tokens/typography are const-only (no branchable statements), every value asserted |
| 6 | Accessibility | pass | `textContrastGuideline` ✓, `androidTapTargetGuideline` ✓, `iOSTapTargetGuideline` ✓; measured ratios: navy/warm50 15.8:1, text-secondary/warm50 7.1:1 (≥ 7:1 standard), white/teal-600 6.3:1 (AA 4.5:1 pass — label is DM Sans Bold 18 = WCAG large text) |
| 8 | Real execution | pass (beyond tier) | `flutter build web` succeeded (28.8s); CuidaApp rendered in widget tests |
| 9 | Supply chain & secrets | pass (beyond tier) | 0 new packages (fonts = bundled TTFs); no secrets in diff |

## Known, documented color notes (design system fidelity)

- `text-tertiary` (#8B95A5) on warm-50 measures **2.8:1** — fails AA. DS marks it
  "placeholders, disabled text" only. No screen ships it as readable text in this
  phase; Phase 2 must use it solely for placeholder/disabled copy (or request a
  darker value from design).
- `sem.warning` (#C4851C) on white measures **3.1:1** — fails AA for normal text.
  Phase 2 chips ("Pendiente") must pair it with a tinted background or larger
  weight.
- `teal-500` (#1A8F8F) with white text is 3.9:1 — hover-only per DS; primary actions
  stay teal-600.

These tokens are kept faithful to Figma and flagged; no screen code depends on the
failing pairs yet.

## Adversarial self-attack

T1 tier — not required. Still caught during GREEN: `Color.r` is a 0..1 double in
Flutter 3.27+ (dividing by 255 again produced 1.005:1 — fixed, now 15.8:1); `num.pow`
extension unavailable in this Dart version (now top-level `pow`); dark-channel linear
branch of the WCAG formula was uncovered (added black/white 21:1 sanity test).

## Honesty statement

- Unverified: none within scope. RLS/Realtime/auth checks are `n/a for tier` (no
  data or auth code in this phase).
- Blocked: none.
- Fonts render correctly at build time; visual parity of rendered glyphs vs Figma was
  not screen-reader/device-verified (no T3 UI; web build + widget render used).
- Confidence: **high** — SPEC approved; all T1 checks + a11y gate pass on one fresh run.

The gauntlet proves conformance to the SPEC; it does not prove the SPEC is complete
(e.g. the design system has more tokens — components, iconography, senior-mode
variants — deferred to later phases).
