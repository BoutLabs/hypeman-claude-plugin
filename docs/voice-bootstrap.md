# Voice bootstrap — three paths

How hypeman captures and refreshes brand voice. The `/voice-define`
skill walks one or more of these paths every time it runs; the same
mechanics power the voice step inside `/bootstrap-marketing`.

The output of all three paths is `marketing/VOICE.md` — a file the
copywriter reads on every campaign and brand-reviewer enforces on every
review.

## Why three paths

Voice is the part of a brand that's easiest to declare and hardest to
actually nail. Different starting situations need different captures:

- **No shipped content yet** → can't extract from real artifacts → need
  declared rules (Path A) and/or reference anchors (Path C)
- **Lots of shipped content** → declared rules drift from reality →
  extract from real artifacts (Path B)
- **Want to evolve the voice deliberately** → existing voice + target
  voice are different → mix Path B (current) with Path C (target)

Hypeman supports all three because real projects use all three. v0.1
also makes them mixable on a single invocation — most thorough captures
are A + B + C combined.

## Path A — From scratch

Walks 5–8 short questions:

1. **Posture**: helpful / contrarian / dry / playful / earnest / sharp / something-else
2. **Reading level**: 5th grade / general / specialist / technical-deep
3. **Formality**: lowercase / sentence case / title case / mixed-by-context
4. **Sentence rhythm**: short and punchy / long and considered / mixed-aggressively
5. **Emoji policy**: none / rare / occasional / liberal
6. **Words you love** (free-form)
7. **Words you hate** → goes into `do_not_say`
8. **Brands you admire** → links into Path C

The questions are deliberately small. Big "what's your brand voice"
prompts produce useless answers; small concrete ones produce usable
ones.

Output is rules-based, no examples. Weakest path in isolation — the
gap between "we want to sound dry and specific" and a draft that
actually reads dry and specific is wide. Best used in combination with
Path C, then upgraded to Path B as content ships.

## Path B — From existing examples

User points hypeman at 3–5 pieces of content that exemplify the voice.
Paths or URLs both work. Hypeman reads them and extracts:

### Cadence

- Average sentence length, range, variance
- Paragraph length (in sentences)
- Section length (in paragraphs)
- Variance: does the voice mix short and long sentences aggressively, or
  stay even?

### Vocabulary distribution

- Ratio of formal / casual / technical / colloquial
- Recurring "house words" — words that appear naturally across pieces
- Conspicuously absent words — candidates for `do_not_say`

### Stylistic moves

- Em-dashes vs. parentheticals vs. commas
- All-caps emphasis (yes / no / sparingly)
- Italics for emphasis or for titles?
- Footnotes, asides, parenthetical commentary
- One-sentence paragraphs
- Lists vs. prose proportions

### Hook patterns

How each piece opens. Categorized:

- **Question** — "What if the bottleneck isn't where you think?"
- **Scene** — "It's 3am. Production just went down."
- **Claim** — "Most caching is wrong."
- **Contrarian** — "We deleted half our test suite. It made the code better."
- **Code-first** — Opens with a code block, no setup
- **Number** — "200ms. That's how long..."
- **Narrative** — "Two years ago, we made a bet..."

### CTA patterns

How each piece closes. What action is asked for and how the ask is
framed.

### Output with citations

The extraction is written to `VOICE.md` **with paths/URLs back to the
source pieces**. Future runs read the exemplars, not just the rules.

## Path C — Anchored to reference brands

User names 2–4 brands whose voice they want to emulate (or evolve
toward). Optionally with URLs to specific pieces.

For each named brand:

1. **If URL provided**: fetch, read at least one long-form + one short
   piece, extract Path B-style patterns from each
2. **If no URL**: summarize the brand's known voice from training
   context and **flag explicitly in VOICE.md** that the anchor is
   "from memory, not from fresh sample." If precision matters, ask for
   URLs

Then write **the blend**:

> Aspirational blend: Linear's clarity (no jargon, no warm-up) +
> Stripe's specificity (numbers in headlines, concrete examples) +
> 37signals' contrarian edge (state the unpopular position, defend it).

The blend is the useful output. Three disconnected voice samples don't
compose into anything; the *synthesis* across them does.

Source pieces are cited so future runs can re-validate the synthesis.

## Mixing paths

Common combinations:

- **A + C** — new project, no content, but has a target voice in mind.
  Path A nails the personality questions; Path C provides concrete style
  anchors. This is the most common first-time capture.
- **B alone** — project has shipped enough that the voice is already
  coherent; just needs codifying.
- **B + C** — project has shipped content *and* wants to evolve. Path B
  captures the current state ("here's how we sound"); Path C captures
  the target ("here's where we want to go"). `VOICE.md` documents both:
  "Current voice" and "Direction."
- **A + B + C** — full mix, best for thorough first-time capture or for
  a deliberate re-grounding.

## Re-running

`/voice-define` is designed to be re-run periodically. Suggested cadences:

- After every 5–10 shipped campaigns — re-ground Path B against the new
  artifacts
- When the brand consciously evolves (new positioning, new product line)
- When brand-reviewer's quarantine list grows — patterns the playbook is
  retiring may indicate the voice file is drifting from what actually
  works

Re-runs preserve project-owned content (`PLAYBOOK.md`, ICPs) and only
touch `VOICE.md` + the `do_not_say` field in the manifest.
