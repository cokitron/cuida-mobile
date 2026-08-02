# Gauntlet Checks — Risk Model & Constraints

## Risk Tiers

| Tier | When | Examples |
|------|------|----------|
| T0 trivial | typo, copy, comment | fix a Spanish string, rename a var |
| T1 low | pure/local, no data/auth | computed entity getter, format a date |
| T2 standard | normal feature/screen | list screen, schedule filter |
| T3 critical | auth, health, escalation, RLS, Realtime, offline | dose confirmations, SOS, biometric, sync queue |

Cuida+ rule: anything in `auth, biometric/PIN, medications, doses/confirmations,
escalation/SOS/status, Supabase RLS, Realtime, offline sync, push, payments` = **T3**.

## Core Checks

| # | Check | Command | Min tier |
|---|-------|---------|----------|
| 0 | Spec approved (HITL) | `bash .kiro/tools/check-spec-approved.sh <feature_path>` | T0 |
| 1 | Full test suite | `flutter test` | T0 |
| 2 | Static analysis | `flutter analyze` (0 issues) | T0 |
| 3 | Format | `dart format --set-exit-if-changed .` | T1 |
| 4 | Complexity/size | See Constraints below | T2 |
| 5 | Changed-line coverage | `flutter test --coverage` (lcov.info) | T2 |
| 6 | Accessibility | `meetsGuideline` matchers + semantics assertions | T2 |
| 7 | Property-based | Seeded loops / table tests | T3 |
| 8 | Real execution | `flutter run` / `flutter build apk`/`web` + smoke | T2 |
| 9 | Supply chain | `flutter pub outdated`; secret scan of diff | T2 |
| 10 | Mutation (optional) | Plant bugs, confirm tests catch | T3 |

### Tier → Required Checks

- **T0**: 0, 1, 2
- **T1**: 0, 1, 2, 3
- **T2**: 0, 1, 2, 3, 4, 5, 6, 8, 9
- **T3**: 0–9 + adversarial self-attack + relevant domain layers. Mutation (10) for
  critical logic.

Check 0 is the human-in-the-loop gate: feature code requires a SPEC whose frontmatter
`status: approved` was set by a human. Agents never self-approve. It runs first; a
non-`APPROVED` result halts the gauntlet before any code is judged.

## Constraints (Check #4)

- **Function/method** ≤ ~40 lines; extract past that
- **Cyclomatic complexity** ≤ 10 per function
- **Widget nesting** — extract rather than nest > ~4 deep
- **File length** ≤ ~400 lines; split by responsibility
- **No `dynamic`** leaking — map rows explicitly with `.map((e) => ...)`
- **`Result<T>`** at data/domain boundaries
- **Repository pattern** — providers never call `Supabase.instance` directly
- **No new dep** without SPEC justification

## Accessibility Checks (§A11y — gate on every UI change)

```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(textContrastGuideline));
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
handle.dispose();
```

Plus: Semantics label on every interactive widget, `liveRegion: true` on errors,
focus order = reading order. Manual TalkBack/VoiceOver pass for T3 UI.

## Adversarial Self-Attack (T3)

Before EVIDENCE, actively try to break your code:
- Rapid double-tap confirm (idempotency)
- Unmount mid-`await` (needs `context.mounted` guard)
- Expired/absent session
- Wrong-circle ids (cross-tenant)
- `days_of_week` as `List<dynamic>` of `num`
- Empty/oversized lists
- Clock skew, ISO-weekday edge (Sun=7)
- Airplane mode mid-write

Every escape found becomes a new test before claiming done.

## Real Execution (Check #8)

Prove it runs — not just that tests pass:
- `flutter run -d <device>` → open changed screen
- Confirm: loading, error, empty, success states — no red screen
- Widget test rendering through all states is the automated version

## What the Gauntlet Cannot Do

It proves the code satisfies the SPEC. It cannot prove the SPEC covers everything.
That is the human's job — which is why the SPEC goes to them for approval.
