# /evidence — regenerate the EVIDENCE report from one fresh run

> Run this on the **build** or **gauntlet-runner** agent. Anything after `@evidence`
> is an optional scope.

Produce a fresh EVIDENCE report for the current change using
`.kiro/skills/gauntlet/references/evidence-template.md` at
`docs/evidence/<feature>.evidence.md`.

Rules:
- Every number comes from ONE fresh run executed now. No remembered values.
- Put the single rerun command at the top so I can reproduce it, e.g.
  `flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`.
- Label any check that did not run as `blocked` or `unverified`, never `pass`.
- RLS/Realtime/push you couldn't run against the real Supabase project are `blocked`.
- Include a scenario→test table showing each Gherkin Scenario was RED first.
- If the SPEC is unapproved, say so and mark confidence **reduced**.
- Close with: *the gauntlet proves the code meets the SPEC; it does not prove the SPEC
  is complete.*

Optional scope:
