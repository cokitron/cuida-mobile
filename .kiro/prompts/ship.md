# /ship — full disciplined flow: SPEC → approval → RED/GREEN/REFACTOR → gauntlet → EVIDENCE

> Run this on the **build** agent (`ctrl+shift+b`). Anything you type after `@ship`
> is the request. Obey `.kiro/skills/gauntlet/references/honesty-rules.md` throughout.

Take the request below through the full gauntlet pipeline.

1. **SPEC** — if no approved SPEC governs the feature, produce one (domain language,
   risk tier, accessibility acceptance, run `spec-guardian`) and **STOP** for my
   approval before writing code. Run gauntlet check #0:
   `bash .kiro/tools/check-spec-approved.sh <feature_path>` — no `APPROVED`, no code.
2. **RED** — one acceptance test per Gherkin Scenario (rendered widget/screen, asserts
   Semantics + observable state) plus unit tests; confirm they fail for the right reason.
3. **GREEN** — minimum code to pass, following `.kiro/skills/flutter-standards/SKILL.md`
   (Clean Architecture, `Result<T>`, Riverpod, Semantics on every interactive widget).
4. **REFACTOR** — meet the complexity/size constraints; leave tests untouched.
5. **GAUNTLET** — delegate to **gauntlet-runner** for the tier's check set (incl. the
   accessibility guideline matchers). For **T3** also delegate to **security-auditor**
   (RLS/secrets/PHI/auth) and **stack-reviewer**, and perform adversarial self-attack —
   turn every escape into a new test. Verification independence: the auditor is a fresh
   subagent that did not write the code.
6. **EVIDENCE** — produce `docs/evidence/<feature>.evidence.md` with a single rerun
   command at the top. Hand me the approved-SPEC pointer and the EVIDENCE only. Report
   pass / blocked / reduced-confidence honestly. Do not walk me through the diff.

Request:
