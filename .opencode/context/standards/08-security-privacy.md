# 08 — Security & Privacy

Cuida+ handles health data and PII for a vulnerable population in Mexico. Security and
privacy are **gauntlet T3 concerns** by default. Assume a hostile network and a
vulnerable end user. HIPAA-minded: no PHI in logs.

## Auth model

- **Supabase Auth** with the **publishable** key (Lesson L17) — never a `service_role`
  key in the app binary.
- **Biometric + PIN** for sign-in (`local_auth`), zero cognitive load (WCAG 3.3.8). No
  CAPTCHA, no password memorization. Wrong PIN is refused with no hint about which
  field; sane lockout/fallback.
- **Secure storage** — tokens/PIN salt in `flutter_secure_storage`, never
  `SharedPreferences`. Sign-out clears secure storage **and** revokes the Supabase
  session.
- **Session-gated routing** — protected routes redirect unauthenticated users
  (`03-go-router.md`).
- **Senior Mode is per-circle** (L12) — a user can be coordinator in one circle and
  senior in another; never a global privilege toggle.

## Secrets

- No secret in git. Runtime config comes via `--dart-define` (`SUPABASE_URL`,
  `SUPABASE_ANON_KEY`) — see `main.dart` `String.fromEnvironment`. Firebase config
  files (`google-services.json`, `GoogleService-Info.plist`) are gitignored.
- The opencode MCP keys (Figma, Brave) live in the environment / `opencode.json`, not
  in app code. Scan every diff for accidental keys/tokens before committing.
- Never log or send a secret to analytics/crash reporting.

## Authorization (RLS is the real boundary)

Client checks are UX, not security. **RLS enforces access** (`04-supabase-rls-realtime.md`):
every table scoped via `get_user_circles()`, cross-circle access refused, DELETE
policies explicit, cross-RLS functions `SECURITY DEFINER STABLE`. Verify against the
real project; mark `blocked` what you can't run locally.

## PHI / privacy

- Health data (medication names, doses, conditions, notes) is **PHI**. Keep it out of
  logs, out of notification previews (send "Time for your medicine", not the drug
  name), and out of screen-reader announcements that leak in public (use the
  private-detail pattern in `05-accessibility.md`).
- Minimize what's fetched and displayed; respect the least-privilege principle.
- Mexican market: MHMDA/CPRA-style consent for data processing and any
  location/escalation features — capture consent explicitly; don't bypass it.

## Escalation & safety

- SOS / auto-escalation notifies the circle's configured contact chain. **No automatic
  911** without explicit human sign-off — it is a legal/safety policy decision, not an
  implementation detail. Stop and ask (`00-workflow.md`).

## Dependencies

- New packages need SPEC justification (ponytail ladder). Prefer maintained, pinned
  (`^`) packages; avoid typosquats. `flutter pub outdated` before shipping a dep bump.

## Verification

```bash
flutter analyze
flutter test        # auth-flow + gate widget tests; RLS unit-fakes
# real RLS/session behavior verified against the Supabase project (record or mark blocked)
```
