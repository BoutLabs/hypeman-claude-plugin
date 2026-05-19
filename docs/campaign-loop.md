# The campaign loop

The marketing analog of cornerman's engineering loop. Same shape — each
step has a clear input, a clear output, a single mutation surface, and
hands off to the next step via a file the next agent reads.

```
signal-scout → audience-profiler → strategist → content-architect →
copywriter → brand-reviewer → distributor → analyst → playbook-updater
```

v0.1 ships the three steps in the middle: **strategist**, **copywriter**,
**brand-reviewer**. The rest are stubbed in the manifest schema and the
profile files — they land as v0.2+ as we use the loop and learn what
actually hurts.

## Step-by-step

### signal-scout (v0.2)

**Input**: parallel sources — recent commits, release notes, customer
feedback files, competitor RSS, X / HN search, calendar.

**Output**: a list of signals scored for relevance + freshness, filed as
candidate campaign ideas under `marketing/signals/<date>.md`.

**Mirror of**: cornerman's `research-discovery`.

### audience-profiler (v0.2)

**Input**: a signal + the ICP files under `marketing/icps/`.

**Output**: ICP-to-signal mapping with a one-line "why this audience"
note. Edits the signal record, never the ICP files.

**Mirror of**: a lightweight version of cornerman's `feature-impact-ranking`,
specialized for audience fit.

### strategist (v0.1)

**Input**: a confirmed signal (from user or signal-scout).

**Output**: `marketing/campaigns/<date>-<slug>/brief.md` with angle,
hook options, primary CTA, success metric, distribution mix, format-
specific notes, and a brand-review checklist.

**Mirror of**: cornerman's `spec-writer`.

**Read by**: copywriter, brand-reviewer.

### content-architect (v0.2)

**Input**: a hand-off-ready brief.

**Output**: campaign-level structure file (`structure.md`) detailing
how the pillar piece atomizes into derivatives, in what order, on what
timing.

**Mirror of**: cornerman's `architect`. Skippable for single-format
campaigns (e.g., just an X thread); required when multiple formats
share a single angle.

### copywriter (v0.1)

**Input**: a brief + optional structure.

**Output**: `marketing/campaigns/<slug>/draft.md` with one section per
format the brief named.

**Mirror of**: cornerman's `implementer`.

### brand-reviewer (v0.1)

**Input**: a brief + a draft.

**Output**: `marketing/campaigns/<slug>/review.md` with verdict (CLEAR
| BLOCK | SUGGESTIONS-ONLY), blockers, suggestions, praise.

**Mirror of**: cornerman's `pr-reviewer`.

### distributor (v0.2)

**Input**: a CLEAR review + the corresponding draft.

**Output**: posts to each enabled channel per the distribution mix.
Writes a `publish.json` per campaign with the actual URLs / post IDs.

**Mirror of**: cornerman's merge step — highest blast radius, gated by
`publish_policy.auto_publish` (default false → requires explicit approval).

### analyst (v0.2)

**Input**: a published campaign + analytics backends.

**Output**: `marketing/campaigns/<slug>/metrics.json` with per-format
performance, compared against the brief's `success_metric`.

**Mirror of**: cornerman's `ci-fixer` + canary checks combined — the
"how did it actually do" step.

v0.1 workaround: hand-edit `metrics.json` with values pulled manually.

### playbook-updater (v0.2)

**Input**: a campaign's brief + draft + review + metrics.

**Output**: new entries in `marketing/PLAYBOOK.md`, plus updates to
existing entries (extend `expires`, quarantine, archive). Optionally
updates ICP files with persona-specific learnings.

**Mirror of**: cornerman's `learnings-extractor`.

## Parallel-track agents (v0.2+)

Like cornerman has `research-platform-scan`, `research-competitive-scan`,
`evaluator`, `feature-impact-ranking` running on their own schedules
independent of any single campaign:

- **competitive-watcher** — periodic competitor content scan
- **trend-watcher** — what's the channel buzzing about
- **proposal-evaluator** — triage gate for raw campaign ideas
- **ranker** — score multiple candidate campaigns against goals

## Coexistence with cornerman

If both plugins are installed, blog posts can flow through cornerman's
PR pipeline by setting `marketing.channels.blog.requires_pr: true`. The
flow:

```
hypeman: copywriter writes draft.md
   ↓
hypeman: brand-reviewer clears
   ↓
hypeman: distributor commits draft.md → blog.path/ and...
   ↓
cornerman: implementer files a PR
   ↓
cornerman: pr-reviewer runs (engineering side — broken links, frontmatter, build passes)
   ↓
cornerman: human merges
   ↓
hypeman: analyst tracks the published post's metrics
```

The plugins share `.claude/loop-events.jsonl` for telemetry — both
write the same schema, so a single retro script can correlate
engineering and marketing activity.
