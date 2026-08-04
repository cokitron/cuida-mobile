---
# --- machine-readable: parsed by the approval gate. Do not reformat these keys. ---
status: approved          # register amendment (c01-3) approved by human 2026-08-03
approved_by: "human (verbal)"
approved_on: "2026-08-01"
risk_tier: T3                # auth + session persistence = T3 per steering (workflow.md)
feature_path: lib/features/auth
phase: "2"
---

# SPEC: Phase 2 — Welcome & sign-in (caretaker + senior entry)

> **Status:** APPROVED by human (verbal, this session) — 2026-08-01, with the
> acceptance-stream adjustment below (Human QA gate).

## What this is (one paragraph, plain language)

The first thing anyone sees when they open Cuida+. A warm, branded welcome offers two
clear ways in — one for caretakers, one for seniors — leading to an email-and-password
sign-in. A correct sign-in takes the person to their home and is remembered so they
don't sign in again next time; a wrong one fails with a single, safe message; no
connection offers a friendly retry. Everything is legible, large, screen-reader
operable, and available in Spanish first.

> **Risk tier note (changed from the earlier T2 draft):** this handles credentials,
> a persisted session, and **registration with PII (name, phone) + explicit
> consent** — our steering classifies that as **T3**. The gauntlet adds adversarial
> self-attack (expired/absent session, rapid double-submit, unmount mid-request)
> and a security review of the diff (no credentials/secrets/PII in logs; consent
> captured explicitly per MHMDA/CPRA-minded standard 08).

## Behavior contract (standard Gherkin — this is what the human approves)

