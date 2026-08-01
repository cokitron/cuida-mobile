# `.opencode/` — Cuida+ Agentic Engineering System

This folder turns Cuida+'s agents into **disciplined engineers**. It is a concrete
implementation of Robert C. "Uncle Bob" Martin's *gauntlet* strategy for agentic
coding, wired into the [opencode](https://opencode.ai) config model and specialized
for **this** stack (Flutter + Riverpod + go_router + Supabase, senior-care WCAG 2.2 AA+).
It mirrors the discipline of the `cuida-` API repo.

> Uncle Bob's thesis: *"My strategy is to not read the code written by my agents. I
> surround them with extreme constraints — unit tests, gherkin tests, QA procedures,
> quality metrics, mutation testing, coverage — the gauntlet."*
>
> The humans read the **SPEC** (before) and the **EVIDENCE** (after), never the diff.

---

## The pipeline

```
 📋 SPEC ──▶ 🔴 RED ──▶ 🟢 GREEN ──▶ 🧹 REFACTOR ──▶ 🛡️ GAUNTLET ──▶ 📊 EVIDENCE
 human           failing     min code       clean up,        tier checks       human reads
 approves        widget +    to pass        tests             + a11y gate       the report,
 (yes/no)        unit test                  untouched                           not the code
```

Two documents cross the human/agent boundary:

1. **SPEC** — domain-language Given/When/Then acceptance criteria (what a caretaker or
   senior sees on screen) + risk tier + accessibility acceptance. The human approves it.
2. **EVIDENCE** — real, rerunnable numbers from one final fresh run. The human reads
   this to confirm the work is trustworthy.

Everything else (implementation, tests) is written by agents and **not reviewed
line-by-line** — it is trusted *because* it survived the gauntlet.

---

## Folder map

```
.opencode/
├── README.md                     ← you are here
├── agent/                        ← agent definitions (filename = agent name)
│   ├── plan.md                   PRIMARY  spec author (read-only)
│   ├── build.md                  PRIMARY  gauntlet-driven implementer
│   ├── spec-guardian.md          subagent strips implementation leakage from specs
│   ├── gauntlet-runner.md        subagent runs the checks, writes EVIDENCE
│   ├── stack-reviewer.md         subagent verifies Flutter/Riverpod/Supabase conformance
│   └── security-auditor.md       subagent RLS, secrets, PHI, auth review
├── command/                      ← slash commands (/spec, /gauntlet, /evidence, /ship)
├── skills/
│   └── gauntlet/
│       ├── SKILL.md              the workflow contract
│       └── references/
│           ├── gauntlet.md       check menu (flutter commands) + risk model + a11y gate
│           ├── spec-template.md
│           ├── evidence-template.md
│           └── honesty-rules.md  anti-cheating rules
└── context/
    └── standards/                ← "how we build" (loaded into every prompt)
        ├── 00-workflow.md            ATDD, ponytail ladder + hard overrides, DoD
        ├── 01-flutter-architecture.md
        ├── 02-riverpod-state.md
        ├── 03-go-router.md
        ├── 04-supabase-rls-realtime.md
        ├── 05-accessibility.md       WCAG 2.2 AA+ — the big one
        ├── 06-testing.md
        ├── 07-i18n-l10n.md
        └── 08-security-privacy.md
```

## How it is loaded

`opencode.json` → `instructions` globs `AGENTS.md`, the gauntlet `SKILL.md`, and every
standard into the model's base context. Agents in `agent/` add role-specific behavior;
commands in `command/` are explicit entry points. MCPs (Figma, Brave Search, Chrome
DevTools) and the `ponytail` plugin are configured there too.

## The one rule that makes this work

**The gauntlet proves the code meets the SPEC. It cannot prove the SPEC is right.**
That is why the SPEC goes to a human. Effort scales with risk (see
`skills/gauntlet/references/gauntlet.md`): a typo runs two checks; anything touching
**auth, medications, doses, escalation/SOS, RLS, Realtime, offline sync, push, or
payments** runs the full gauntlet plus adversarial self-attack. **Accessibility is a
gate on every tier.**
