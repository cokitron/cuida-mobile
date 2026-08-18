---
# Handoff for Kiro CLI — Circles Feature (Phase 3)
**Date:** 2026-08-13
**Context:** Updated SPEC to reflect confirmed requirements from human discussion + FE-HANDOFF-INVITES.md

---

## Confirmed Requirements (2026-08-13 discussion)

| Question | Answer |
|----------|--------|
| One senior per circle? | ✅ YES — confirmed |
| Invite codes for external caretakers? | ✅ YES — only primary caretaker can issue |
| Senior can edit circle? | ✅ NO — senior is view-only |
| Offline circle creation? | ❓ OUT OF SCOPE (Phase 4) |

---

## API Reference (FE-HANDOFF-INVITES.md)

The backend defines the invite system behavior. Key points:

### Core Endpoints
| Endpoint | Method | Auth | Purpose |
|----------|--------|------|---------|
| `/v1/circles` | POST | ✅ | Create circle (returns invite.code once) |
| `/v1/circles/{id}/invites` | POST | ✅ | Invite member (primary caretaker only) |
| `/v1/circles/{id}/invites` | GET | ✅ | List pending invites (masked codes) |
| `/v1/circles/{id}/invites/{invite_id}` | DELETE | ✅ | Revoke invite |
| `/v1/invites/redeem` | POST | ❌ | Senior redeems code (public, rate-limited) |
| `/v1/auth/login` | POST | ❌ | Login with phone or email |

### Code Rules
- **Format:** 6 chars from `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (no 0/O/1/I)
- **TTL:** 72 hours
- **Shown ONCE:** Only in the `201` response — never re-fetch
- **Rate limiting:** Redeem is the hot path (throttled)

### Error Vocabulary (RFC 7807)
All invalid-code cases return `401 invite-invalid` with generic message — **no enumeration**.

---

## SPEC Updates Made

1. **Overview:** Updated to reflect invite code flow with senior redeem
2. **Scenario 5:** 5-step create flow with invite code display (screen-7-create-circle-success)
3. **Scenario 5b:** Added senior redeem flow (code entry + password set)
4. **Scenario 10-12:** Added circle detail invite management (invite, revoke, list)
5. **Figma Reference:** Added senior redeem (s01-2, s01-3), login (s01-4), success (screen-7)
6. **Backend reference:** Added `FE-HANDOFF-INVITES.md` section references throughout
7. **Implementation Notes:** Added senior redeem screen note

---

## Next Steps (Workflow per `.kiro/steering/workflow.md`)

```
SPEC (this file) → RED → GREEN → REFACTOR → [HUMAN QA] → GAUNTLET → EVIDENCE
```

1. **Human QA approval** required before proceeding
2. Once approved, **build agent** will:
   - Write acceptance tests (RED first)
   - Implement (GREEN)
   - Refactor
   - Run gauntlet (complexity, coverage, a11y, real exec, supply chain)
   - Produce EVIDENCE report

---

## Risk Tier

**T2** (not T3):
- No PHI directly handled in this screen (circle name, member count are not health data)
- No authentication/session mechanics (handled upstream in auth feature)
- No RLS-critical permission logic (backend enforces; Flutter only consumes permitted circles)
- Network and local errors are recoverable

**But monitored:**
- Each circle contains senior's info; ensure circle data is never logged in plain text
- Mutations (create circle, invite) will be reviewed by security-auditor in gauntlet
- `invites/redeem` is public + rate-limited (security review recommended)

---

## Files Changed

| File | Change |
|------|--------|
| `docs/specs/circles.spec.md` | Updated SPEC with invite flow, senior redeem, invite management |
| `docs/specs/circles-handoff.md` | Created initial handoff (retained for context) |
| `docs/specs/circles-handoff.md` | Updated with FE-HANDOFF-INVITES.md references |

---

## What This Handoff Is For

- **After restart:** This file explains what was updated and why
- **Build agent:** Contains the latest SPEC with confirmed requirements + API references
- **Human reviewer:** Clear summary of requirements and what needs approval
- **Backend alignment:** `FE-HANDOFF-INVITES.md` defines exact endpoints/error shapes
