# SPEC Template

Save as `docs/specs/<feature>.spec.md`. Fill in **before writing code**.

A SPEC has **two machine-readable parts** and the rest is prose:

1. **YAML frontmatter** — parsed by the approval gate (`check-spec-approved.sh`) and
   the pre-commit hook. If `status` is not `approved`, the builder must refuse to write
   feature code and the hook blocks commits that touch `feature_path`.
2. **A standard Gherkin `Feature:` block** — this is the artifact the human reads and
   approves. It is the behavior contract. Uncle Bob's rule: *"Specs are co-authored by
   humans and AI, but with final approval, ferociously defended, by the humans."*

Everything in the Gherkin block is **domain language** — behavior a caretaker or senior
observes on screen. No widget names, provider names, route paths, or table/column names.

---

~~~md
---
# --- machine-readable: parsed by the approval gate. Do not reformat these keys. ---
status: draft            # draft | awaiting-approval | approved
approved_by: ""          # human name — REQUIRED before status: approved
approved_on: ""          # ISO date, e.g. 2026-08-01
risk_tier: T2            # T0 | T1 | T2 | T3
feature_path: lib/features/<feature>   # dir this SPEC governs; the hook keys off this
phase: ""                # optional roadmap phase number
---

# SPEC: <short behavior name>

## What this is (one paragraph, plain language)
Describe the behavior a caretaker or senior would observe on screen, and why it matters.

## Behavior contract (standard Gherkin — this is what the human approves)

```gherkin
Feature: <the capability in one line, from the user's point of view>

  Background:
    Given <shared precondition true for every scenario, in domain language>

  Scenario: <happy path name>
    Given <a real-world situation>
    When <the caretaker or senior does something>
    Then <an observable outcome on screen>
    And <another observable outcome>

  Scenario: <unhappy path — not allowed / offline / session expired / wrong role>
    Given <situation>
    When <action>
    Then <observable, safe outcome>

  Scenario: <screen-reader user path>
    Given the person uses a screen reader
    When <action>
    Then <what the screen reader announces, and how errors are announced>
```

> Cover the unhappy paths — in Cuida+ these are where a senior gets hurt: not allowed,
> not found, offline, already confirmed, session expired, wrong role, screen-reader user.
> Every UI-facing Feature has at least one screen-reader scenario.

## Accessibility acceptance (every UI scenario)
- Every new interactive element has a spoken label (what does the screen reader say?).
- Errors are announced as a live region, not just shown in red.
- Reachable and operable with screen reader + large font (200%) + high contrast.
- Targets >= 44dp (56dp senior); text contrast >= 7:1.

## Acceptance stream -> Gherkin mapping (filled during RED)
One acceptance test per Scenario above. The test carries the implementation detail; the
Scenario carries the meaning.

| Gherkin Scenario | Acceptance test (file :: name) | Saw RED first |
|------------------|-------------------------------|---------------|
| <scenario name>  | <test_file.dart :: "...">     | [ ]           |

## Explicitly out of scope
List behavior this change does NOT cover.

## Tools / dependencies to add (ponytail ladder)
- `<package>: ^<version>` — why needed, why nothing in repo/SDK does it.
- (none) — preferred default.

## Data & privacy notes
- New Supabase table/column? RLS policy + `get_user_circles()` scope.
- New PHI on screen or notification? Kept out of logs?
- Realtime needed? Which table joins the publication?
- Bilingual strings needed (es-MX + en-US)?

## Definition of done
- Every Scenario has an acceptance test that failed first (RED) then passed.
- Accessibility gate green (semantics + guideline matchers).
- Gauntlet for `risk_tier` is green (see EVIDENCE).
- `status: approved` with `approved_by` set before any feature code is written.
~~~

---

## The Golden Rule (Uncle Bob)

> **Specs describe *what* the system does, never *how*.**
> Could these exact scenarios be implemented with a different state library or backend
> without changing a word? If not, they still leak. Run `spec-guardian` to catch it.

## Leakage Examples (what `spec-guardian` strips)

| Implementation leak (bad) | Domain language (good) |
|---------------------------|------------------------|
| `Given medicationsProvider returns []` | `Given the senior has no medications today` |
| `When context.go('/confirm/$id')` | `When the caretaker opens the dose to confirm` |
| `Then insert a row in medication_confirmations` | `Then the dose is recorded as taken` |
| `Given is_senior = true on the member row` | `Given the person is a senior in this circle` |
| `Then ref.invalidate(todaysMedsProvider)` | `Then today's list updates to show the dose taken` |

The tests carry implementation detail. The SPEC carries meaning.
