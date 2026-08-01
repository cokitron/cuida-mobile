---
description: Regenerate the EVIDENCE report from one fresh run of the current change.
agent: gauntlet-runner
---

Produce a fresh EVIDENCE report for the current change using
`.opencode/skills/gauntlet/references/evidence-template.md`.

Optional scope: $ARGUMENTS

Rules:
- Every number comes from ONE fresh run executed now. No remembered values.
- Put the single rerun command at the top so I can reproduce it
  (`flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`).
- Label any check that did not run as `blocked` or `unverified`, never `pass`.
- RLS/Realtime/push you couldn't run against the real Supabase project are `blocked`.
- If the SPEC is unapproved, say so and mark confidence reduced.
