# Manifest schema — the `marketing:` block

Hypeman extends cornerman's `.claude/project.yaml` with a `marketing:`
block. The two coexist in one file; cornerman owns engineering blocks,
hypeman owns marketing.

If cornerman isn't installed, hypeman's `/bootstrap-marketing` creates a
minimal `.claude/project.yaml` with just `schema_version` + `project.name`
and adds the `marketing:` block. Cornerman's `/bootstrap-project` will
populate the rest later without conflict.

## Schema version

```yaml
schema_version: 1
```

Must match the `schema_version` hypeman expects. v0.1 of hypeman targets
schema version `1` (matching cornerman v0.3+).

## Full `marketing:` block

```yaml
marketing:
  profile: dev-tool                       # dev-tool | early-stage-saas | consumer-app | b2b-enterprise | personal-brand | custom

  brand:
    name: ""
    voice_file: "marketing/VOICE.md"
    style_file: "marketing/STYLE.md"
    do_not_say: []                        # populated by /voice-define
    house_examples: []                    # paths or URLs to canonical exemplars

  audiences:
    path: "marketing/icps/"
    primary: ""                           # path to the primary ICP file under audiences.path

  channels:
    enabled: []                           # subset of [x, linkedin, blog, email, hn, reddit, github]
    x:
      handle: ""
      account_id_env: ""
      token_env: ""
      approval_required: true
    linkedin:
      page_id: ""
      token_env: ""
      approval_required: true
    blog:
      backend: ""                         # nextjs-mdx | astro | jekyll | hugo | substack | ghost | wordpress | markdown
      path: ""
      requires_pr: true                   # ship through cornerman's PR pipeline if installed
    email:
      backend: ""                         # buttondown | resend | mailchimp | substack
      list_id_env: ""
      token_env: ""

  analytics:
    backends: []                          # ga4 | plausible | native — v0.1 reads from metrics.json, doesn't query APIs

  goals:
    primary_metric: ""
    secondary: []
    timeframe: ""                         # e.g., "90-day"

  publish_policy:
    auto_publish: false                   # strong recommendation: keep false in v0.1
    require_brand_review: true
    require_legal_check_when:
      - pricing
      - claims
      - security

  paths:
    campaigns: "marketing/campaigns/"
    playbook: "marketing/PLAYBOOK.md"
    competitors: "marketing/competitors.md"
    examples: "marketing/examples/"

  hypeman:
    passive_version_check: true
```

## Field reference

### `marketing.profile`

Which brand profile applies. Profiles live in
`.claude/plugins/hypeman/profiles/<key>.yaml` and carry channel defaults,
cadence baselines, voice starters, agent hints, and known gotchas
specific to the brand category.

v0.1 ships `dev-tool` only. Use `custom` if no shipped profile fits;
agents will skip the profile-specific hints and rely on what's in the
manifest + voice file.

### `marketing.brand.voice_file` and `style_file`

Paths (project-relative) to the voice and style files. Always
`marketing/VOICE.md` and `marketing/STYLE.md` for bootstrapped projects;
custom locations supported but unusual.

### `marketing.brand.do_not_say`

Hard blocklist of words/phrases. Brand-reviewer treats any occurrence as
a blocker. Populated by `/voice-define` and edited directly.

### `marketing.brand.house_examples`

List of paths or URLs to canonical brand exemplars. Copywriter reads
these on every run; they ground the voice in actual artifacts, not just
declared rules.

### `marketing.audiences.path` and `primary`

`path` is the directory under which all ICP files live. `primary` is the
path to the single most-important ICP file — strategist defaults to this
ICP when the signal doesn't clearly map to another.

Multiple ICPs are supported; each lives at `<path>/<slug>.md`.

### `marketing.channels.enabled`

Which channels we actively publish to. Strategist won't propose a
distribution mix entry for a channel that isn't enabled. Per-channel
sub-blocks (`x`, `linkedin`, `blog`, `email`) only need to be populated
when the channel is in `enabled`.

### `marketing.channels.<channel>.token_env` and friends

**Env var names, never token values.** Hypeman never asks for or stores
token values — only the names of the env vars they're read from. Keeps
secrets out of the repo and out of agent transcripts.

### `marketing.channels.blog.requires_pr`

If `true` and cornerman is installed, blog posts ship through cornerman's
`implementer → pr-reviewer → merge` pipeline. The copywriter writes
`draft.md` in the campaign folder; the cornerman implementer commits the
final piece to `marketing.channels.blog.path` and opens a PR.

If cornerman isn't installed, this field is ignored and blog publishing
is manual (commit + push yourself).

### `marketing.analytics.backends`

Which analytics surfaces the `analyst` agent (v0.2) will query. v0.1
reads campaign metrics from a hand-edited `metrics.json` per campaign;
API integration lands in v0.2.

### `marketing.goals.primary_metric`

The single number that defines marketing success in `timeframe`. Common
values: `qualified_signups`, `waitlist_subs`, `demo_requests`,
`activated_users`, `monthly_active_repos`, `npm_downloads`,
`github_stars` (only if you're being honest with yourself about what
stars actually measure).

Empty `primary_metric` is a configuration smell — surface it. A campaign
brief written without a primary success metric is fundamentally a guess.

### `marketing.publish_policy.auto_publish`

Default `false` and stays that way unless you have a deliberate reason.
`true` lets `distributor` (v0.2) publish without explicit approval after
brand-reviewer clears. Strong recommendation: only set `true` after the
loop has run end-to-end with `false` for at least a month.

### `marketing.publish_policy.require_legal_check_when`

Topics that block until a `<!-- legal-cleared -->` marker is added to
the draft. Defaults: pricing claims, security claims, mentioning a
competitor by name. Add others as needed.

## Validation

`/hypeman doctor` checks the manifest. The schema version, the existence
of paths referenced (voice_file, ICPs, campaigns directory), and the
env-var presence (for enabled channels) are all surfaced as
pass/fail/with-fix-hint lines.
