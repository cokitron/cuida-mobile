# The Gauntlet — check menu, constraints & risk model

This is the reference the `gauntlet-runner` executes and the `build` agent plans
against. Every command here is real for this repo (Flutter + Dart + `flutter_test`).
If a tool is not yet installed, the SPEC must list it under "tools to add" and the
human approves it before use.

---

## Risk tiers

Pick the tier in the SPEC. The tier decides which checks are mandatory.

| Tier | When | Examples in Cuida+ |
|------|------|--------------------|
| **T0 trivial** | typo, copy, comment, log wording | fix a Spanish string, rename a var |
| **T1 low** | pure/local change, no data or auth path | a computed entity getter, format a date |
| **T2 standard** | a normal feature/screen | a new list screen, a schedule filter |
| **T3 critical** | auth, health data, escalation, concurrency, offline, RLS | dose confirmations, SOS/escalation, biometric/PIN, Realtime, sync queue, payments |

Cuida+ rule: anything in `auth, biometric/PIN, medications, doses/confirmations,
escalation/SOS/status, Supabase RLS policies, Realtime, offline sync, push
notifications, payments` is **T3 by default**.

---

## Core checks (the columns of the gauntlet)

| # | Check | Question it answers | Command (this repo) | Min tier |
|---|-------|---------------------|---------------------|----------|
| 1 | Full test suite | Did anything break? | `flutter test` | T0 |
| 2 | Static analysis / types | Does it analyze clean? | `flutter analyze` | T0 |
| 3 | Format | Is it formatted? | `dart format --set-exit-if-changed .` | T1 |
| 4 | Complexity & size | Any unreadable tangles? | see **Constraints** below | T2 |
| 5 | Changed-line coverage | Is every new line exercised? | `flutter test --coverage` (lcov.info) | T2 |
| 6 | Accessibility | WCAG 2.2 AA met? | semantics + guideline tests (see §A11y) | T2 |
| 7 | Property-based | Do rules survive random inputs? | `fast_check`-style loops / table tests | T3 |
| 8 | Real execution | Does it run on a device? | `flutter run` / `flutter build apk`/`web` + smoke | T2 |
| 9 | Supply chain & secrets | Risky deps? Leaked keys? | `flutter pub outdated`; secret scan of diff | T2 |
| 10 | Mutation (optional) | Do tests catch planted bugs? | `mutation_test` on critical libs | T3 |

> `flutter analyze` is the primary correctness gate (Lesson L15 — it catches ~90% of
> issues before runtime). Zero warnings/infos is the bar. Coverage uses the built-in
> lcov reporter. Accessibility uses `flutter_test`'s `meetsGuideline` matchers.

### Tier → required checks

- **T0**: 1, 2
- **T1**: 1, 2, 3
- **T2**: 1, 2, 3, 4, 5, 6, 8, 9
- **T3**: 1–9 (incl. property tests) **plus** the relevant domain layers below **plus**
  adversarial self-attack (you attack your own code with hostile inputs *before*
  claiming done). Mutation (10) when the critical lib has subtle logic.

---

## Domain layers (add per task from the risk model)

Pick any that the change touches. Each adds specific checks.

- **Auth / biometric / PIN** — no session → gated screens redirect to sign-in; wrong
  PIN is refused with no hint; biometric fallback to PIN works; sign-out clears secure
  storage and tokens. No secret in logs.
- **Supabase RLS** — every new table has RLS enabled and a policy using
  `get_user_circles()`; cross-circle reads/writes are refused; INSERT+SELECT chains
  have a `created_by` fallback (L3); DELETE policy exists if the app deletes (L14);
  cross-RLS SQL functions are `SECURITY DEFINER STABLE` (L13); `profiles` JOINs have a
  circle-scoped SELECT policy (L20). Most of this is **verified against the real
  project** — mark `blocked` if you cannot.
- **Realtime** — table is in `supabase_realtime` publication (L1/L18); no `private:
  true` (L2); no `PostgresChangeFilter` on UUID columns (L19); subscription lives in
  `build()` via `ref.watch` and disposes on unmount (L4); mutations use `upsert` and
  `ref.invalidate` after write (L6/L9).
- **Data safety / undo** — `DELETE` returns to pristine state for undo (L10); status
  updates only when audit history is needed; PHI never in logs (HIPAA-minded).
- **Offline / sync** — queued actions replay idempotently; expired items reported;
  online/offline driven by heartbeat; no data loss on reconnect.
- **Accessibility (every UI change)** — see §A11y below; this is a gate, not optional.
- **i18n** — user-facing strings exist in `es-MX` (default) and `en-US`, resolved via
  localization, never hard-coded literals in widgets.

---

## Accessibility checks (§A11y — gate on every UI change)

WCAG 2.2 AA is non-negotiable for a senior-care app. Automated bar in `flutter test`:

```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(textContrastGuideline));      // ≥ our 7:1 target
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));  // ≥ 48dp (we do 44/56)
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));  // every tap target labeled
handle.dispose();
```

Plus: every interactive widget asserts a `Semantics` label; errors assert
`liveRegion: true`; focus order matches reading order. Manual screen-reader pass
(TalkBack/VoiceOver) is required for T3 UI. Full standard:
`context/standards/05-accessibility.md`.

---

## Constraints (check #4 — prevent the tangle up front)

Uncle Bob's point: messy code makes agents wrangle their own mess. Enforce these so
the code stays cheap to change. Treat as targets; a justified exception goes in the
EVIDENCE report.

- **Function/method length** ≤ ~40 lines; `build()` methods extract sub-widgets past that.
- **Cyclomatic complexity** ≤ 10 per function.
- **Widget nesting** — extract a private widget/method rather than nest > ~4 deep.
- **File length** ≤ ~400 lines; split by responsibility (a huge `build` is a smell).
- **No `dynamic`** leaking from data layer — map Supabase rows explicitly with
  `.map((e) => ...)`, never `.cast<T>()` (Lesson L5).
- **`Result<T>`** at data/domain boundaries — no raw `try/catch` bubbling into
  presentation; map failures to `Failure` subtypes.
- **Repository pattern** — presentation/providers never call `Supabase.instance`
  directly; go through a repository interface (`context/standards/01-flutter-architecture.md`).
- **No new dependency** without a line in the SPEC justifying it (ponytail ladder).

---

## Real execution (check #8)

Tests can pass while the app is broken at the boundary. Prove it runs:

- **App boot**: `flutter run -d <device>` (or `flutter build apk`/`flutter build web`)
  and open the changed screen; confirm it mounts in **loading, error, empty, and
  success** states with no red screen of death.
- A widget test (`flutter_test`) rendering the screen through those states is the
  automated version of this rung; a device/simulator smoke is the real one.

---

## Adversarial self-attack (T3 only)

Before writing EVIDENCE, spend real effort trying to break your own code: rapid
double-taps on a confirm button (idempotency), unmounting mid-`await` (needs
`context.mounted` guard — Lesson L8), expired/absent session, wrong-circle ids,
`days_of_week` as `List<dynamic>` of `num` (Lesson L5), empty/oversized lists, clock
skew, ISO-weekday edge (Sun=7, Lesson L7), airplane mode mid-write. Every escape you
find becomes a new test **before** you claim done.

---

## What the gauntlet cannot do

It proves the code satisfies the SPEC. It cannot prove the SPEC covers everything that
matters. That is the human's job, which is why the SPEC — in plain domain language —
is the thing they approve.
