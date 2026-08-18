# /gauntlet — run the risk-tiered gauntlet on the current change

> Run this on the **build** agent. Anything after `@gauntlet` is an optional focus.

Run the gauntlet on the current change.

1. Determine the risk tier from the approved SPEC (or infer it and say so).
2. Delegate to the **gauntlet-runner** subagent to execute the tier's full check set
   per `.kiro/skills/gauntlet/references/gauntlet-checks.md` (including the
   accessibility guideline matchers and changed-line coverage).
3. For **T3**, also run **security-auditor** (RLS/secrets/PHI/auth) and
   **stack-reviewer**, and perform adversarial self-attack — turn every escape into a
   new test before claiming done.
4. Produce/refresh `docs/evidence/<feature>.evidence.md` from
   `.kiro/skills/gauntlet/references/evidence-template.md` with a single rerun command
   at the top.
5. Report pass / blocked / reduced-confidence honestly. `blocked` and `unverified` are
   never `pass`. Do not walk me through the diff.

Optional focus:
