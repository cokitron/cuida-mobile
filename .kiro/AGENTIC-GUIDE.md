# Cuida+ Agentic Development Guide

How to build Cuida+ with this OS **effectively** and **token-efficiently**. Read this
once; it is the operating manual for the `plan` and `build` agents and the gauntlet.

## The one idea

> The human reviews the **SPEC** (before) and the **EVIDENCE** (after) — **never the
> diff.** Everything here exists to make that trade safe.

This is Uncle Bob's ATDD applied to a senior-care app: the agent writes code and unit
tests you don't read; you defend the **Gherkin behavior contract** and read the
**evidence** that it holds. The gauntlet is what earns that trust mechanically.

## The loop (every feature, every fix)

```
   ┌─ plan agent ─────────────┐        ┌─ build agent ─────────────────────────┐
   │ /plan <request>          │        │ /build (needs APPROVED spec)           │
   │  → reads code (read-only)│        │  0. check-spec-approved.sh  (HARD GATE)│
   │  → writes Gherkin SPEC    │        │  RED  → 1 test / Gherkin Scenario      │
   │  → spec-guardian de-leaks │        │  GREEN→ minimum code                   │
   │  → status: awaiting-approval       │  REFACTOR → constraints                │
   └───────────┬──────────────┘        │  GAUNTLET → tier checks + a11y         │
               │                        │  fresh subagent audits (independence)  │
        ★ HUMAN APPROVES ★              │  EVIDENCE → rerunnable numbers         │
        (edits frontmatter              └───────────┬────────────────────────────┘
         status: approved)                          │
               └──────────────────────────────► human reads EVIDENCE
```

**You (human) touch two points:** approve the Gherkin, read the evidence. That's it.

## What "approval" means (machine-enforced, not vibes)

Each SPEC (`docs/specs/<feature>.spec.md`) starts with YAML frontmatter:

```yaml
status: awaiting-approval     # you change this to: approved
approved_by: "Your Name"      # required before approved
feature_path: lib/features/auth
risk_tier: T2
```

- **Only a human sets `status: approved`.** The `plan` and `build` agents are
  instructed they may never self-approve — and the tooling assumes they won't.
- `build` runs `bash .kiro/tools/check-spec-approved.sh <feature_path>` as **gauntlet
  check #0**. No `APPROVED` → it refuses to write feature code.
- `.githooks/pre-commit` runs the same gate on staged `lib/features/**`. Feature code
  can't even be committed without an approved SPEC (`git commit --no-verify` bypasses,
  which means shipping unverified — don't).
- The gate **fails open on internal errors** so it can never wedge the repo; it only
  blocks on a *definite* "governed feature + unapproved spec."

Install the hook once per clone: `git config core.hooksPath .githooks`.

## The agents

| Agent | Role | Writes | Never does |
|-------|------|--------|------------|
| `plan` | Spec author | `docs/specs/*.spec.md` only | write code, self-approve |
| `spec-guardian` | Leakage reviewer (subagent) | nothing | add/remove behavior |
| `build` | Implementer + gauntlet | `lib/**`, `test/**`, `docs/evidence/*` | write code w/o approved spec, weaken a test, self-approve |

Switch with the keyboard shortcuts (`ctrl+shift+p` plan, `ctrl+shift+b` build) or by
naming the agent.

## Writing a good Gherkin SPEC

Standard Gherkin, **domain language only** — behavior a caretaker or senior sees:

```gherkin
Feature: Caretaker signs in to reach their circle

  Scenario: Wrong credentials fail uniformly
    Given the caretaker enters an email or password that is not recognized
    When they submit the sign-in form
    Then a single neutral message says the email or password is invalid
    And a screen reader announces that message as it appears
```

The **golden test**: *could this be built on a different backend or state library
without changing a word?* If not, it leaks — `spec-guardian` will catch names like
providers, routes, tables, `Result<T>`, `ref.invalidate`. The tests carry the "how";
the SPEC carries the "what."

Every UI feature needs: happy path + unhappy paths (not allowed, offline, session
expired, wrong role) + **at least one screen-reader scenario**. In Cuida+ the unhappy
paths are where a senior gets hurt.

## Risk tiers (drives how hard the gauntlet bites)

| Tier | What | Gauntlet checks |
|------|------|-----------------|
| T0 | typo, copy, comment | 0,1,2 |
| T1 | pure/local, no data/auth | 0,1,2,3 |
| T2 | normal feature/screen | 0,1,2,3,4,5,6,8,9 |
| T3 | auth · PIN/biometric · meds/doses · SOS/escalation · RLS · Realtime · offline · push · payments | 0–9 + adversarial self-attack + property tests |

**Cuida+ default:** anything in that T3 list is T3, no debate.

## Token efficiency — do this

- **Delegate breadth to subagents.** Broad codebase investigation, multi-file audits,
  and the independent EVIDENCE audit go to fresh subagents so the main context stays
  lean. The build agent already spawns a fresh auditor for verification independence.
- **Search, don't slurp.** Use `grep`/`code` to find the 20 relevant lines; don't read
  whole files "to be safe." Read a file only when you'll act on it.
- **Small SPECs.** Split a feature into a sequence: entity/model → repository →
  provider → screen. Each is one approvable Gherkin file and one atomic commit
  (≤ ~300 lines). Small steps = cheap re-runs and tight reviews.
- **Let the gate say no early.** Check #0 runs before RED — don't spend tokens
  implementing against an unapproved spec.
- **One rerun command in EVIDENCE.** `flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`
  reproduces the headline; don't paste walls of log.
- **Don't re-explain the diff.** The human isn't reading it. Spend words on SPEC clarity
  and honest EVIDENCE, not code narration.

## Token efficiency — don't

- Don't dump entire files into chat or restate steering docs already in context.
- Don't ask the human to review code. Route their attention to Gherkin + evidence.
- Don't gold-plate beyond the SPEC (ponytail ladder: YAGNI → in repo? → SDK? → native? →
  installed pkg? → one line? → *then* minimal code).
- Don't report a check you didn't run. `blocked`/`unverified` ≠ `pass`.

## Honesty contract (absolute)

Never weaken a test to make it pass. Watch RED before GREEN. Accessibility is proven by
`meetsGuideline` matchers, not eyeballing. RLS/Realtime you can't run locally = `blocked`.
Close every EVIDENCE report: *the gauntlet proves the code meets the SPEC; it does not
prove the SPEC is complete.* That last part is the human's job — which is why they
approve the Gherkin.

## Quick reference

```
Human:   /plan <request>            # get a Gherkin SPEC
Human:   review Gherkin → set status: approved, approved_by in the .spec.md
Human:   /build                      # implement under the approved spec
Agent:   check#0 gate → RED → GREEN → REFACTOR → GAUNTLET → EVIDENCE
Human:   read docs/evidence/<feature>.evidence.md
Commit:  pre-commit re-runs the gate + format + analyze + test + secrets scan
```

Files that define the OS: `.kiro/agents/{plan,build,spec-guardian}.json` ·
`.kiro/skills/gauntlet/SKILL.md` + `references/` · `.kiro/tools/check-spec-approved.sh` ·
`.githooks/pre-commit` · `.kiro/steering/*.md`.
