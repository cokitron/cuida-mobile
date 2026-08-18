---
name: qa
description: >-
  Functional QA of the Cuida+ Flutter web app through the chrome-devtools MCP stack
  against the live cuida- backend. Use this ANY time a view needs the human QA gate
  (see .kiro/steering/workflow.md) or any T3 UI change needs real-browser
  verification. Produces a static HTML report under docs/qa/ with per-step
  screenshots, console/network evidence, and a pass/fail verdict per SPEC scenario.
  The human reviews the HTML report, not the raw tool output.
---

# Functional QA via Chrome DevTools MCP (Flutter web)

## What this is

The app is a Flutter web build served by `flutter run -d chrome`. The agent drives
a real Chrome via the chrome-devtools MCP (a11y-tree snapshots, uid-based clicks,
fills, screenshots, console + network inspection) against the live `cuida-` API.
Every SPEC scenario is exercised in the browser and every claim is backed by a
screenshot file the human can open. The output is `docs/qa/index.html`.

This skill is the tooling half of the **human QA gate** in
`.kiro/steering/workflow.md`: automated tests prove the SPEC; QA proves the look,
feel, and real-device behavior. No view is "done" without a `QA: approved` line in
its EVIDENCE.

## Preconditions (check all four before starting)

1. **Backend up**: `curl -s http://localhost:3000/v1/health/live` → 200 `{"status":"alive"}`.
   If 404 on everything: the dev server lost its Hono mount — kill the node/vite
   process on :3000 (`netstat -ano | grep ":3000" | grep LISTEN` → taskkill) and
   run `npm run dev` in `C:\Users\cokit\cuida-\apps\api`. Boot ~10 s.
2. **App up, current code**: `curl -s -o /dev/null -w "%{http_code}" http://localhost:63899/` → 200.
   If the app predates the code under test, restart it: kill the
   `flutter_tools.snapshot run -d chrome` dartvm holding :63899, then
   `flutter run -d chrome --web-port 63899`. Boot ~60 s (first build slower).
   **Never QA a stale build — the report must match the commit.**
3. **Chrome QA browser attached**: `curl -s http://localhost:9222/json/version` → 200.
   Profile: `C:\Users\cokit\AppData\Local\Temp\kiro\chrome-qa` (isolated — never the
   user's real profile). Debug port stays on 127.0.0.1.
4. **Test accounts**: the backend MemoryUserRepository wipes on restart. Check the
   account you need still logs in; if not, register a fresh one **through the UI**
   (that doubles as a QA scenario) and record credentials in the report's env block
   (never real user data, never secrets — test-only).

## The flow (per SPEC scenario)

```
baseline → snapshot → act → verify → evidence → record → (finding → fix → re-verify)
```

1. **Baseline** (once per page): `list_pages` (which tab), `list_console_messages`
   (0 errors), `list_network_requests` (no failed reqs; note the API host).
2. **Snapshot first, screenshot second** — `take_snapshot` returns the a11y tree
   with uids. It is the interaction map AND the accessibility evidence in one.
   Use screenshots only for layout/visual claims; every screenshot doubles as
   evidence, so capture one per meaningful state.
3. **Act via uid**: `click`, `fill`/`fill_form` from the snapshot. `wait_for` the
   async outcome (route change, banner, list item). **Take a FRESH snapshot after
   every navigation** — uids go stale when the tree re-renders.
4. **Verify against the SPEC, not the screen**: assert observable behavior —
   text, state, error, redirect — plus the a11y tree (labels, live regions).
5. **Evidence capture**: `take_screenshot` with
   `filePath: docs/qa/assets/screenshots/<flow>-NN-<state>.png` per step;
   `list_console_messages` + `list_network_requests` after each flow;
   `get_network_request` on the API calls that prove the contract (register 201,
   duplicate 409, login 200, wrong-password 401) — status codes are the strongest
   evidence.
6. **Record**: one entry per scenario in the report — Given/When/Then, screenshots,
   console/network verdict, `PASS`/`FAIL`/`BLOCKED`.
7. **Finding**: expected vs actual, severity, screenshot, then fix + RED regression
   test + re-verify the exact same steps. A finding is not "done" until re-verified.

## Flutter-web gotchas (learned in the field)

- **Semantics opt-in**: Flutter web only builds the a11y tree when a screen reader
  is active or `SemanticsBinding.instance.ensureSemantics()` runs. If the snapshot
  shows a lone "Enable accessibility" button, semantics are off — call it out, and
  verify the app auto-enables (Cuida+ does; see main.dart). A snapshot full of
  `flt-semantics` ARIA nodes = good.
- **Char-drop race**: the MCP `fill` can drop characters on Flutter web inputs.
  Workaround: `click` the field first, select-all, then `fill`; verify the value via
  the snapshot or the password "Mostrar" toggle before submitting. A mangled field is
  tooling, not the app — re-fill and re-verify before filing a finding.
- **Live region**: error banners announce via `aria-live`. Snapshot after the error
  appears and confirm the announced label contains the message and no decorative glyph.
- **Session persistence**: Flutter web stores the session in secure storage; a full
  reload must keep the user signed in. `navigate_page(reload)` then snapshot the
  landing route.
- **below-fold**: scroll the page before clicking if the target is off-screen.

## Report (docs/qa/)

- `index.html` — dashboard: date/commit/environment, scenario table with verdicts
  (PASS/FAIL/BLOCKED badges), feature cards with screenshot thumbnails, findings,
  QA column summary, honesty statement.
- `flows/<flow>.html` — one per flow: step cards in order, each with screenshots,
  console/network verdicts, contract status codes.
- `assets/qa.css` + `assets/screenshots/` — shared stylesheet + evidence images.
- The report must state: what was QA'd, against which commit, on which browser, and
  what was NOT verified (blocked) — never overstate.

## Honesty (same contract as the gauntlet)

- Every screenshot in the report was taken this run, in this flow, at that step.
- `BLOCKED` is not `PASS`. Console/network verdicts come from the tools, not memory.
- If the QA browser disconnected mid-flow, say so and re-run the flow from its start.
- The report proves the SPEC scenarios behave; it cannot prove the SPEC is complete.

## Security

- QA browser runs on an isolated profile (`chrome-qa`) with the debug port bound to
  127.0.0.1. Never expose 9222/3000/63899 outside the machine.
- Test accounts only — never the human's real account, never real PHI. Screenshots
  may contain test PII (test emails); that is expected and scoped to docs/qa/.
