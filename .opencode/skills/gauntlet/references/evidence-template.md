# EVIDENCE template — the document the human reads instead of the code

Produce this after the gauntlet, from **one final fresh run**. Every number is real
and reproducible. If you did not run a check, its row says `blocked` or `n/a for tier`
— never `pass`. Save as `docs/evidence/<feature>.evidence.md`.

---

```md
# EVIDENCE: <feature name>

- **SPEC:** docs/specs/<feature>.spec.md — **APPROVED by <human>** / UNAPPROVED
- **Risk tier:** T3
- **Commit / branch:** <sha or branch>
- **Rerun everything:** `flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`
- **Date of run:** <ISO timestamp>

## Scenario coverage (acceptance stream)
| SPEC scenario | Test | First saw RED | Now |
|---------------|------|---------------|-----|
| senior has no meds today | meds_today_test: "empty state" | ✓ | pass |
| dose already confirmed | confirm_test: "double tap is idempotent" | ✓ | pass |

## Gauntlet results
| # | Check | Result | Numbers |
|---|-------|--------|---------|
| 1 | Full suite | pass | 84 passed, 0 failed, 0 skipped |
| 2 | Analyze | pass | `flutter analyze`, 0 issues |
| 3 | Format | pass | `dart format`, 0 files changed |
| 4 | Complexity/size | pass | max method 31 lines, max nesting 3 |
| 5 | Changed-line coverage | pass | 100% of 46 changed lines (lcov) |
| 6 | Accessibility | pass | textContrast + tapTarget + labeledTapTarget guidelines pass; TalkBack pass |
| 7 | Property-based | pass | day-matching over 1000 random schedules, 0 counterexamples |
| 8 | Real execution | pass | ran on Pixel 7 emulator; loading→success→empty verified, no red screen |
| 9 | Supply chain & secrets | pass | no new deps; 0 secrets in diff; `pub outdated` clean of majors |
| 10 | Mutation | n/a for tier | — |

## Domain layers run (T3)
- Auth: no session → redirected to sign-in ✓; wrong PIN refused ✓; sign-out clears storage ✓
- RLS: cross-circle read refused ✓ (verified against dev project) / **blocked** (no project) — pick one
- Realtime: table in publication ✓; sub in build() disposes on unmount ✓; invalidate after upsert ✓
- Accessibility: semantics labels present ✓; error liveRegion ✓; 56px targets in Senior Mode ✓
- i18n: strings present es-MX + en-US ✓

## Adversarial self-attack (T3)
- Tried: double-tap confirm, unmount mid-await, expired session, wrong-circle id, `days_of_week` as num list, airplane mode mid-write.
- Found & fixed: <bug or "none">. New tests added: <list>.

## Honesty statement
- Anything unverified: <list or "none">.
- Blocked checks and why: <list or "none"> (e.g. RLS against real Supabase project).
- Confidence: <high | reduced — reason>.
```

---

## Rules for the numbers

- One command reproduces the headline (analyze + format + test --coverage). Put it at
  the top. If the human runs it and sees different numbers, that is a bug in the report.
- Accessibility numbers come from `meetsGuideline` matchers and the screen-reader pass,
  not from eyeballing.
- RLS/Realtime/push results that need the real Supabase project are `blocked` if you
  could not run them locally — say exactly what the human must verify.
- A green report with an **unapproved** SPEC must say confidence is reduced: the
  gauntlet proved conformance to a spec no human vouched for.
