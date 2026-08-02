---
name: flutter-standards
description: >-
  Full Cuida+ Flutter engineering standards — architecture, Riverpod, go_router,
  Supabase RLS/Realtime, accessibility (WCAG 2.2 AA+), testing, i18n, and security.
  Use when implementing features, reviewing architecture decisions, or checking
  conformance to the target patterns.
---

# Cuida+ Flutter Standards (Full Reference)

These are the enterprise-grade target patterns. Existing code is a starting reference,
not the gold standard. When code and a standard disagree, the **standard wins**.

## 01 — Architecture (Clean Architecture + Result)

### Layout
```
lib/
  main.dart            # Firebase + Supabase.initialize(publishableKey) + ProviderScope
  app.dart             # MaterialApp.router: theme + highContrastTheme + senior mode
  core/{theme,router,network,error,di,accessibility,widgets,utils,notifications}
  features/<feature>/
    data/{datasources,models,repositories}
    domain/{entities,repositories,usecases}
    presentation/{pages,providers,widgets}
```

### Rules
- `presentation → domain ← data` — never import data from presentation
- Only datasources touch `Supabase.instance`
- Widgets/providers talk to repository interfaces (resolved via DI in `core/di`)
- `Result<T>` at data/domain boundaries:
  ```dart
  sealed class Result<T> { const Result(); }
  final class Ok<T> extends Result<T> { const Ok(this.value); final T value; }
  final class Err<T> extends Result<T> { const Err(this.failure); final Failure failure; }
  ```
- Entities carry computed logic (L11): `isLowStock`, `isMissed`, etc. live on entity
- New deps need SPEC justification (ponytail ladder)
- Bootstrap: `main.dart` inits Firebase + Supabase (publishableKey via
  `String.fromEnvironment`), wraps in `ProviderScope`

## 02 — State (Riverpod ^3.3)

- `FutureProvider.family` for async reads keyed by id
- `StreamProvider.family` for Realtime subscriptions
- `AsyncNotifier` for mutations (calls repo → invalidates read providers)
- `ref.invalidate()` after writes, **never `ref.refresh()`** (L6)
- Realtime pattern:
  ```dart
  final xRealtimeProvider = StreamProvider.family<void, String>((ref, circleId) {
    final channel = Supabase.instance.client
        .channel('x:$circleId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public', table: 'x',
          callback: (_) => ref.invalidate(xDataProvider(circleId)),
        )..subscribe();
    ref.onDispose(() => Supabase.instance.client.removeChannel(channel));
    return const Stream.empty();
  });
  ```
- Watch in `build()` → auto-disposes on unmount (L4)
- Senior Mode = per-circle member flag (L12), not global
- `context.mounted` guard after every await before using context (L8)
- Business logic on entities (L11), not providers

## 03 — Navigation (go_router ^17.3)

- All routes in one centralized config (`core/router/app_router.dart`)
- Auth guard via `redirect` — unauthenticated → sign-in, authenticated on auth → home
- Two shells: coordinator (bottom tabs + drawer) vs senior (3 large buttons)
- Type path params; avoid `extra` for whole objects
- No ad-hoc `Navigator.push` bypassing the router
- Focus order follows visual reading order; no navigation on focus alone (3.2.1)

## 04 — Supabase RLS & Realtime

- **Publishable key** only (L17); `String.fromEnvironment('SUPABASE_ANON_KEY')`
- `.map((e) => ...)` on rows, **never `.cast<T>()`** (L5)
- ISO weekday `1..7` (Mon=1, Sun=7) — matches `DateTime.weekday` (L7)
- RLS: every table → enable RLS → policy via `get_user_circles()`
- `get_user_circles()` is `SECURITY DEFINER STABLE` (L13)
- INSERT+SELECT chains: `OR created_by = auth.uid()` fallback (L3)
- DELETE policy explicit if app deletes (L14)
- `profiles` JOINs: circle-scoped SELECT policy (L20); fallback to email prefix (L21)
- Realtime: `ALTER PUBLICATION supabase_realtime ADD TABLE public.<table>` (L1/L18)
- **Never** `private: true` (L2); **never** UUID `PostgresChangeFilter` (L19)
- `upsert` for idempotent writes (L9); `DELETE` for undo (L10)
- "It doesn't show" → check DB first: row exists? RLS blocking? publication? cache stale? (L16)

## 05 — Accessibility (WCAG 2.2 AA+ — the big one)

### Elevated Standard
| Metric | WCAG AA min | Cuida+ standard |
|--------|-------------|-----------------|
| Text contrast | 4.5:1 | **7:1** |
| Body text | — | **20pt/w500** (senior: 24pt/w600) |
| Touch targets | 24×24 | **44×44 + 8dp** (senior: 56×56 + 12dp) |
| Authentication | no cognitive test | **biometric + PIN only** |
| Focus indicator | not hidden | **3px outline, high-contrast** |
| Dragging | single-pointer alt | **zero drag interactions** |

### Required Patterns
```dart
// Interactive widget — always labeled
Semantics(label: 'Confirm medication taken', button: true, child: MyButton(...));

// Image alt / decorative exclusion
Semantics(label: 'Photo of Lisinopril 10mg', image: true, child: Image.network(url));
ExcludeSemantics(child: DecorativeGradient());

// Error announcements
Semantics(liveRegion: true, child: Text('Error: medication not found'));

// Health data privacy (don't read aloud in public)
Semantics(
  label: 'Medication details', hint: 'Double tap to hear privately',
  excludeSemantics: true,
  child: MedicationCard(...),
);
```

### Testing Protocol (automated — every PR)
```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(textContrastGuideline));
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
handle.dispose();
```
Plus: explicit semantics label assertions, liveRegion on errors, focus-order tests.

Manual (T3 UI): TalkBack, VoiceOver, font scale 200%, high contrast, Switch Control.

## 06 — Testing

### Layout
```
test/features/<feature>/{repository,entity,provider,screen}_test.dart
integration_test/<flow>_test.dart
```

### Rules
- Acceptance: pump screen in `ProviderScope(overrides:[...])` + `MaterialApp.router`
- Unit: fake repos/datasources with `mocktail`; test `Result` mapping + entity getters
- Changed-line coverage matters more than global %
- Accessibility assertions in every screen test
- Property-based (T3): seeded `Random` + edge-case table; report runs/counterexamples
- Integration (T3): real device flows (`integration_test`)

## 07 — i18n

- `es-MX` source of truth; `en-US` secondary
- ARB files in `lib/l10n/` (`app_es.arb` template, `app_en.arb`)
- `flutter_localizations` + `gen-l10n`; wire `localizationsDelegates` on `MaterialApp`
- No string literals in widgets: `AppLocalizations.of(context)!.key`
- Semantics labels localized too
- Plurals/dates through ICU messages / `intl`

## 08 — Security & Privacy

- Supabase Auth + biometric + PIN; publishable key only (L17)
- Secrets via `--dart-define`; Firebase configs gitignored; never in logs/analytics
- Sign-out clears `flutter_secure_storage` + revokes Supabase session
- Session-gated routing (go_router redirect)
- PHI out of logs, notification previews, public screen-reader announcements
- Senior Mode per-circle (L12) — never a global privilege toggle
- No automatic 911 without human sign-off
- New packages: SPEC justification, maintained, pinned (`^`)
