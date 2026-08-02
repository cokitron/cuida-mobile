# 06 — Testing (flutter_test, mocktail, widgetbook)

**Tools:** `flutter_test` (SDK), `mocktail ^1` for fakes, `widgetbook ^3.6` for the
component catalog, `integration_test` (SDK) for device flows. This is the mechanical
companion to the [gauntlet](../../skills/gauntlet/references/gauntlet.md).

## Layout (match the reference app)

```
test/
  features/<feature>/
    <x>_repository_test.dart      # unit: repo maps rows → Result, handles errors
    <x>_entity_test.dart          # unit: computed getters (isLowStock, isMissed…)
    <x>_provider_test.dart        # provider: loading→data→error with overrides
    <x>_screen_test.dart          # widget/acceptance: rendered screen + Semantics
integration_test/
  <flow>_test.dart                # full journeys on a device/emulator (T3)
```

## The two streams (see 00-workflow.md)

- **Acceptance/widget** — one per SPEC scenario. Pump the screen inside a
  `ProviderScope(overrides: [...])` and a `MaterialApp.router`; act; assert what the
  user observes **including the Semantics tree**. Test loading, error, empty, success.
- **Unit** — repositories (map rows, return the right `Failure`), entity getters, pure
  helpers. Fast, no I/O; fake the datasource with `mocktail`.

Write the test, watch it **fail for the right reason**, then implement.

```dart
testWidgets('empty state shows a friendly message and is labeled', (tester) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [todaysMedsProvider('c1').overrideWith((_) async => const [])],
    child: const MaterialApp(home: MedsTodayScreen(circleId: 'c1')),
  ));
  await tester.pumpAndSettle();
  expect(find.text('No hay medicamentos para hoy'), findsOneWidget);
  expect(tester.getSemantics(find.byType(EmptyView)), matchesSemantics(label: contains('medicamentos')));
});
```

## Mocking Supabase / repositories

Never hit a real network in unit/widget tests. Fake the **repository** (or datasource)
with `mocktail`; return `Ok`/`Err` values. Register fallback values for custom types
with `registerFallbackValue`. Keep a fresh `ProviderScope` per test (no shared state).

## Coverage

```bash
flutter test --coverage        # writes coverage/lcov.info
```

The gauntlet cares about **changed-line** coverage — every new line exercised — more
than the global %. Inspect the diff against `lcov.info`.

## Accessibility tests (gate — see 05-accessibility.md)

Every screen test runs the guideline matchers (`textContrastGuideline`,
`androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`) and
asserts semantics labels + error `liveRegion`. A screen with no a11y assertions is not
done.

## Widget-test gotchas (learned on the Phase 2 welcome view)

- **Any test pumping `CuidaApp` wraps it in `ProviderScope`** — the app is a
  `ConsumerWidget`; a bare pump throws `ProviderNotFoundException`. Same for any
  widget that watches a provider.
- **Below-fold taps miss.** The default test surface is 800×600; on scrollable
  screens the action is often off-screen and `tester.tap` hit-tests nothing (warning:
  "tap location … was not hit"). `await tester.ensureVisible(finder)` (or
  `scrollUntilVisible`) before tapping.
- **Assert semantics labels via `find.bySemanticsLabel(...)`, never
  `tester.getSemantics(find.byType(child))`.** Labels live on the `Semantics`
  *ancestor* (e.g. the `Semantics(image: true, label:)` wrapping an `Image`); the
  child's own node reads an empty label. The finder walks up to the real node.
- **Missing/renamed ARB keys fail the test at compile** after `flutter gen-l10n` —
  free dead-code detection. Keep es/en ARBs in sync; delete keys in pairs.
- Design-aligned assertions use **Figma numbers** (sizes, heights, gaps) rather than
  screenshots — e.g. primary CTA ≥ 60dp per the node, link ≥ 44dp per the a11y floor.

## Property-based (T3)

For rules that must hold over many inputs (recurrence/day-matching, `HH:MM` parsing,
dose-generation idempotency), loop over generated/table inputs and assert invariants;
report runs and any counterexample. (Dart has no ubiquitous QuickCheck — a seeded loop
with `Random` + a table of edge cases is acceptable; record the seed.)

## Integration (T3 real execution)

`integration_test` drives real journeys on an emulator/device: auth → confirm dose →
see it update; escalation/SOS; offline queue replay. This is rung 6 of the verification
ladder — required for T3 flows.

## Verification (headline command)

```bash
flutter analyze && dart format --set-exit-if-changed . && flutter test --coverage
```
