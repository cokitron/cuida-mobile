# Standards Quick Reference

Compressed essentials. Full detail in `.kiro/skills/gauntlet/references/standards/`.

## Architecture (01)

- Feature code: `lib/features/<f>/{data,domain,presentation}`
- Only datasources touch `Supabase.instance`
- Entities carry computed logic (L11) — not providers
- `Result<T>` sealed class at data/domain boundaries
- Repositories abstract the data layer; providers consume repos

## Riverpod (02)

- `FutureProvider.family` for reads, `AsyncNotifier` for mutations
- `ref.invalidate()` after writes (never `ref.refresh`) — L6
- Realtime: `StreamProvider` → `ref.invalidate(dataProvider)` in callback — L4
- Senior Mode = per-circle flag (L12), not global
- `context.mounted` guard after every await — L8

## go_router (03)

- All routes in one centralized config (`app_router.dart`)
- Auth guard via `redirect` — unauthenticated → sign-in
- No ad-hoc `Navigator.push`; type params
- Two shells: coordinator (tabs) vs senior (3 big buttons)

## Supabase RLS & Realtime (04)

- Publishable key only (L17); never service_role in app
- `.map((e) => ...)` on rows, never `.cast<T>()` — L5
- ISO weekday 1..7 (Mon=1, Sun=7) — L7
- RLS: every table has policy via `get_user_circles()`
- INSERT+SELECT chains: `OR created_by = auth.uid()` fallback — L3
- DELETE policy explicit if app deletes — L14
- `profiles` JOINs: circle-scoped SELECT policy — L20
- Realtime: `ALTER PUBLICATION supabase_realtime ADD TABLE` — L1/L18
- Never `private: true` — L2; never UUID `PostgresChangeFilter` — L19
- `upsert` for idempotent writes — L9

## Accessibility (05)

- 7:1 text contrast (exceeds AA); 20pt min body (24pt senior)
- Targets: 44px + 8dp (56px + 12dp senior)
- Biometric + PIN, zero cognitive load (3.3.8)
- Focus: 3px outline, never obscured; zero drag interactions
- `Semantics(label:, button:/image:)` on every interactive widget
- `liveRegion: true` on errors/status
- Health data: private-detail pattern (don't read aloud in public)
- Test: `meetsGuideline(textContrastGuideline)` + `tapTarget` + `labeledTapTarget`

## Testing (06)

- Acceptance: pump screen in ProviderScope, assert Semantics + observable state
- Unit: repo/entity/helpers with mocktail fakes
- Coverage: changed-line % matters more than global
- Property-based (T3): seeded loops, table of edge cases
- `flutter analyze` is the #1 correctness gate
- Pump `CuidaApp` → wrap in `ProviderScope` (it's a ConsumerWidget)
- Below-fold tap misses → `tester.ensureVisible` first (800×600 surface)
- Assert labels via `find.bySemanticsLabel(...)`, never `getSemantics(child)` —
  label lives on the Semantics ancestor

## i18n (07)

- `es-MX` source of truth; `en-US` secondary
- ARB files in `lib/l10n/`; `flutter_localizations` + `gen-l10n`
- No string literals in widgets — always `AppLocalizations.of(context)`
- Semantics labels localized too

## Security & Privacy (08)

- Auth: Supabase Auth + biometric + PIN; publishable key only
- Secrets via `--dart-define` (never committed)
- Session-gated routing; sign-out clears secure storage
- PHI out of logs, notifications, public screen-reader announcements
- No automatic 911 without human sign-off

## Figma → Flutter (09)

- Figma = look; SPEC = behavior; contradiction → revise SPEC first (revision note)
- Map to existing tokens first; screen-only styles = private consts in the page
- Material outlined icons over SVGs (Figma exports can have `viewBox="NaN"`)
- Hero images: `get_image_fills` URL → assets/images + `Semantics(image:, label:)`
- Human QA checks the rendered view against the Figma node
