# Publish policy

How hypeman handles the highest-blast-radius part of the loop. Publishing
to a public channel is hard to retract — a post that goes out is a post
that's out, even if you delete it 60 seconds later (screenshots, RSS
feeds, the platform's own caches).

## The default

```yaml
marketing:
  publish_policy:
    auto_publish: false
    require_brand_review: true
    require_legal_check_when:
      - pricing
      - claims
      - security
```

Hypeman ships with these defaults and recommends keeping them through
v0.1. The cost of an unsanctioned post is much higher than the cost of
an extra approval click.

## What each setting does

### `auto_publish: false` (default)

The `distributor` agent (v0.2) never publishes without explicit user
approval. Even after brand-reviewer clears, distributor produces a
"ready to publish" report — the actual `/content-publish` command is the
human's call.

Setting `true` lets distributor publish immediately after a CLEAR
review. Strong recommendation: only set `true` after the loop has run
end-to-end with `false` for at least a month, and only on channels where
mistakes are recoverable (your own blog, not X).

### `require_brand_review: true` (default)

`distributor` won't even consider publishing without a CLEAR verdict
from `brand-reviewer`. If you disable this, distributor will publish
from `draft.md` directly with no review gate.

Don't disable this.

### `require_legal_check_when`

Topics that trigger an additional gate beyond brand-review. Default
list:

- **`pricing`** — any pricing claim, promo, or comparative pricing
- **`claims`** — defensible-fact claims: "fastest," "best," "only,"
  benchmark numbers, customer outcomes
- **`security`** — security posture statements, compliance claims,
  vulnerability disclosure

When a draft hits one of these topics, brand-reviewer flags it as a
blocker until the human adds a `<!-- legal-cleared -->` HTML comment
near the relevant passage. The comment travels with the draft through
review and gets stripped at publish time.

Add other topics as needed — common additions: `customer-names`,
`competitive-comparison`, `roadmap`, `financials`.

## Tokens and secrets

Hypeman never asks for, stores, or transmits token values. The manifest
records only the **name** of the env var that holds each token:

```yaml
channels:
  x:
    token_env: "X_BEARER_TOKEN"
```

The token's value comes from the shell environment at publish time.
Two consequences:

1. Tokens never end up in the repo
2. Tokens never end up in agent transcripts or telemetry

If `X_BEARER_TOKEN` isn't set when distributor runs, it surfaces "env
var not set" rather than "publishing failed" — the distinction matters
because a missing token is operational, a failed publish is a public
artifact (the post may have partially gone out before the failure).

## Dry-run mode

Distributor (v0.2) ships with a `--dry-run` mode by default. The flag
flips the publish-API call to a "what would be posted" preview, written
to `marketing/campaigns/<slug>/dry-run.md`. The human reviews the dry-run
output and approves the real publish with an explicit second command.

`--dry-run` is the default for v0.2; `--for-real` is the opt-in flag
that actually posts. Belt-and-suspenders on top of `auto_publish: false`.

## Approval flow

For each enabled channel, the manifest carries `approval_required` (default `true`):

```yaml
channels:
  x:
    approval_required: true
```

`approval_required: true` means distributor stops before publishing to
that channel and waits for an explicit `/content-publish --confirm`
invocation. `false` means it publishes immediately after brand-review
clears (still subject to `auto_publish` and `require_brand_review`).

A reasonable progression as the loop matures:

- **First month**: `approval_required: true` everywhere
- **Months 2–3**: `approval_required: false` for low-stakes channels
  (your own blog, your own email list) once trust is built
- **Indefinitely**: `approval_required: true` for high-blast channels (X,
  LinkedIn, any paid channel)

## What happens if something goes wrong

If a published post turns out to be wrong (factual error, voice
mismatch that brand-reviewer missed, legal flag that should have been
caught):

1. Surface in `marketing/campaigns/<slug>/incident.md` with what
   happened, when, who caught it, and what the recovery action was
2. Retract via the channel's native delete + correction post
3. `playbook-updater` (v0.2) reads the incident file and writes a
   quarantine entry against whatever pattern enabled the miss
4. Hand-update the relevant ICP / VOICE.md if the miss exposed a gap

The incident file is part of the campaign artifact — future strategists
read recent incidents the way they read recent retros.

## v0.1 reality check

In v0.1, hypeman doesn't actually publish anything. There's no
distributor agent yet. The publish policy fields in the manifest are
scaffolding for v0.2; in v0.1 they're documentation of intent.

If you want to publish in v0.1: read `draft.md`, read `review.md` (must
say CLEAR), and post manually. The campaign folder remains the source of
truth for what was supposed to happen; you fill in `metrics.json` by
hand later for the playbook to (eventually) ingest.
