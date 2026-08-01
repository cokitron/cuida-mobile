# 05 — Accessibility Standard (WCAG 2.2 AA + select AAA)

Cuida+'s primary users are seniors (65+) and people with disabilities. Accessibility is
not compliance — it is the core UX, and it is a **gauntlet gate on every UI change**,
not a domain layer you opt into. Our standard **exceeds** WCAG 2.2 AA minimums.

## The elevated standard

| Metric | WCAG 2.2 AA min | Cuida+ standard | Why |
|--------|-----------------|-----------------|-----|
| Text contrast | 4.5:1 / 3:1 large | **7:1 all text** | low-vision seniors |
| Body text | no minimum | **20pt min, weight ≥ 500** (Senior Mode 24pt/≥600) | presbyopia (~100% of 65+) |
| Touch targets | 24×24 (2.5.8) | **44×44 + 8dp spacing** (Senior Mode 56×56 + 12dp) | tremor, arthritis |
| Authentication | no cognitive test (3.3.8) | **biometric + PIN only, zero cognitive load** | dementia, decline |
| Focus indicator | not fully hidden | **3px outline, high-contrast, never obscured** (AAA 2.4.13) | low vision |
| Dragging (2.5.7) | single-pointer alt | **no drag interactions anywhere** | eliminate the problem |
| Redundant entry (3.3.7) | auto-populate | **never ask twice — forms pre-fill** | cognitive load |

These floors live in code: `lib/core/theme/tokens.dart` → `A11yTokens` (never override
below the minimum) and `AppSpacing`.

```dart
class A11yTokens {
  static const double bodyMinSize = 20.0;      // pt, never smaller
  static const FontWeight bodyMinWeight = FontWeight.w500;
  static const double bodySeniorSize = 24.0;
  static const FontWeight bodySeniorWeight = FontWeight.w600;
  static const double minContrastRatio = 7.0;  // AA is 4.5; we do 7
  static const double minNonTextContrast = 3.0;
  static const double minTargetSize = 44.0;    // Senior Mode: 56
  static const double minTargetSpacing = 8.0;  // Senior Mode: 12
  static const double focusOutlineWidth = 3.0;
}
```

## WCAG 2.2 → Flutter implementation map

**Perceivable** — `Semantics(label:, image: true)` on images, `ExcludeSemantics` on
decorative; Material widgets (not raw `Container`) so roles are conveyed;
`Semantics(header: true)` for section headings; never lock orientation; support
`MediaQuery.textScaler` (never hard-code px for text); responsive `LayoutBuilder` (no
horizontal scroll at 400%); all borders/icons/focus rings ≥ 3:1; never clip on
increased line-height/letter-spacing; color never the sole signal (pair with icon/text).

**Operable** — every interactive widget reachable via focus traversal; dialogs via
`showDialog` (auto focus-trap + escape), custom overlays via `FocusScope`; widget-tree
order = visual order, `FocusTraversalOrder` for exceptions; 3px visible focus outline
(never `outline: none`); no sticky header covers a focused element (`Scrollable.ensureVisible`);
**zero drag interactions**; targets 44/56px.

**Understandable** — set `locale` on `MaterialApp`; never navigate/submit on focus alone
(3.2.1); help affordance in the same place every screen (3.2.6); errors announced with
`Semantics(liveRegion: true)` + red text + icon (3.3.1); every input has a visible label
+ hint (never placeholder-only, 3.3.2); pre-fill from prior steps (3.3.7); **biometric +
4–6 digit PIN, no CAPTCHA, no password memorization** (3.3.8).

**Robust** — every custom widget has `Semantics(button/checkbox/slider: true, label:)`
(4.1.2); status messages via `Semantics(liveRegion: true)` (4.1.3).

## Required Flutter patterns

```dart
// Interactive widget — always labeled
Semantics(label: 'Confirm medication taken', button: true, child: MyButton(...));

// Image alt text / decorative exclusion
Semantics(label: 'Photo of Lisinopril 10mg bottle', image: true, child: Image.network(url));
ExcludeSemantics(child: DecorativeGradient());

// Group related nodes; announce dynamic updates
MergeSemantics(child: ListTile(leading: icon, title: Text('Mom'), subtitle: Text('Caregiver')));
Semantics(liveRegion: true, child: Text('Medication confirmed ✓'));

// Explicit focus order
FocusTraversalGroup(policy: OrderedTraversalPolicy(), child: Column(children: [
  FocusTraversalOrder(order: NumericFocusOrder(1), child: nameField),
  FocusTraversalOrder(order: NumericFocusOrder(2), child: submitButton),
]));

// High-contrast theme is wired in app.dart
MaterialApp.router(theme: appTheme, highContrastTheme: /* high-contrast ColorScheme */ ...);
```

## Senior Mode (dual UX — not a "lite" mode)

A cognitively-optimized mode that keeps full functionality through simplified paths. It
is a **per-circle member flag** (Lesson L12), not a global toggle.

| Aspect | Coordinator | Senior |
|--------|-------------|--------|
| Body text | 20pt | 24pt |
| Navigation | bottom tabs + drawer | 3 large buttons |
| Auth | email + biometric | PIN (4-digit) + biometric |
| Notifications | full detail | simple ("Time for your medicine") |
| Targets | 44px | 56px |

Both modes pass **all** accessibility checks.

## Sensitive health data + screen readers

Never read health details aloud where they leak in public. Label the container
generically and gate details behind an explicit private action:

```dart
Semantics(
  label: 'Medication details', hint: 'Double tap to hear privately',
  excludeSemantics: true,
  child: MedicationCard(name: 'Lisinopril', dose: '10mg'),
);
```

## Testing protocol

**Automated (every PR — part of the gauntlet a11y gate):**
```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(textContrastGuideline));
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
handle.dispose();
```
Plus explicit `tester.getSemantics(...)` label/role assertions and `liveRegion` on errors.

**Manual (every feature before the review gate; required for T3 UI):**
1. TalkBack (Android) — complete the flow swipe-only; verify labels, order, hints.
2. VoiceOver (iOS) — same; verify rotor actions.
3. Font scale 200% — no truncation/overlap.
4. High-contrast mode — all text/icons visible.
5. Switch Control — all actions reachable.
6. Grayscale — info conveyed without color.

**Per-screen checklist:** every interactive element labeled · focus order = reading
order · no duplicate announcements · images have alt or `ExcludeSemantics` · errors via
`liveRegion` · targets ≥ 44px (56 senior) + spacing · text 7:1 · resizes at 200% · no
horizontal scroll at any scale · help consistently placed · screen reader can complete
the whole flow unaided.

## Sources

- [W3C WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [WCAG2Mobile](https://w3c.github.io/matf/)
- Flutter accessibility & `meetsGuideline` matchers (flutter_test)
