# 09 — Figma → Flutter (design implementation pattern)

Learned building the Phase 2 welcome screen against Figma `welcome-hero`
(node 43-6). Follow this for every view with a design node.

## Source of truth split

- **Figma node = look.** Layout, sizes, colors, type, spacing, radius, shadow.
- **SPEC = behavior.** Gherkin scenarios, a11y, flows.
- Contradiction (design vs SPEC)? **Revise the SPEC first** with a dated
  `Design revision` note, then run RED. Never implement design silently — the
  human approved the SPEC; the human also approved the design; the two must
  be reconciled on paper, not in code.

## Extraction order (ponytail ladder applied to design)

1. Fetch the node via the Figma MCP. Note the frame name (it's the view name).
2. Map every value to **existing tokens first** (`tokens.dart`). In
   `welcome-hero`: `#FBF7F2`→warm50, `#0F6B6B`→teal600, `#D4F0EE`→teal100,
   `#E8DFD2`→warm200, `#4A5568`→textSecondary, radius 16→`AppRadius.lg` — all
   already existed. **Zero new tokens** when the DS already defines them.
3. Screen-specific sizes/weights that aren't global roles → **private consts in
   the page file**, not global token changes. Welcome's brand (Outfit 32/800
   teal) and tagline (Outfit 24/700) are one-offs; phase-1 tests lock the
   global roles at their DS values.
4. **Figma local tokens can override the global DS** on a given screen (43-6's
   card body is DM Sans 14/500 while the DS body role is Rethink Sans). The
   node wins for that screen; keep the divergence to the page file and mention
   it in EVIDENCE.
5. Icons: prefer Material outlined icons over bundling SVGs. Figma SVG exports
   from the MCP can carry a broken `viewBox="NaN"`; rendering them needs a new
   dep (`flutter_svg`). Material `calendar_month_outlined` / `wifi` /
   `favorite_outline` are close for standard glyphs — mark the swap with a
   `// ponytail:` comment and swap when QA flags pixel fidelity.
6. Hero/product images: resolve the signed URL via `get_image_fills`, download
   into `assets/images/`, register the folder in pubspec. Image gets
   `Semantics(image: true, label: <localized alt>)` — never a silent image.

## Screen anatomy rule

Screen-only widgets (`_BenefitCard`) live in the same file as the page unless
a second page needs them. `MergeSemantics` groups the card's icon+title+body
into one screen-reader unit; labels come from localized ARB keys.

## QA loop

The human QA-checks the rendered view **against the Figma node**, not against
the code. EVIDENCE records `QA: approved` or the exact Figma-vs-app mismatch
(`QA: blocked`).
