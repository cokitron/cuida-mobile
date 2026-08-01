---
description: Run the risk-tiered gauntlet on the current change and draft the EVIDENCE report.
agent: build
---

Run the gauntlet on the current change.

Optional focus: $ARGUMENTS

Steps:
1. Determine the risk tier from the approved SPEC (or infer it and say so).
2. Delegate to the `gauntlet-runner` subagent to execute the tier's full check set
   per `.opencode/skills/gauntlet/references/gauntlet.md` (including the accessibility
   guideline matchers).
3. For T3, also run `security-auditor` (RLS/secrets/PHI/auth) and `stack-reviewer`,
   and perform adversarial self-attack — turn every escape into a new test.
4. Produce `EVIDENCE.md` from the template with a single rerun command at the top.
5. Report pass / blocked / reduced-confidence honestly. Do not walk me through the diff.
