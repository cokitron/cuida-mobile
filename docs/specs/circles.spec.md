---
# --- machine-readable: parsed by the approval gate. Do not reformat these keys. ---
status: draft
approved_by: ""
approved_on: ""
risk_tier: T2
feature_path: lib/features/circles
phase: "3"
---

# SPEC: Phase 3 — Circles Dashboard (caretaker hub + senior view)

> **Status:** DRAFT — awaiting human approval
>
> **What this is:** The circles feature is the hub of the post-login dashboard. Caretakers (primary caretakers) create and manage circles of one senior each; seniors view their assigned circle in read-only mode. Circle management includes invite codes for external caretakers — only the primary caretaker can issue invites. The screen supports six distinct states: a list of circles, an empty state when none exist, a loading skeleton while fetching, an error state with retry, a create-circle flow (4 steps), and an invite-flow for adding external caretakers.

---

## Behavior Contract (Gherkin — what the human approves)

### Scenario 1: Caretaker views circles list (default state)

**Given:** A caretaker is signed in and has 2 active circles ("Familia García" and "Vecinos de la Avenida")

**When:** The caretaker navigates to the Circles tab on the dashboard

**Then:**
- The page displays a horizontal scroll list of circle cards (or vertical grid on small screens)
- Each card shows: circle name, member count ("3 people"), senior's photo, and a "View" button
- The first card is highlighted (Figma: `5:436`, "screen-1-dashboard-list")
- Tapping a circle card navigates to the circle detail page
- The page is accessible: each card has a semantic label like "Circle: Familia García, 3 people"

---

### Scenario 2: Caretaker views circles with empty state

**Given:** A caretaker is signed in but has no circles yet

**When:** The caretaker navigates to the Circles tab

