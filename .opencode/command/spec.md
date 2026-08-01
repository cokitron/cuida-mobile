---
description: Write a domain-language acceptance SPEC for a feature or fix, then get human approval.
agent: plan
---

Write an acceptance SPEC for the following request using
`.opencode/skills/gauntlet/references/spec-template.md`.

Request: $ARGUMENTS

Steps:
1. Investigate the relevant code (read-only) to ground the SPEC in this Flutter stack.
2. Draft domain-language Given/When/Then scenarios — include the unhappy paths and an
   accessibility acceptance line per UI scenario.
3. Assign a risk tier (T3 for auth, medications, doses, escalation/SOS, RLS, Realtime,
   offline sync, push, payments).
4. Run the `spec-guardian` subagent to strip implementation leakage.
5. Present the final SPEC and explicitly ask me to approve it before any code.
