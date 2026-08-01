# SPEC template — the document the human approves

Copy this into `docs/specs/<feature>.spec.md` (or paste in chat) and fill it in
**before writing code**. Keep it in **domain language**. No widget class names, no
provider names, no route paths, no Supabase table/column names in the scenarios —
those are implementation and belong in the tests, not here.

Run it past the `spec-guardian` subagent for leakage before asking for approval.

---

```md
# SPEC: <short behavior name>

- **Risk tier:** T0 | T1 | T2 | T3   (see references/gauntlet.md)
- **Area touched:** e.g. medications, escalation, senior mode
- **Author:** agent + human co-author
- **Status:** DRAFT → AWAITING APPROVAL → APPROVED (human) / UNAPPROVED

## What this is (one paragraph, plain language)
Describe the behavior a caretaker or senior would observe on screen. Why it matters.

## Scenarios (domain language only)

### Scenario: <name>
- **Given** <a real-world situation>
- **When** <the caretaker/senior does something>
- **Then** <an observable outcome on screen>
- **And** <another observable outcome>

### Scenario: <edge / failure case>
- **Given** …
- **When** …
- **Then** …

> Include the unhappy paths: not allowed, not found, offline, already confirmed,
> session expired, wrong role, screen-reader user. These are where seniors get hurt.

## Accessibility acceptance (every UI scenario)
- Every new interactive element has a spoken label (what does the screen reader say?).
- Errors are announced, not just shown in red.
- Reachable and operable with screen reader + large font (200%) + high contrast.

## Explicitly out of scope
List behavior this change does NOT cover, so the gauntlet isn't blamed for it.

## Tools / dependencies to add (ponytail ladder)
- `<package>: ^<version>` — why it's needed, why nothing already in the repo/SDK does it.
- (none) — preferred default.

## Data & privacy notes
- New Supabase table/column? RLS policy + `get_user_circles()` scope described here.
- New PHI on screen or in a notification? How is it kept out of logs?
- Realtime needed? Which table joins the publication?
- Bilingual strings needed (es-MX + en-US)?

## Definition of done
- All scenarios have an acceptance (widget/integration) test that failed first (RED)
  then passed.
- Accessibility gate green (semantics + guideline matchers).
- Gauntlet for the stated tier is green (see EVIDENCE).
```

---

## Leakage examples (what the guardian strips)

| ❌ Implementation leak | ✅ Domain language |
|------------------------|--------------------|
| GIVEN `medicationsProvider` returns `[]` | GIVEN the senior has no medications scheduled today |
| WHEN `context.go('/confirm/$id')` | WHEN the caretaker opens the dose to confirm it |
| THEN insert a row in `medication_confirmations` | THEN the dose is recorded as taken |
| GIVEN `family_circle_members` has `is_senior = true` | GIVEN the person is a senior in this care circle |
| THEN `ref.invalidate(todaysMedsProvider)` | THEN today's medication list updates to show it taken |

The tests carry the implementation detail. The SPEC carries the meaning. Same
scenarios must be expressible against a different implementation without edits.