**Then:**
- The page displays an empty state illustration (Figma: `5:517`, "screen-2-dashboard-empty")
- Text reads: "No tienes círculos aún" (You don't have circles yet)
- A primary button "Crear mi primer círculo" (Create my first circle) is displayed
- Tapping the button opens the create-circle flow (see Scenario 5)
- Screen reader announces: "Empty state. You have no circles. Create my first circle button available."

---

### Scenario 3: Caretaker views circles while loading

**Given:** A caretaker has navigated to the Circles tab but the network request is still in flight

**When:** The page is fetching circles from the API

**Then:**
- Skeleton placeholder cards (3–5) are displayed with shimmer animation
- Each skeleton is 100% opaque light gray (Figma token: `fill_5c57facd`, #DCD3C7)
- "Cargando..." (Loading...) text appears above the skeletons
- No interaction is possible until loading completes or errors
- Screen reader announces: "Loading circles, please wait."

---

### Scenario 4: Caretaker views circles with error

**Given:** A caretaker is viewing the Circles tab but the API request fails (network error, server error, or permission denied)

**When:** The circles fetch fails

**Then:**
- An error card is displayed (Figma: `5:591`, "screen-4-dashboard-error")
- The error message is bilingual (es-MX primary): "Hubo un problema al cargar los círculos" + English fallback
- A "Reintentar" (Retry) button is prominently displayed
- Tapping Retry re-fetches the circles
- The error is also logged (no PHI in logs; log only error type and timestamp)
- Screen reader announces: "Error loading circles. Retry button available."

---

### Scenario 5: Caretaker creates a new circle (happy path)

**Given:** A caretaker is on the Circles tab (either list or empty state) and taps "Create circle"

**When:** The create-circle flow is opened

**Then:**

#### Step 1: Modal opens (title + step indicator)
- Modal header: "Crear un círculo" (Create a circle)
- Step indicator: "1 de 4" (1 of 4)
- A back/dismiss button (X icon) is present

#### Step 2: Basic info form
- Input field: "Nombre del círculo" (Circle name), required, max 50 chars
- Input field: "Descripción" (Description), optional, max 200 chars
- "Siguiente" (Next) button is disabled until name is filled
- Validation: name is trimmed and checked for length; error message appears if invalid

#### Step 3: Select senior (one per circle)
- Dropdown or list: "Selecciona a quién cuidarás" (Select who you'll care for)
- Shows list of seniors already in the system (populated from `/v1/users?role=senior`)
- Selected senior shows in a card with photo, name, and date of birth
- "Siguiente" (Next) button

#### Step 4: Add caretakers (optional)
- Multi-select UI: "¿Quién más cuidará?" (Who else will help care?)
- Toggles for family members, professional caretakers
- Populated from authenticated user's contacts (if available) or empty
- "Siguiente" (Next) button

#### Step 5: Invite code display (screen-7-create-circle-success per FE-HANDOFF-INVITES.md)
- Display: "Código de invitación" with the 6-char code (e.g., C7X9A2)
- Instructions: "Compártelo con otros cuidadores para que se unan a este círculo"
- Copy button with "Copiar código" label
- Secondary action: "Enviar invitación digital a [senior name]" (POST `/v1/circles/{id}/invites` for senior)
- Success copy: "Se envió una invitación digital a {senior name}. Vence en 72 horas."
- "Finalizar" (Finish) button

#### Submission:
- POST `/v1/circles` with { name, description, seniorId, primaryCaretakerId: auth.uid(), members: [...] }
- API returns `201` with embedded `invite` object containing the full 6-char `code` (shown ONCE)
- Code TTL: 72 hours; format: 6 chars from `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`
- On success: modal closes, new circle appears in list, Riverpod cache invalidated, code shown once
- On conflict (409, duplicate name): form shows inline error "Este nombre ya existe" (This name already exists)
- On failure (500): form shows error state; retry available
- `context.mounted` guard: after POST completes, check if widget is still mounted before setState

**Accessibility:**
- Form labels are semantic (`Semantics(label: "Circle name")`)
- Error messages are announced via `Semantics(liveRegion: true)`
- Keyboard navigation: Tab through fields, Enter to submit
- Invite code must be readable by screen reader
- Success message: "Se envió una invitación digital a {senior name}. Vence en 72 horas." (localized per `Accept-Language`)

**Backend reference:** `FE-HANDOFF-INVITES.md` §3.1, §3.4, §4, §7

---

### Scenario 5b: Senior redeems invite code

**Given:** A senior receives an invite code from the caretaker (via WhatsApp/SMS)

**When:** The senior enters the code in the invite redeem screen (`s01-2-invitation-code`)

**Then:**

#### Step 1: Enter code
- Input field: "Ingresa tu código de invitación" (6 chars, case-insensitive, auto-uppercase)
- Validation: accepts only alphabet `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`
- "Siguiente" button enabled when code is 6 chars

#### Step 2: Set password (if user-less invite)
- If the invite was created without user details (user-less): show password set screen
- Input: "Contraseña" (min 6 chars, max 128)
- Localized per `Accept-Language` header: "al menos 6 letras o números"
- Legal waivers must be accepted:
  - "Acepto la escalación de emergencia"
  - "Acepto el procesamiento de datos"
  - "Acepto el seguimiento de ubicación"
- "Listo, guardar" button

#### Step 3: Submit to backend
- POST `/v1/invites/redeem` with { code, password, display_name?, email?, phone?, legal_waivers? }
- API returns `200` with same shape as login: { user, access_token, refresh_token, session_id }
- App stores tokens, calls `GET /v1/auth/me` to confirm session
- User lands logged in to the dashboard

#### Error handling (RFC 7807):
- `401 invite-invalid`: Generic message "Código de invitación inválido o vencido" (no enumeration)
- `422 validation-failed`: Show field-specific errors (password too short, bad email)
- `429 rate-limited`: "Intenta nuevamente en breve" (rate-limited hot path)
- `409 senior-already-in-circle`: "Este adulto mayor ya tiene un círculo activo"

**Backend reference:** `FE-HANDOFF-INVITES.md` §3.4

---

### Scenario 6: Senior views their circle

**Given:** A senior is signed in and is a member of one or more circles

**When:** The senior navigates to the Circles tab

**Then:**
- The page displays their circle(s) in read-only view
- Each card shows: circle name, list of caretakers, and a "View details" button
- Senior cannot create or edit circles (no "Create" button)
- Tapping "View details" shows circle members, medications, and schedule (caretaker-controlled)

---

### Scenario 7: Caretaker taps a circle card and navigates to detail

**Given:** A caretaker is viewing the circles list and sees "Familia García"

**When:** The caretaker taps the "Familia García" card

**Then:**
- The app navigates to `/dashboard/circles/familia-garcia-{id}` (go_router)
- A circle detail page loads (out of scope for this SPEC, but must handle)
- Riverpod: `circlesProvider.select((circles) => circles.firstWhere(...))` fetches the single circle
- Page shows: circle info, member list, medications tab, schedules tab, status/SOS tab

---

### Scenario 8: Caretaker dismisses create-circle modal without saving

**Given:** A caretaker has opened the create-circle modal and filled in some fields

**When:** The caretaker taps the back or dismiss (X) button

**Then:**
- The modal closes immediately (no confirm dialog — small form, not a lot of work lost)
- The circles list remains unchanged
- No API call is made

---

### Scenario 9: Caretaker views circles while offline

**Given:** A caretaker has previously viewed circles (cached) and the device loses network connectivity

**When:** The caretaker is on the Circles tab with a cached list visible

**Then:**
- The list remains visible (cached data)
- An "Offline" banner appears at the bottom (gray background, "Sin conexión")
- When the device reconnects, the page automatically refreshes
- Riverpod's `select` with dependency on connectivity provider handles the retry

---

### Scenario 10: Caretaker invites a member from circle detail

**Given:** A caretaker is viewing a circle detail screen and taps "Invitar miembro" (+)

**When:** The invite modal opens

**Then:**

#### Step 1: Invite form
- Input: "Nombre" (display_name), optional
- Input: "Correo electrónico", optional
- Input: "Teléfono", optional
- Role selector: "Cuidador" (default) or "Cuidador principal"
- "Enviar invitación" button

#### Step 2: Submit
- POST `/v1/circles/{id}/invites` with { role, display_name?, email?, phone? }
- API returns `201` with embedded `invite` object containing full 6-char `code`
- Show success: "Comparte este código con {display_name}. Vence en 72 horas."
- Code shown ONCE; cannot be retrieved again

#### Error handling:
- `409 senior-already-in-circle`: If role is "senior" and circle already has one
- `403 not-primary-caretaker`: If non-primary caretaker attempts invite
- `422 validation-failed`: Email/phone format errors

**Backend reference:** `FE-HANDOFF-INVITES.md` §3.1, §7 (roles table)

---

### Scenario 11: Caretaker revokes an invite

**Given:** A caretaker sees a pending invite in the circle's invite list

**When:** The caretaker taps "Revocar" on that invite

**Then:**
- DELETE `/v1/circles/{id}/invites/{invite_id}`
- API returns `200` with invite object (status now "revoked")
- Invite list updates; revoked code shows as "Revocado"
- A revoked code redeems as `401 invite-invalid`

**Backend reference:** `FE-HANDOFF-INVITES.md` §3.3

---

### Scenario 12: Caretaker views pending invites list

**Given:** A caretaker is on the circle detail screen

**When:** The caretaker views the pending invites list

**Then:**
- GET `/v1/circles/{id}/invites` returns list of invites
- Each invite shows: masked code (C7·X9·A2), role, status ("pending"/"revoked"/"expired"), expires_at
- NO raw `code` field exposed (security)
- Tapping an invite shows details (if pending): "Revocar" button

**Backend reference:** `FE-HANDOFF-INVITES.md` §3.2

---

## Design Reference (Figma)

| State | Node ID | Frame Name | Notes |
|-------|---------|-----------|-------|
| List | 5:436 | screen-1-dashboard-list | Horizontal scroll, 3+ circle cards |
| Empty | 5:517 | screen-2-dashboard-empty | Illustration + "Create first circle" CTA |
| Loading | 5:555 | screen-3-dashboard-loading | Skeleton cards with shimmer |
| Error | 5:591 | screen-4-dashboard-error | Error message + Retry button |
| Create flow | 5:618–5:673 | screen-5-create-circle* | 4-step modal wizard |
| Invite code | TO BE ADDED | screen-6-invite-code | Invite code display (5th step) |
| Senior redeem | s01-2, s01-3 | invitation-code, set-password | Code entry + password set |
| Login | s01-4 | login | Phone/email + password |
| Success | screen-7 | create-circle-success | "Se envió invitación digital..." |

**Backend flow:** `FE-HANDOFF-INVITES.md` defines the exact endpoint mapping and error vocabulary.

---

## Acceptance Test Checklist

**Rendering:**
- [ ] List state: circle cards render with correct data (name, member count, photo)
- [ ] Empty state: "Create first circle" button is visible and tappable
- [ ] Loading state: skeleton cards appear with shimmer; page is non-interactive
- [ ] Error state: error message and Retry button are displayed

**Interaction:**
- [ ] Tapping a circle card navigates to `/dashboard/circles/{id}`
- [ ] "Create circle" button opens modal
- [ ] Modal form validation: Next button disabled until name is filled
- [ ] Creating a circle: POST succeeds, cache invalidates, new circle appears in list
- [ ] Dismissing modal: no data saved, list unchanged

**Accessibility:**
- [ ] Each circle card has a semantic label (e.g., "Circle: Familia García, 3 people")
- [ ] Form fields are labeled (`Semantics(label: ...)`)
- [ ] Error messages are announced via `liveRegion: true`
- [ ] Focus outline is visible (44px minimum target size + 3px outline)
- [ ] Screen reader navigation: all interactive elements are reachable via Tab

**Edge Cases:**
- [ ] API returns empty list → empty state displays correctly
- [ ] API returns 401 (unauthorized) → user is redirected to sign-in
- [ ] API returns 403 (permission denied) → error message "You don't have access"
- [ ] API returns 500 (server error) → error message "Something went wrong" + retry
- [ ] Network timeout → error state after 10s
- [ ] User creates circle with name that already exists (409 conflict) → form shows inline error
- [ ] User creates circle while offline → mutation is queued; retried when online

**Offline:**
- [ ] Cached circles list is visible when offline
- [ ] "Offline" banner is displayed
- [ ] Refresh happens automatically when connection restored

---

## Risk Tier Justification

**T2** (not T3):
- No PHI directly handled in this screen (circle name, member count are not health data)
- No authentication/session mechanics (handled upstream in auth feature)
- No RLS-critical permission logic (backend enforces; Flutter only consumes permitted circles)
- Network and local errors are recoverable

**But monitored:**
- Each circle contains senior's info; ensure circle data is never logged in plain text
- Mutations (create circle) will be reviewed by security-auditor in gauntlet

---

## Honesty Rules

- Tests must be RED first before implementation (no weakening to make pass)
- Semantics labels are not optional; every interactive element has one
- Network errors are always caught; never let exceptions bubble to UI
- Cached offline data must be marked as stale ("Offline" banner)
- `context.mounted` is checked after every `await`

---

## Implementation Notes

### Datasource
```dart
abstract class CirclesApiDatasource {
  Future<List<CircleModel>> getCircles();
  Future<CircleModel> createCircle(CreateCircleRequest req);
  // ... other methods
}
```

### Repository
```dart
class CirclesRepositoryImpl implements CirclesRepository {
  Future<Result<List<Circle>>> getCircles() => ...
  Future<Result<Circle>> createCircle(CreateCircleRequest req) => ...
}
```

### Riverpod Provider
```dart
final circlesProvider = FutureProvider<List<Circle>>((ref) => 
  ref.watch(circlesRepositoryProvider).getCircles()
);

// For create flow
final createCircleProvider = FutureProvider.family<Circle, CreateCircleRequest>((ref, req) =>
  ref.watch(circlesRepositoryProvider).createCircle(req)
);
```

### Page Structure
```dart
class CirclesPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final circlesAsync = ref.watch(circlesProvider);
    
    return circlesAsync.when(
      loading: () => const CirclesLoading(), // skeleton state
      error: (err, st) => CirclesError(error: err, onRetry: () => ref.invalidate(circlesProvider)),
      data: (circles) => CirclesList(circles: circles, onCreateTap: () => showCreateModal(...)),
    );
  }
}
```

### Create Circle Modal
```dart
class CreateCircleModal extends ConsumerStatefulWidget {
  // 5-step form
  // Step 1: name + description
  // Step 2: select senior (one per circle)
  // Step 3: select caretakers (optional)
  // Step 4: invite external caretakers (generated invite code)
  // Step 5: confirm + POST
  // Backend: FE-HANDOFF-INVITES.md §3.1, §3.4, §4, §7
}
```

### Senior Invite Redeem Screen
```dart
class InviteRedeemScreen extends ConsumerWidget {
  // s01-2 + s01-3 (code entry + password)
  // POST /v1/invites/redeem
  // Backend: FE-HANDOFF-INVITES.md §3.4
}
```

---

## Localization (i18n)

All strings must be added to `lib/l10n/app_{es,en}.arb`:

**Spanish (es-MX, primary):**
```json
{
  "circles_title": "Mis Círculos",
  "circles_empty": "No tienes círculos aún",
  "circles_create_first": "Crear mi primer círculo",
  "circles_loading": "Cargando...",
  "circles_error": "Hubo un problema al cargar los círculos",
  "circles_retry": "Reintentar",
  "circles_create_modal_title": "Crear un círculo",
  "circles_create_step": "1 de 5",
  "circles_name_label": "Nombre del círculo",
  "circles_name_error": "El nombre es obligatorio (máx. 50 caracteres)",
  "circles_description_label": "Descripción",
  "circles_select_senior": "Selecciona a quién cuidarás",
  "circles_add_caretakers": "¿Quién más cuidará?",
  "circles_invite_code_label": "Código de invitación",
  "circles_invite_code_instructions": "Compártelo con otros cuidadores para que se unan a este círculo",
  "circles_copy_code": "Copiar código",
  "circles_finish": "Finalizar",
  "circles_create_button": "Crear círculo",
  "circles_conflict_error": "Este nombre ya existe",
  "circles_offline": "Sin conexión"
}
```

**English (en-US, secondary):**
```json
{
  "circles_title": "My Circles",
  "circles_empty": "You don't have any circles yet",
  "circles_create_first": "Create my first circle",
  "circles_loading": "Loading...",
  "circles_error": "There was a problem loading circles",
  "circles_retry": "Retry",
  "circles_create_modal_title": "Create a circle",
  "circles_create_step": "1 of 5",
  "circles_name_label": "Circle name",
  "circles_name_error": "Name is required (max 50 characters)",
  "circles_description_label": "Description",
  "circles_select_senior": "Select who you'll care for",
  "circles_add_caretakers": "Who else will help care?",
  "circles_invite_code_label": "Invite code",
  "circles_invite_code_instructions": "Share this with other caretakers to join this circle",
  "circles_copy_code": "Copy code",
  "circles_finish": "Finish",
  "circles_create_button": "Create circle",
  "circles_conflict_error": "This name already exists",
  "circles_offline": "Offline"
}
```

---

## Questions for Human Approval (RESOLVED — confirmed in discussion 2026-08-13)

1. **Circle creation:** ✅ One senior per circle (confirmed)
2. **Member invites:** ✅ Invite codes for external caretakers (only primary caretaker can issue)
3. **Senior visibility:** ✅ Senior is view-only (cannot create or edit)
4. **Offline create:** ❓ Out of scope for MVP — online only; queuing is Phase 4

---

## Approval Signature

**Status:** DRAFT — awaiting human review

**Next step:** Human reads this SPEC, verifies it matches Figma and the use case, then sets:
```yaml
status: approved
approved_by: "Human Name"
approved_on: "YYYY-MM-DD"
```

Once approved, the build agent will write acceptance tests (RED), then implement (GREEN), then refactor & gauntlet.
