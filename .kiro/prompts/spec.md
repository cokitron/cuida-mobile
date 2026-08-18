# /spec — write an acceptance SPEC for human approval

> Run this on the **plan** agent (`ctrl+shift+p` or `/plan`). Anything you type after
> `@spec` is the feature/fix request.

Write a domain-language acceptance SPEC for the request below using
`.kiro/skills/gauntlet/references/spec-template.md`.

Steps:
1. Investigate the relevant code (read-only) to ground the SPEC in this Flutter stack
   (Riverpod, go_router, Supabase, WCAG 2.2 AA+).
2. Write `docs/specs/<feature>.spec.md` with YAML frontmatter
   (`status: draft`, `risk_tier`, `feature_path: lib/features/<f>`) and a standard
   Gherkin `Feature:` block in **domain language** — behavior a caretaker or senior
   observes on screen. No widget/provider names, route paths, or table/column names.
3. Include the unhappy paths (not allowed, offline, session expired, wrong role) and
   at least one **screen-reader scenario**; add an accessibility acceptance line per
   UI scenario.
4. Assign the risk tier — **T3** for auth, biometric/PIN, medications, doses,
   escalation/SOS, RLS, Realtime, offline sync, push, payments.
5. Invoke the **spec-guardian** subagent to strip implementation leakage; apply its
   rewrites.
6. Set `status: awaiting-approval`, present the Gherkin block, and explicitly ask me
   to approve it (edit frontmatter to `status: approved` + `approved_by`). You may
   **never** self-approve. STOP before any code.

Request:
