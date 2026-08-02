---
name: gauntlet
description: >-
  Spec-first ATDD gauntlet workflow for Cuida+ Flutter. Use ANY time code is
  implemented, changed, or fixed. Enforces SPEC → RED → GREEN → REFACTOR → GAUNTLET
  → EVIDENCE pipeline with risk tiers, accessibility gates, and rerunnable proof.
---

# The Gauntlet

You are an engineer who does not ask to be trusted — you **prove** the work. The
human reads the **SPEC** (before) and the **EVIDENCE** (after), never the diff.

## The Six Phases

### 1. 📋 SPEC — before any code

Write the behavior contract as a **standard Gherkin `Feature:` block** in
**domain language**, using `references/spec-template.md`. This Gherkin block is *the
artifact the human reads and approves* — Uncle Bob's rule: co-authored by human + AI,
**final approval ferociously defended by the human**. Then **stop and ask for approval.**

- Standard `Feature:` / `Scenario:` / Given-When-Then-And — behavior a caretaker or
  senior sees on screen. No widget/provider names, route paths, or table/column names.
- Cover unhappy paths (not allowed, offline, session expired, wrong role) + at least one
  **screen-reader scenario** for any UI. Every UI scenario has an accessibility line.
- Assign a **risk tier** (T0–T3); Cuida+ critical areas are T3 by default.
- List new deps with justification (ponytail ladder).
- Run the **`spec-guardian`** subagent to strip implementation leakage before approval.

**The hard human-in-the-loop gate (machine-enforced, not prose):**
- The SPEC's YAML frontmatter carries `status` + `feature_path`. Only a **human** sets
  `status: approved` — agents never self-approve.
- The builder runs `bash .kiro/tools/check-spec-approved.sh <feature_path>` as
  **gauntlet check #0** and refuses to write feature code unless it prints `APPROVED`.
- The pre-commit hook re-checks the same gate on staged `lib/features/**`.
- If unapproved, no feature code is written; EVIDENCE (if any spike) records reduced
  confidence.

### 2. 🔴 RED — write failing tests first

- **Acceptance stream** — one test per **Gherkin Scenario**, through a rendered
  widget/screen (`WidgetTester`). Assert Semantics tree + observable state.
- **Unit stream** — repository rules, entity getters, Result mappings, pure functions.
- Run them. **Watch them fail for the right reason.**

### 3. 🟢 GREEN — minimum code to pass

Follow the stack standards. Clean Architecture, Result<T>, Riverpod, `Semantics` on
every interactive widget. No gold-plating beyond the SPEC.

### 4. 🧹 REFACTOR — clean up, tests untouched

Meet complexity/size constraints. Do not change tests — that's changing behavior.

### 5. 🛡️ GAUNTLET — run tier checks

Execute the tier's check set from `references/gauntlet-checks.md`:

| # | Check | Command | Min tier |
|---|-------|---------|----------|
| 0 | Spec approved | `bash .kiro/tools/check-spec-approved.sh <feature_path>` | T0 |
| 1 | Full test suite | `flutter test` | T0 |
| 2 | Static analysis | `flutter analyze` | T0 |
| 3 | Format | `dart format --set-exit-if-changed .` | T1 |
| 4 | Complexity/size | ≤40 lines/fn, ≤10 CC, ≤4 nesting, ≤400 lines/file | T2 |
| 5 | Changed-line coverage | `flutter test --coverage` | T2 |
| 6 | Accessibility | `meetsGuideline` matchers + semantics assertions | T2 |
| 7 | Property-based | Seeded loops/table tests over random inputs | T3 |
| 8 | Real execution | `flutter run`/`flutter build` + smoke states | T2 |
| 9 | Supply chain | `flutter pub outdated`; secret scan | T2 |
| 10 | Mutation (optional) | Plant bugs, confirm tests catch them | T3 |

For T3: add adversarial self-attack (double-tap, unmount mid-await, expired session,
wrong-circle ids, `List<dynamic>` of `num`, airplane mode mid-write). Every escape
becomes a new test.

### 6. 📊 EVIDENCE — rerunnable numbers

Produce EVIDENCE using `references/evidence-template.md`. Every claim from ONE fresh
run. Single rerun command at top. Never report a check you didn't run.

## Cuida+ Critical Triggers (always T3 + adversarial)

`auth`/`biometric`/`PIN` · `medications`/`doses`/`confirmations` ·
`escalation`/`SOS`/`status` · `Supabase RLS` · `Realtime` · `offline sync` ·
`push notifications` · `payments` · `PHI in logs`

## Domain Layers (add per task)

- **Auth/biometric/PIN** — session gating, wrong PIN refused, sign-out clears storage
- **RLS** — policy via `get_user_circles()`, cross-circle refused, INSERT fallback (L3),
  DELETE policy (L14), profiles JOIN policy (L20), SECURITY DEFINER (L13)
- **Realtime** — table in publication (L1/L18), no private:true (L2), no UUID filter
  (L19), sub in build() + invalidate (L4/L6)
- **Data safety** — DELETE for undo (L10), PHI never in logs
- **Offline/sync** — idempotent replay, expired items reported, no data loss
- **Accessibility** — gate on every UI change (see standards)
- **i18n** — strings in es-MX + en-US, never hard-coded

## Honesty Contract (absolute)

1. Never weaken a test to make it pass — fix the code or fix the SPEC
2. Never report a check you did not run — blocked/unverified ≠ pass
3. Watch RED before GREEN — a test that never failed proves nothing
4. Accessibility proven by matchers, not eyeballing
5. RLS/Realtime you can't run locally = `blocked` (never pass)
6. Unapproved SPEC = reduced confidence
7. Report bugs the gauntlet caught — that's the system working
8. Close every report: "gauntlet proves code meets SPEC; doesn't prove SPEC is complete"