> **Design revision (2026-08-01):** welcome screen aligned to Figma `welcome-hero`
> (node 43-6): hero image + brand + 3 value-prop cards + one primary CTA
> ("Comenzar mi plan") + one link ("Ya tengo cuenta"). The earlier two-role
> (caretaker/senior) split moves to a later role-selection screen; registration
> stays out of scope, so "Comenzar mi plan" is a stub until that phase.
>
> **Design revision (2026-08-01):** "Comenzar mi plan" now opens the plan-selection
> view, Figma `welcome-plans` (node 43-83): header with back action + "PLANES",
> two plan cards (Plan Básico outlined / Plan Familia featured), "Continuar sin
> plan" link. Plan *purchase/registration* stays out of scope — both "Seleccionar"
> actions and "Continuar sin plan" land on the registration stub (a later phase).
>
> **Design revision (2026-08-01):** role-selection view added before sign-in,
> Figma `role-selection` (node 46-4): "¿Quién eres?" with two role cards
> (Soy cuidador / Soy adulto mayor) + "¿Necesitas ayuda?" footer. The plans CTAs
> ("Seleccionar" ×2 + "Continuar sin plan") now lead here; each role card leads to
> the sign-in form (sign-up experience per role is a later phase). Help links to
> a stub.
>
> **UX revision (2026-08-01, human-approved flow):** the welcome flow is four
> screens, in order **Hero → Trust → Role → Plans** (s00-1 → s00-4):
> - **Trust** screen (Figma `s00-2-welcome-trust`, node 43-49) added between hero
>   and role: Cuida+ brand header (20px, clean — no "Confianza" pill), social-proof
>   stats card (+2,000 familias), critical 911 disclosure card, "Comenzar" CTA +
>   "Ya tengo cuenta" link.
> - Hero and Trust CTA text is **"Comenzar"** (neutral, not "Comenzar mi plan").
> - **Role before plans:** the caregiver card leads to plan selection; the senior
>   card **skips plans entirely** and leads to the invitation-code flow (a later
>   phase — currently the sign-in form).
> - Plans header matches the role screen: **arrow-only back circle + centered
>   "Cuida+" brand** (the "PLANES" eyebrow is gone). All plan CTAs lead to sign-in.
> - All four screens share the 402×874 canvas (no code impact).
>
> **Design revision (2026-08-01):** sign-in view follows Figma `c01-2-login-default`
> (and `c01-2-login-error` for the failure state): brand mark + "Iniciar sesión" +
> "Cuida+ · Cuidadores autorizados", Correo / Contraseña fields with visible labels
> and hints, "Mostrar"/"Ocultar" toggle (teal500), "¿Olvidaste tu contraseña?" →
> help stub (recovery later), "Entrar" pill, "¿No tienes cuenta? Regístrate" →
> register stub. **SPEC overrides design on the error banner:** the design shows
> "La contraseña es incorrecta…", which reveals the wrong field — the SPEC's
> uniform-failure rule (below) wins: the banner reads **"Correo o contraseña
> incorrectos"** (no field disclosure, no account enumeration). "Entrar" uses the
> 56dp senior floor (design 52). Backend is the `cuida-` REST API (human decision
> 2026-08-01 — SPEC's "no Supabase" note stands): `POST /v1/auth/login`,
> `/v1/auth/refresh` (rotating), `/v1/auth/logout`; tokens in secure storage only.
>
> **Design revision (2026-08-03, human):** registration view follows Figma
> `c01-3-register`: "Crear cuenta" header, fields Nombre completo / Correo
> electrónico / Contraseña ("Mostrar" toggle) / Teléfono (opcional), two required
> consent checkboxes (Términos y Condiciones, Aviso de Privacidad), the 911
> disclaimer ("Cuida+ no llama al 911 automáticamente…"), "Registrarme" pill,
> "¿Ya tienes cuenta? Inicia sesión" link. The caretaker welcome frame `c01-1` is
> **entirely optional (human, 2026-08-03) — not built**; registration is reached
> from the sign-in form. **The numbered `focus-indicator` circles (1–8) in the
> design are WCAG focus-order annotations, never rendered** — they map to
> `FocusTraversalOrder` 1→8 (nombre, correo, contraseña, teléfono, T&C,
> privacidad, Registrarme, link). "Registrarme" uses the 56dp senior floor
> (design 52). Consent checkboxes are required to submit; phone is optional.
> Registration endpoint assumed `POST /v1/auth/register` on the `cuida-` API —
> verified against the real server in the gauntlet (or marked `blocked` with the
> exact request recorded).
>
> **Design revision (2026-08-03, human — API contract):** the `cuida-` API
> requires a third waiver (`legal_waivers`: emergency escalation + location
> tracking, literal-true; verified in `apps/api/rest/routes/auth.ts`). The human
> approved adding a **third required consent box**: "Acepto el uso de mi
> ubicación y la activación de alertas de emergencia a mi círculo". Focus order
> becomes **1–9** (nombre, correo, contraseña, teléfono, T&C, privacidad,
> ubicación/emergencias, Registrarme, link). Consent gate = all three boxes;
> duplicate/offline banners unchanged. Registration is caretaker-only this phase
> (`role_type: 'caretaker'`, `caretaker_type: 'family'` until plans are wired —
> human-approved 2026-08-03).

```gherkin
Feature: Signing in to reach your care circle
  As a caretaker or senior opening Cuida+ for the first time,
  I want a clear, safe way to sign in,
  so that I reach my circle without confusion and stay signed in on my device.

  Background:
    Given the app has no one signed in yet

  Scenario: A warm welcome with the Cuida+ brand
    When the welcome screen appears
    Then the Cuida+ brand and tagline are shown on the warm cream background
    And three value cards explain how the app helps
    And a large primary action says "Comenzar"
    And a clear link says "Ya tengo cuenta"
    And every action is big enough to tap easily and reachable by a screen reader

  Scenario: Signing in starts from "Ya tengo cuenta"
    Given the welcome screen is showing
    When the person taps "Ya tengo cuenta"
    Then a sign-in form appears with a place for an email and a place for a password
    And each field shows a visible label and hint, not just faint placeholder text

  Scenario: The trust screen builds confidence and sets expectations
    Given the person tapped "Comenzar" on the welcome screen
    When the trust screen appears
    Then the Cuida+ brand is shown in the clean header
    And a social-proof card shows families who trust Cuida+
    And an important notice states that Cuida+ does not call 911 automatically
    And a large "Comenzar" action and a "Ya tengo cuenta" link are available
    And every action is big enough to tap and reachable by a screen reader

  Scenario: Choosing a role comes before choosing a plan
    Given the person tapped "Comenzar" on the trust screen
    When the role selection screen appears
    Then it shows a back action, the Cuida+ brand, and the title "¿Quién eres?"
    And it offers two large role cards: "Soy cuidador" and "Soy adulto mayor"
    And each card explains its profile and is announced by a screen reader
    And the caregiver card leads to plan selection
    And the senior card skips plans and leads to the sign-in form
    And a "¿Necesitas ayuda?" link is available

  Scenario: Choosing a plan happens before signing up (caregiver path)
    Given the person chose the caregiver role
    When the plan selection screen appears
    Then it shows an arrow-only back action and the Cuida+ brand
    And it offers two plans, each with a name, price, and feature list
    And the featured plan is visually recommended and has a teal "Seleccionar" action
    And a "Continuar sin plan" link lets the person skip
    And every plan action leads to the sign-in form
    And every action is large enough to tap and reachable by a screen reader

  Scenario: Correct details sign the person in and reach home
    Given the person's email and password are correct
    When they submit the sign-in form
    Then they arrive at a home screen that confirms who is signed in, by name and role
    And neither the password nor any sign-in secret is ever shown on screen

  Scenario: Being signed in is remembered across restarts
    Given the person signed in successfully earlier on this device
    When they close and reopen the app
    Then they go straight to their home screen without signing in again

  Scenario: Signing out returns to the welcome
    Given the person is signed in
    When they sign out
    Then they are returned to the welcome screen
    And reopening the app now asks them to sign in again

  Scenario: Wrong details fail with one safe message
    Given the email or the password is not correct
    When the person submits the sign-in form
    Then a single neutral message says the email or password is invalid
    And the message never reveals which of the two was wrong

  Scenario: No connection offers a retry without losing what was typed
    Given the app cannot reach the sign-in service
    When the person submits the sign-in form
    Then a friendly connection message appears in Spanish
    And a retry action tries again with the email and password still filled in

  Scenario: A screen-reader user can complete sign-in unaided
    Given the person uses a screen reader
    When they move through the welcome and sign-in screens
    Then every way in and every field is announced with its purpose
    And any error is announced aloud as soon as it appears, not just shown in red

  Scenario: Every word is available in Spanish and English
    Given the app supports Mexican Spanish and US English
    When any welcome or sign-in text is shown
    Then it reads correctly in both languages
    And Mexican Spanish is the default

  Scenario: Registration starts from the sign-in form
    Given the person is on the sign-in form
    When they tap "¿No tienes cuenta? Regístrate"
    Then a registration form appears with a place for full name, email, password, and phone
    And every field shows a visible label and hint, not just faint placeholder text
    And a "Registrarme" action and an "Inicia sesión" link are available

  Scenario: Registration is gated by explicit consent
    Given the registration form is showing
    When the person has not ticked both consent boxes
    Then submitting is refused and the person is told the terms and the privacy notice must be accepted
    And ticking both boxes is required — neither can be skipped

  Scenario: Required details are validated, phone is optional
    Given the registration form is showing
    When the person leaves name, email, or password empty, or the email is not an email
    Then the form explains what is missing or wrong
    And leaving the phone blank is always fine

  Scenario: Successful registration signs the person in
    Given every required detail is valid and both consent boxes are ticked
    When they tap "Registrarme"
    Then they arrive at home signed in, showing their name
    And neither the password nor any secret is ever shown on screen

  Scenario: A duplicate account fails safely
    Given an account already exists for the email being registered
    When the person submits the form
    Then a safe message says an account already exists for that email
    And no other information is disclosed

  Scenario: No connection during registration offers a retry with fields kept
    Given the app cannot reach the registration service
    When the person submits the form
    Then a friendly connection message appears in Spanish
    And a retry action tries again with every field still filled in

  Scenario: A screen-reader user can complete registration unaided
    Given the person uses a screen reader
    When they move through the registration form
    Then every field and both consent boxes are announced with their purpose
    And any error is announced aloud as soon as it appears
    And the focus moves in the numbered order of the design (1–8), never jumping

  Scenario: Registration copy exists in Spanish and English
    Given the app supports Mexican Spanish and US English
    When any registration text is shown
    Then it reads correctly in both languages, es-MX default
```

## Accessibility acceptance (every UI scenario)

- The two welcome paths and both sign-in fields carry spoken labels describing their
  purpose (e.g. "Entrar como cuidador", "Correo electrónico").
- The registration form follows the design's numbered focus order (1–9) via
  `FocusTraversalOrder`; the three consent checkboxes are announced as checkboxes
  with their labels; the 911 disclaimer is a visible notice.
- The invalid-credentials and no-connection messages are announced as a live region.
- Targets ≥ 56dp (senior-scale), text contrast ≥ 7:1, operable at 200% font + high
  contrast.
- The whole flow is completable with a screen reader alone (no drag, no unlabeled taps).

## Acceptance stream → Gherkin mapping (filled during RED)

| Gherkin Scenario | Acceptance test (file :: name) | Saw RED first | QA |
|------------------|-------------------------------|---------------|----|
| A warm welcome with the Cuida+ brand | `welcome_page_test.dart :: "shows brand, hero, value cards, two actions"` | [x] | [x] 2026-08-01 |
| Signing in starts from "Ya tengo cuenta" | `welcome_page_test.dart :: "Ya tengo cuenta leads to the sign-in form"` | [x] | [x] 2026-08-01 |
| The trust screen builds confidence | `trust_page_test.dart :: "shows brand, stats card, 911 notice, two actions"` | [x] | [x] 2026-08-01 |
| Choosing a role comes before choosing a plan | `role_page_test.dart :: "caregiver card leads to plan selection" + "senior card skips plans and leads to the sign-in form"` | [x] | [x] 2026-08-01 |
| Choosing a plan happens before signing up (caregiver path) | `plans_page_test.dart :: "shows arrow-back, brand, two plans, skip link"` | [x] | [x] 2026-08-01 |
| The sign-in form shows what to type | `signin_page_test.dart :: "fields have visible labels + hints"` | [x] | [ ] |
| Correct details sign the person in | `signin_flow_test.dart :: "valid login reaches home, hides secret"` | [x] | [ ] |
| Being signed in is remembered | `signin_flow_test.dart :: "seeded session skips sign-in on relaunch"` | [x] | [ ] |
| Signing out returns to welcome | `signin_flow_test.dart :: "sign-out clears session, returns to welcome"` | [x] | [ ] |
| Wrong details fail with one safe message | `signin_flow_test.dart :: "invalid creds show uniform live-region error"` | [x] | [ ] |
| No connection offers a retry | `signin_flow_test.dart :: "unreachable service keeps fields, offers retry"` | [x] | [ ] |
| Screen-reader user completes sign-in | `signin_a11y_test.dart :: "guideline matchers + semantics + liveRegion"` | [x] | [ ] |
| Every word in es-MX + en-US | `signin_l10n_test.dart :: "es-MX default, both locales translated"` | [x] | [ ] |
| Registration starts from the sign-in form | `register_page_test.dart :: "¿No tienes cuenta? Regístrate leads to the registration form"` | [x] | [ ] |
| Registration is gated by explicit consent | `register_page_test.dart :: "submit refused until both boxes ticked"` | [x] | [ ] |
| Required details validated, phone optional | `register_page_test.dart :: "empty/invalid fields explained, phone optional"` | [x] | [ ] |
| Successful registration signs the person in | `register_flow_test.dart :: "valid registration reaches home signed in, no secret on screen"` | [x] | [ ] |
| A duplicate account fails safely | `register_flow_test.dart :: "duplicate email shows safe already-exists message"` | [x] | [ ] |
| No connection offers retry, fields kept | `register_flow_test.dart :: "unreachable service keeps fields, offers retry"` | [x] | [ ] |
| Screen-reader user completes registration | `register_a11y_test.dart :: "guideline matchers + focus order 1–8 + liveRegion"` | [x] | [ ] |
| Registration copy in es-MX + en-US | `register_l10n_test.dart :: "es-MX default, both locales translated"` | [x] | [ ] |

> **API contract note (2026-08-03, verified against `cuida-` source):** the real
> `POST /v1/auth/register` requires `display_name`, `role_type`, `caretaker_type`
> (for caretakers) and `legal_waivers` (emergency escalation + data processing +
> location tracking, all literal `true`). The app sends the first three
> (caretaker-only registration, `family` tier until plans are wired) but **not**
> `legal_waivers` — the app's two consent boxes (T&C, privacy) don't cover
> location-tracking consent, which is a stop-and-ask (standard 08). Live
> integration is `blocked` at 422 until the human decides (EVIDENCE). Password
> min 8 enforced client-side to match the API (new key `registerPasswordTooShort`).

**Human QA gate (mandatory per view):** the acceptance stream is the human's QA
surface. Each rendered view **stops the pipeline** after GREEN+REFACTOR — the human
runs it (emulator/device, live API at `localhost:3000`), checks look, semantics,
both locales, and marks the `QA` column `approved` (date) or `blocked` (reason).
No view is done, no next view starts, until the human approves. Recorded in
EVIDENCE as `QA: approved` / `QA: blocked`.

Unit stream: session/token repository tests — secure-storage round-trip, refresh
rotation, and mapping of sign-in responses to typed `Result` failures (invalid,
network, server).

## Explicitly out of scope

Senior PIN and biometric unlock (a later phase); home screen content beyond
confirming identity; circles, medications, schedules; Realtime; Supabase (this app
does not use Supabase — it talks to the `cuida-` API); the **content** of the
Términos y Condiciones and Aviso de Privacidad pages (links lead to stubs this
phase — the legal text itself needs human/legal sign-off before release, per
stop-and-ask rules).

## Tools / dependencies to add (ponytail ladder)

- `http: ^1` — plain REST client for the `cuida-` API; `dio` is overkill (rung 5).
- `flutter_secure_storage: ^10.3` — stack-standard secure persistence of the session.
- `go_router: ^17.3` — stack-standard routing + the auth redirect guard.
- Nothing else (registration reuses all of the above).

## Data & privacy notes

- **No Supabase / no new tables** in this phase.
- **Registration collects PII:** full name, email, optional phone + explicit consent
  (T&C + Aviso de Privacidad, both required). PII never goes to logs or notification
  previews. Assumed `POST /v1/auth/register` on the `cuida-` API (verified live in the
  gauntlet or recorded `blocked`).
- **Session handling = T3.** The sign-in exchanges email+password for a short-lived
  bearer token plus a rotating refresh token against the real dev API
  (`http://localhost:3000`). Tokens live only in secure storage — never in logs, never
  on screen, never in error messages.
- **Uniform failure:** the invalid-credentials message must not disclose which field
  was wrong (no account enumeration).
- **Bilingual:** all copy in es-MX (default) + en-US via ARB files.
- **Live API:** the dev server is **up at `http://localhost:3000`** — the real-API
  integration check runs against it in the T3 gauntlet (not marked `blocked`). If the
  server is down at gauntlet time, that check is `blocked` with the exact request
  recorded; everything else uses a faked account service.

## Definition of done

- Every Scenario has an acceptance test that failed first (RED) then passed.
- **Every view human-QA'd and approved** (`QA: approved` in EVIDENCE) before the next
  view or phase starts.
- Accessibility gate green (semantics + guideline matchers + liveRegion on errors).
- T3 gauntlet green (adversarial self-attack + security review of the diff); any
  real-API check that can't run locally is disclosed as `blocked`, never `pass`.
- Strings in es-MX + en-US; es-MX default.
