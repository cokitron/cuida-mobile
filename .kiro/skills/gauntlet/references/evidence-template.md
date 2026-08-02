# EVIDENCE Template

Produce after the gauntlet from **one final fresh run**. Save as
`docs/evidence/<feature>.evidence.md`.

---

```md
# EVIDENCE: <feature name>

- **SPEC:** docs/specs/<feature>.spec.md — **APPROVED** / UNAPPROVED
- **Risk tier:** T_
- **Commit / branch:** <sha or branch>
- **Rerun everything:** `flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage`
- **Date of run:** <ISO timestamp>

## Scenario coverage (acceptance stream)
| SPEC scenario | Test | First saw RED | Now |
|---------------|------|---------------|-----|
| <scenario> | <test file: "test name"> | ✓ | pass |

## Gauntlet results
| # | Check | Result | Numbers |
|---|-------|--------|---------|
| 1 | Full suite | pass | X passed, 0 failed, 0 skipped |
| 2 | Analyze | pass | 0 issues |
| 3 | Format | pass | 0 files changed |
| 4 | Complexity/size | pass | max method N lines, max nesting N |
| 5 | Changed-line coverage | pass | X% of Y changed lines |
| 6 | Accessibility | pass | textContrast + tapTarget + labeledTapTarget |
| 7 | Property-based | pass/n/a | N runs, 0 counterexamples |
| 8 | Real execution | pass | device/emulator + states verified |
| 9 | Supply chain | pass | no new deps; 0 secrets in diff |
| 10 | Mutation | n/a for tier | — |

## Domain layers run (if T3)
- Auth: <findings>
- RLS: <verified/blocked>
- Realtime: <findings>
- Accessibility: <findings>
- i18n: <findings>

## Adversarial self-attack (T3)
- Tried: <list of attacks>
- Found & fixed: <bugs or "none">. New tests: <list>.

## Honesty statement
- Unverified: <list or "none">
- Blocked checks: <list or "none">
- Confidence: high | reduced — <reason>
```

---

## Rules for Numbers

- One command reproduces the headline. If the human reruns and sees different numbers,
  the report is wrong.
- Accessibility from matchers/semantics, not eyeballing.
- RLS/Realtime/push that need the real project: `blocked` if not run locally.
- Green report + unapproved SPEC = reduced confidence.
