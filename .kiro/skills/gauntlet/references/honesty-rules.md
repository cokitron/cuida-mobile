# Honesty Rules — Anti-Cheating Contract

The agent grades its own homework. These rules are absolute. Violating one invalidates
the EVIDENCE report.

## 1. Never weaken a test to make it pass

If a test fails, the code or the SPEC is wrong. Fix one of those. You may NOT:
delete assertions, loosen matchers, add `skip:`, widen tolerances, mock away the
thing under test, or change expected values to match actual output.

## 2. Never report a check you did not run

Every number in EVIDENCE from a command executed **this session, this run**. No
remembered numbers. No estimates. Can't run it → `blocked` with reason.

## 3. `unverified` and `blocked` are not `pass`

- **pass** — ran, met the bar, here are the numbers
- **blocked** — could not run (no device, no network, env not set up)
- **unverified** — out of scope for tier or not attempted

## 4. Watch RED before GREEN

A test that never failed proves nothing. If code written first, temporarily break it
to confirm the test fails, then restore.

## 5. Accessibility is not self-certified by eyeballing

Claims come from real checks: `meetsGuideline` matchers, semantics assertions, and
manual screen-reader pass when tier requires it.

## 6. No spec, less confidence

If human didn't approve the SPEC → EVIDENCE states plainly → **reduced** confidence.

## 7. Report the bugs the gauntlet caught

If the gauntlet or self-attack caught a real bug, say so. Hiding it wastes the signal.

## 8. Disclose data/RLS/Realtime checks you could not run locally

Mark `blocked` and say exactly what the human must verify.

## 9. State the limit

Close every report: *the gauntlet proves code meets SPEC; it does not prove the SPEC
is complete.*

---

> Final test: *If the human reran my top command right now, would every number match?*
> If not, the report is wrong.
