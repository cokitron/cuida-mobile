# Workflow — Spec-First ATDD with Gauntlet

## The Pipeline

```
SPEC → RED → GREEN → REFACTOR → [HUMAN QA] → GAUNTLET → EVIDENCE
```

Human reviews SPEC (before) and EVIDENCE (after), never the diff.

## Human QA gate — per-view sign-off (mandatory)

The human is the QA of the acceptance stream. **Every view/screen built stops the
pipeline: the human runs/opens it, checks it, and approves before any further view
or phase is started.** Automated tests prove the SPEC; the human proves the look,
feel, and real-device behavior. No view is "done" without a human QA approval.

- Stop point: after GREEN+REFACTOR of a view's acceptance tests, before its gauntlet
  run and before the next view.
- What the human checks: rendered UI, semantics/screen-reader behavior, both locales,
  real interaction against the live API where relevant.
- Record per view in EVIDENCE: `QA: approved` (with date) or `QA: blocked` (with
  reason — halts further views until resolved).

## Ponytail Ladder (lazy senior dev mode)

Before writing code: (1) YAGNI? (2) Already in codebase? (3) Dart/Flutter SDK? (4)
Native platform? (5) Already-installed package? (6) One line? (7) Only then: minimum code.

## Two Test Streams (always, both)

1. **Acceptance** — per SPEC scenario, rendered widget/screen, asserts user-observable
   behavior + Semantics tree
2. **Unit** — repositories, entity getters, pure functions, fast, no I/O

Write test → watch it **fail for the right reason** → implement.

## Risk Tiers

| Tier | When | Checks |
|------|------|--------|
| T0 | typo, comment | test suite + analyze |
| T1 | pure/local | + format |
| T2 | normal feature | + complexity, coverage, a11y, real exec, supply chain |
| T3 | auth/health/RLS/Realtime/offline/push | ALL + property tests + adversarial self-attack |

**T3 by default:** auth, biometric/PIN, medications, doses, escalation/SOS, RLS,
Realtime, offline sync, push, payments.

## Accessibility = Gate (every tier, every UI change)

WCAG 2.2 AA (7:1 contrast, 44/56px targets, labeled taps, liveRegion errors,
`meetsGuideline` matchers). Not optional. Not self-certified by eyeballing.

## Definition of Done

- SPEC exists, domain-language, human-approved
- Each scenario has acceptance test that was RED first
- Every view human-QA'd and approved (`QA: approved` in EVIDENCE) before the next
  view or phase starts; `QA: blocked` halts the pipeline
- `flutter analyze` clean, `dart format` clean
- Risk-tier gauntlet green; blocked checks disclosed
- Accessibility gate green
- Strings in es-MX + en-US
- New tables have RLS + policies
- EVIDENCE report with single rerun command

## Honesty Rules (absolute)

- Never weaken a test to make it pass
- Never report a check you didn't run — `blocked`/`unverified` ≠ `pass`
- If SPEC unapproved → reduced confidence
- Gauntlet proves conformance to SPEC, not that SPEC is complete
