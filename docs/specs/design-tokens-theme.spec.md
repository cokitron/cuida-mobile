---
# --- machine-readable: parsed by the approval gate. Do not reformat these keys. ---
status: approved
approved_by: "human (verbal)"
approved_on: "2026-07-31"
risk_tier: T1
feature_path: lib/core/theme
phase: "1"
---

# SPEC: Phase 1 — Design tokens & theme foundation

- **Risk tier:** T1 (pure/local presentation change, no data or auth path)
- **Status:** APPROVED by human (verbal, this session) — approval recorded 2026-07-31
- **Dependencies added:** none (fonts are bundled TTFs, no new packages — ponytail ladder rung 2/3)

## Context

Cuida+ starts from the purple Flutter demo. Phase 1 establishes the visual
foundation extracted from the Cuida+ Figma Design System docs (file
`mzSAeCCR6XutqzQbYNuXGw`, nodes 35:2 Color, 35:131 Typography, 35:219 Spacing,
36:333 Components) so later phases can build screens against real tokens.

Out of scope: welcome/login screens (Phase 2), routing, auth, HTTP, Supabase,
focus-order badges, component widgets (BigAction, StatusChip…).

## Scenarios (domain language)

### S1 — Warm surfaces, not purple
GIVEN the app starts
WHEN it renders its first screen
THEN the screen background is the warm cream of the design system
AND the demo purple theme is gone.

### S2 — Brand colors
GIVEN the design system color palette
WHEN the app theme is built
THEN primary actions are teal-600
AND text on primary actions is white
AND titles and primary text are navy.

### S3 — Typography roles
GIVEN the three type families of the design system
WHEN the app renders text
THEN display/headings use Outfit (bold weights)
AND buttons/labels/badges use DM Sans
AND body text uses Rethink Sans.

### S4 — Buttons per the design system
GIVEN the component documentation for buttons
WHEN the app shows a primary button
THEN it is a teal pill at least 56dp tall with a white bold label
AND a secondary button is a teal-outlined pill
AND a ghost button has no border or fill.

### S5 — Legible on warm surfaces
GIVEN the text color palette
WHEN navy or the secondary gray is used for text on the warm background
THEN the contrast ratio is at least 7:1 (Cuida+ standard, above WCAG 2.2 AA's 4.5:1).

### S6 — Accessibility gate holds
GIVEN the app's first screen
WHEN accessibility guidelines are checked
THEN text contrast and tap-target guidelines pass
AND every rendered widget carries semantics.

## Acceptance stream (one test per scenario)

- S1+S2: `app_theme_test.dart` — pump `CuidaApp`, assert warm-50 scaffold, teal-600
  primary, navy text.
- S3: `typography_test.dart` — assert family/size/weight roles per the DS doc.
- S4: `app_theme_test.dart` — assert filled/outlined/text button themes (teal pill,
  56dp, stadium, ghost).
- S5: `tokens_test.dart` — assert measured contrast ≥ 7:1 for text-primary and
  text-secondary on warm-50 (computed with the WCAG formula, not eyeballed).
- S6: `app_theme_test.dart` — `meetsGuideline(textContrastGuideline)` +
  `androidTapTargetGuideline` + `iOSTapTargetGuideline`.

Unit stream: `tokens_test.dart` locks every token value (hex, spacing, radius,
touch targets) to the Figma DS doc.
