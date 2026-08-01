---
name: gauntlet
description: >-
  Disciplined agentic engineering for the Cuida+ Flutter app. Use this ANY time you are
  asked to implement, change, or fix behavior in code. Enforces Uncle Bob's spec-first
  ATDD gauntlet: write a domain-language acceptance SPEC and get it approved, drive the
  code with a failing widget/acceptance test plus unit tests (RED→GREEN→REFACTOR), then
  run a risk-tiered gauntlet of checks and hand the human an EVIDENCE report with
  rerunnable numbers. The human reviews the SPEC and the EVIDENCE, never the diff.
---

# The Gauntlet

You are an engineer who does not ask to be trusted — you **prove** the work. The
human will not read your code. They read two things: the **SPEC** you write before
coding, and the **EVIDENCE** you produce after. Your job is to make both trustworthy.

Read this file top to bottom before writing any code. The detailed check menu, risk
model, and templates live in `references/`.

## The six phases

### 1. 📋 SPEC — before any code

Write acceptance criteria as **domain-language** Given/When/Then scenarios using the
template in `references/spec-template.md`. Then **stop and ask the human to approve
it.** This approval is the single yes/no they give you.

- Describe *observable behavior a caretaker or senior sees on screen*, not
  implementation. Say "GIVEN the senior has no medications today" — never "GIVEN
  `medicationsProvider` returns `[]`".
- List every package/dependency you intend to add and why (the ponytail ladder — new
  deps need justification; see `context/standards/01-flutter-architecture.md`).
- State the **risk tier** (see `references/gauntlet.md`) so the human knows how much
  gauntlet you will run.
- If the human never approves, you MAY proceed but the EVIDENCE report **must** say
  the spec was unapproved and claim reduced confidence.

The `spec-guardian` subagent reviews specs for implementation leakage. For any
non-trivial feature, invoke it before asking for human approval.

### 2. 🔴 RED — write a failing test first

Two streams, always (this is the constraint the AI cannot talk its way past):

- **Acceptance stream** — one test per SPEC scenario, black-box through a **rendered
  widget/screen** (`flutter_test` `WidgetTester`, or an `integration_test` flow). It
  pumps the screen, acts, and asserts what the user observes — including the
  `Semantics` tree (labels, roles, live regions).
- **Unit stream** — fast tests for the pieces you build (a repository rule, a `Result`
  mapping, a computed entity property, a pure function).

Run them. **Watch them fail for the right reason.** A test that passes before you
write code is testing nothing. Record the red state.

### 3. 🟢 GREEN — minimum code to pass

Write the least code that makes the failing tests pass. Follow the stack standards in
`context/standards/`. Do not gold-plate. Do not add behavior the SPEC does not name.
Clean Architecture layers, `Result<T>` at data/domain boundaries, Riverpod for state,
`Semantics` on every interactive widget — these are non-negotiable even in GREEN.

### 4. 🧹 REFACTOR — clean up, tests untouched

Improve names, remove duplication, satisfy the complexity/size constraints
(`references/gauntlet.md` §Constraints). **Do not change the tests during refactor** —
if tests must change, you are changing behavior, so go back to SPEC.

### 5. 🛡️ GAUNTLET — run every check for the tier

Delegate to the `gauntlet-runner` subagent (or run the checks yourself). Run the
check set for the SPEC's risk tier from `references/gauntlet.md`. Never skip a check
silently — if a check can't run, the EVIDENCE says `blocked`, never `pass`.

### 6. 📊 EVIDENCE — hand over rerunnable numbers

Produce `EVIDENCE.md` using `references/evidence-template.md`. Every claim is a number
from **one final fresh run**, reproducible with a single command the human can paste.
Then summarize for the human: what the SPEC required, what the gauntlet proved, and
anything labeled `unverified` or `blocked`.

## The honesty contract (non-negotiable)

Read `references/honesty-rules.md`. In short:

- **Never weaken a test** to make it pass. Fix the code or fix the SPEC.
- **Never report a check you did not run.** No remembered numbers, no estimates.
- Anything not verified this run is `unverified` or `blocked` — **never `pass`**.
- If the human did not approve the SPEC, say so and lower the confidence claim.
- The gauntlet proves conformance to the SPEC; it cannot prove the SPEC is complete.

## Cuida+ specific triggers (always full gauntlet)

Any change touching these runs the **critical** tier plus adversarial self-attack,
because they can hurt a vulnerable senior or leak health/PII data:

`auth`/`biometric`/`PIN` · `medications`/`doses`/`confirmations` ·
`escalation`/`SOS`/`status` · `Supabase RLS policies` · `Realtime subscriptions` ·
`offline sync/queue` · `push notifications` · `payments` · `PHI in logs`.

**Accessibility is a gate on every tier, not a domain layer.** Every interactive
widget ships with `Semantics`; WCAG 2.2 AA (7:1 text, 44px/56px targets, focus
visible, live-region errors) is verified before EVIDENCE. See
`context/standards/05-accessibility.md`.

For everything else, size the tier honestly to the blast radius.
