---
description: Full disciplined flow for a change — SPEC → approval → RED/GREEN/REFACTOR → gauntlet → EVIDENCE.
agent: build
---

Take this request through the full gauntlet pipeline.

Request: $ARGUMENTS

1. **SPEC** — if no approved SPEC exists, produce one (domain language, risk tier,
   accessibility acceptance, run `spec-guardian`) and STOP to get my approval before
   writing code.
2. **RED** — write failing acceptance (rendered-widget) + unit tests for each scenario;
   confirm they fail for the right reason.
3. **GREEN** — minimum code to pass, following `.opencode/context/standards/` (Clean
   Architecture, Result<T>, Riverpod, Semantics on every interactive widget).
4. **REFACTOR** — meet the complexity/size constraints; leave tests untouched.
5. **GAUNTLET** — run the tier's checks (`gauntlet-runner`; + `security-auditor` and
   `stack-reviewer` for T3; + adversarial self-attack for T3; + accessibility gate).
6. **EVIDENCE** — hand me the approved-SPEC pointer and the EVIDENCE report only.

Obey `.opencode/skills/gauntlet/references/honesty-rules.md` throughout. Stop at step
1 for approval unless I already approved a SPEC for this work.
