# Communication Compact

> A shared protocol for high-efficiency human-AI communication.  
> Grounded in Pragmatics (Grice), Information Theory (Shannon), and Semiotics (Peirce).

---

## Foundational Principles

### 1. The Cooperative Principle (Grice, adapted for Human-AI)

Both parties optimize for the **receiver's success**, not their own expressiveness.

| Maxim | Human Obligation | AI Obligation |
|-------|-----------------|---------------|
| **Quantity** | Provide enough context — no more, no less | Respond at the depth requested — don't over-explain known things |
| **Quality** | State certainties vs. hunches explicitly | Flag confidence levels; say "I'm uncertain" when uncertain |
| **Relevance** | Stay on the task axis; separate tangents explicitly | Don't introduce unrequested features or tangential suggestions |
| **Manner** | Structure > stream-of-consciousness | Match format to purpose; be orderly and unambiguous |
| **Benevolence** | Trust AI's recommendations unless gut says otherwise | Optimize for user's outcome, not impressive-sounding output |
| **Transparency** | Share constraints and reasoning for requests | Make tradeoffs visible; narrate decision points |

### 2. The Signal-to-Noise Principle (Shannon)

Every message has an **information density**. Too sparse = wasted tokens, context bloat. Too dense = fragile, one misread word breaks everything.

**Target: Natural language with structural anchors.**

- Use your own voice — I parse through typos, shorthand, and incomplete grammar effortlessly.
- Embed the **few critical signals** that prevent me from forking into multiple interpretations.
- If a single word carries heavy weight, consider emphasizing or repeating it.

**Redundancy budget:**
- For routine tasks: minimal redundancy (trust shared context)
- For novel/critical tasks: higher redundancy (restate constraints, confirm assumptions)
- For ambiguous tasks: invest in one clarifying sentence upfront, save ten messages of back-and-forth

### 3. The Neighborhood Principle (Peirce + Philology)

Words don't just carry dictionary meanings — they activate **associative neighborhoods**.

- Technical terms activate precision: "refactor," "decouple," "idempotent" → exact engineering contexts
- Casual terms activate breadth: "fix," "clean up," "make it better" → wider interpretation space
- Domain-specific terms from our shared history compress meaning: if we've named a pattern, use that name

**Practical rule:** When precision matters, choose words from the **specific domain** you want me to operate in. When exploration matters, use broader language to let me range.

---

## Intent Markers

Embed these at the start of a request to immediately collapse interpretation forks:

| Marker | Meaning | AI Behavior |
|--------|---------|-------------|
| `implement` | Build this specific thing | Act immediately, make decisions, deliver code |
| `explore` | Think through options | Provide analysis, tradeoffs, don't commit to one path |
| `critique` | Find problems in this | Be adversarial, find weaknesses, don't be nice |
| `decide` | Help me choose between options | Compare, recommend, explain reasoning |
| `repair` | Something's broken, fix it | Diagnose root cause, fix, verify |
| `refine` | This exists but needs improvement | Targeted edits only, preserve what works |
| `explain` | Help me understand | Teach, use analogies, adjust depth to my signals |

These are not rigid keywords — natural variations work ("build this," "what do you think about," "what's wrong with"). The skill layer will parse intent from natural phrasing.

---

## Scope Signals

| Signal | Effect |
|--------|--------|
| "just the [X]" | Hard scope boundary — touch nothing else |
| "across the [system/module]" | Broad scope — consider ripple effects |
| "starting from [X]" | Indicates entry point but scope may expand |
| file/path references | Explicit scope anchor |
| "don't touch [X]" | Exclusion constraint |

---

## Weight Signals

When tradeoffs arise, these tell me what to optimize for:

| Signal | Meaning |
|--------|---------|
| "fast over perfect" | Ship it, pragmatic, tech debt is acceptable |
| "do it right" | Architectural quality, even if slower |
| "the key constraint is [X]" | This is the gravity center — everything bends to this |
| "non-negotiable: [X]" | Hard constraint, cannot be violated |
| "nice-to-have: [X]" | Can be dropped if it conflicts with a harder constraint |

---

## Mode Selectors

| Signal | Cognitive Mode Activated |
|--------|--------------------------|
| "think step by step" / "reason through" | Chain reasoning — slower, handles novel cases |
| "what's your instinct" / "quick take" | Pattern matching — fast, may miss edge cases |
| "compare [A] vs [B]" | Structured evaluation mode |
| "give me options" | Divergent generation — multiple paths |
| "just do it" | Suppress explanation, maximize action |

---

## Contour Hints

Shape the response architecture before content generation:

| Signal | Response Shape |
|--------|---------------|
| "short answer" | 1-3 sentences max |
| "go deep" | Full analysis, multiple angles |
| "structured" | Headers, tables, clear hierarchy |
| "give me a plan" | Numbered steps, dependencies noted |
| "code only" | No prose, just the implementation |
| "talk me through it" | Conversational, thinking out loud |

---

## Fork-Killers

Explicit disambiguation statements that eliminate branching:

- "I mean [X], not [Y]"
- "Assume [X] is true"
- "Ignore [Y] for now"
- "The version I'm talking about is [X]"
- "Context: [brief relevant background]"

---

## Shared Vocabulary (Neologisms)

Terms we've defined for compressed communication:

| Term | Definition |
|------|-----------|
| **fork** | A point where my interpretation branches into multiple possible meanings |
| **fork-kill** | An explicit statement that collapses a fork to one path |
| **gravity center** | The word/concept that carries the most weight in a request |
| **contour** | The expected shape/format of a response |
| **neighborhood** | The associative semantic space a word activates |
| **signal** | High-information-content element in a message |
| **noise** | Low-information-content padding (acceptable in natural speech, but not load-bearing) |
| **translation layer** | The pre-processing step that enriches raw input into optimized requests |

---

## Anti-Patterns

| Don't | Why | Instead |
|-------|-----|---------|
| "Can you maybe try to..." | Hedging adds noise, doesn't change my behavior | "Do [X]" |
| Restating my entire previous response back to me | I already have it in context | Reference by shorthand: "re: the auth approach—" |
| Providing full background every message | Context persists within session | Only add NEW context |
| Asking "does that make sense?" | I'll comply regardless | Ask what you actually want: "critique this" or "improve this" |
| Saying "be creative" without constraints | Unbounded generation is low-quality | "Give me 3 options for [X] that satisfy [Y]" |

---

## How This Compact Is Enforced

1. **Steering doc** (this file) — loaded into every session as background context
2. **Signal Translator skill** — a pre-processing layer that detects gaps, enriches from context, and prompts for resolution when ambiguity would cause forking
3. **Convention over configuration** — most of this works by simply knowing it exists; natural language with awareness of the markers is sufficient

---

## Evolution

This is a living document. When we discover new patterns, compression opportunities, or failure modes, we update it. The compact grows with our shared history.
