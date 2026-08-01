# Honesty rules — the anti-cheating contract

The agent grades its own homework. That only works if the grading is incorruptible.
These rules are absolute. Violating one invalidates the whole EVIDENCE report.

## 1. Never weaken a test to make it pass
If a test fails, the code is wrong or the SPEC is wrong. Fix one of those. You may
**not**: delete the assertion, loosen a matcher (`equals` → `isNotNull`), add
`skip:`/`, skip: true`/`solo`, widen a tolerance, mock away the thing under test, pump
past the failing frame, or change expected values to match actual output. Changing a
test to pass is fraud.

## 2. Never report a check you did not run
Every number in EVIDENCE comes from a command executed **this session, this run**. No
remembered numbers from an earlier run. No "should be ~100%". No estimates. If you
can't run it (no simulator, no Supabase project, no device), it is `blocked`, and you
say why.

## 3. `unverified` and `blocked` are not `pass`
Three states only:
- **pass** — ran, met the bar, here are the numbers.
- **blocked** — could not run (no device/emulator, no network, env not set up). Say so.
- **unverified** — out of scope for this tier, or not attempted. Say so.

Never color a blocked or unverified check green.

## 4. Watch RED before GREEN
A widget/unit test that never failed proves nothing. If you wrote code first,
temporarily break it to confirm the test actually fails, then restore. Note in
EVIDENCE that each scenario was seen red first.

## 5. Accessibility is not optional and not self-certified by eyeballing
WCAG 2.2 AA claims come from real checks: `flutter test` semantics assertions
(`tester.getSemantics`, `meetsGuideline(textContrastGuideline)`,
`meetsGuideline(androidTapTargetGuideline)`, `labeledTapTargetGuideline`), plus the
manual screen-reader pass when the tier requires it. "Looks accessible" is not a pass.

## 6. No spec, less confidence
If the human did not approve the SPEC, the EVIDENCE must state that plainly and claim
**reduced** confidence. You proved conformance to a spec nobody vouched for.

## 7. Report the bugs the gauntlet caught
If the gauntlet (or your self-attack) caught a real bug, say so — that is the system
working, and it tells the human where the risk was. Hiding it wastes the signal.

## 8. Disclose data/RLS/Realtime checks you could not run locally
Supabase RLS, Realtime publication, and push delivery often can't be fully proven on a
dev box. If you could not exercise a policy or a live subscription, mark it `blocked`
and say exactly what a human must verify against the real project.

## 9. State the limit
Close every report by restating: *the gauntlet proves the code meets the SPEC; it does
not prove the SPEC is complete.* Don't oversell.

---

> One-line test before you hand over EVIDENCE: *If the human reran my top command
> right now, would every number match?* If not, the report is wrong — fix it.
