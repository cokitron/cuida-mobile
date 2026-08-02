# 00 — Workflow, Ponytail Ladder & Definition of Done

How we build in Cuida+. This is the connective tissue between the gauntlet skill and
the per-stack standards. Read the [gauntlet skill](../../skills/gauntlet/SKILL.md)
first; this doc says how ATDD maps onto Flutter and states the ponytail ladder and the
non-negotiable overrides.

> **Sourcing principle.** These standards describe the **enterprise-grade target**
> pattern for a Flutter senior-care app. Existing code is a *starting reference, not
> the gold standard*. When code and a standard disagree, the **standard wins** and we
> move the code toward it. Flag divergence as `Current state → Target`.

## Ponytail — lazy senior dev mode

The best code is the code never written. Before writing any code, stop at the first
rung that holds:

1. Does this need to be built at all? (YAGNI)
2. Does it already exist in this codebase? Reuse the widget, provider, util, or
   pattern already here — don't rewrite it.
3. Does the Dart/Flutter SDK already do this? Use it.
4. Does a native platform feature cover it? Use it.
5. Does an already-installed package solve it? Use it.
6. Can this be one line? Make it one line.
7. Only then: write the minimum code that works.

The ladder runs **after** you understand the problem. Read the task and the code it
touches, trace the real flow end to end, then climb. **Bug fix = root cause, not
symptom** — grep every caller and fix the shared function once. Mark intentional
shortcuts with a `// ponytail:` comment naming the ceiling and the upgrade path.

## Cuida+ Hard Overrides (never subject to the YAGNI ladder)

Mandatory on every ticket regardless of size:

- `Semantics` wrapper on every interactive widget (WCAG 2.2 AA — see `05-accessibility.md`).
- RLS policy on every new Supabase table, scoped via `get_user_circles()` (`04`).
- `Result<T>` error handling — no raw `try/catch` in domain or data layers (`01`).
- Realtime subscription watched in `build()` and auto-disposed on unmount (`02`, L4).
- `ref.invalidate()` after every mutation — **not** `ref.refresh()` (`02`, L6).
- `.map((e) => ...)` **not** `.cast<T>()` on Supabase list responses (`04`, L5).
- `SECURITY DEFINER` on any SQL function that crosses RLS boundaries (`04`, L13).
- `context.mounted` guard after every `await` before using `context` (L8).

## Two test streams (the constraint the agent can't argue past)

Every behavior change carries two kinds of tests, always:

1. **Acceptance stream** — one black-box test per SPEC scenario, through a **rendered
   screen** (`flutter_test` `WidgetTester` pump/act/expect, or an `integration_test`
   flow). It asserts what the user observes, **including the `Semantics` tree**.
2. **Unit stream** — fast, focused tests for the pieces you build (a repository rule, a
   `Result` mapping, a computed entity getter, a pure function).

Write the test, watch it **fail for the right reason**, then implement. A test that was
never red proves nothing. Weakening either stream to go green is fraud (`honesty-rules.md`).

## The loop

```
SPEC (approved) → RED (both streams fail right) → GREEN (min code) → REFACTOR
      → GAUNTLET (tier checks + a11y gate) → EVIDENCE (rerunnable numbers)
```

Split large features into a sequence of small SPECs. For a new feature the natural
order is: **entity/model → repository → provider → screen**, each its own
RED→GREEN→gauntlet cycle.

## Human QA gate — per-view sign-off (mandatory)

The human is the QA of the acceptance stream. **Every view/screen built stops the
pipeline: the human runs/opens it, checks it, and approves before any further view
or phase is started.** Automated tests prove the SPEC; the human proves the look,
feel, and real-device behavior. No view is "done" without a human QA approval.

- Stop point: after GREEN+REFACTOR of a view's acceptance tests, before its gauntlet
  run and before the next view.
- What the human checks: rendered UI, semantics/screen-reader behavior, both locales,
  real interaction against the live API where relevant.
- Record the result per view in EVIDENCE: `QA: approved` (with date) or `QA: blocked`
  with the reason. `QA: blocked` halts further views until resolved.
- The SPEC's acceptance-mapping table gains a `QA` column filled during the cycle;
  unapproved views are not "done" no matter how green the tests are.

## Design-first rule (Figma vs SPEC)

The Figma node is the source of truth for **look**; the SPEC is the source of truth
for **behavior**. When they contradict, revise the SPEC **first** — dated
`Design revision` note — then run RED. Never implement design silently, and never
stray from the approved design without a revision. Full pattern:
`09-figma-to-flutter.md`.

## Definition of Done (all must hold)

- [ ] SPEC exists, is domain-language, de-leaked, and **human-approved** (or EVIDENCE
      records reduced confidence).
- [ ] Each SPEC scenario has an acceptance test that was **RED first**.
- [ ] **Every view** human-QA'd on device/emulator and approved (`QA: approved` in
      EVIDENCE) before the next view or phase starts; `QA: blocked` halts the pipeline.
- [ ] `flutter analyze` is clean (0 issues — Lesson L15) and `dart format` is a no-op.
- [ ] The **risk-tier** gauntlet is green; blocked checks are disclosed.
- [ ] **Accessibility gate** green (semantics + `meetsGuideline` matchers; screen-reader
      pass for T3 UI).
- [ ] Complexity/size constraints met (or exceptions justified in EVIDENCE).
- [ ] New user-facing strings exist in **es-MX and en-US** (`07-i18n-l10n.md`).
- [ ] New Supabase tables have RLS + the right policies; Realtime tables joined the
      publication (`04`).
- [ ] EVIDENCE report written with a single rerun command.

## Commands you will use constantly

```bash
flutter pub get                       # install deps
flutter analyze                       # static gate (0 issues)
dart format .                         # format
flutter test                          # all tests
flutter test --coverage               # coverage → coverage/lcov.info
flutter run -d chrome                 # boot on web (quick smoke)
flutter run -d <emulator>             # boot on device/emulator
flutter build apk --debug             # Android build smoke
# secrets come via --dart-define (never committed):
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## When to stop and ask a human

- The SPEC would set health/safety policy (escalation/SOS timing, what counts as an
  emergency, dosage rules, 911 behavior). Don't invent policy for a vulnerable
  population.
- A change needs a new capability with legal/privacy weight (location tracking, data
  export, health-record sharing).
- A gauntlet check is `blocked` in a way that hides real risk (e.g. can't verify an
  RLS policy against the real Supabase project on a T3 data change).
