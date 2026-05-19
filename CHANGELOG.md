# Changelog

All notable changes to hypeman are documented here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
semver.

## [Unreleased]

## [0.1.0] — 2026-05-18

Initial scaffold. The minimum useful slice — enough to bootstrap a project,
capture a brand voice, file a campaign brief, and draft + review content.

### Added

- **Plugin manifest** — `.claude-plugin/plugin.json`, version 0.1.0, proprietary license
- **Agents (3)**:
    - `strategist` — turns a signal + persona into a campaign brief
    - `copywriter` — drafts content for a brief in a named format (blog / x-thread / linkedin / email / landing-headline / demo-script)
    - `brand-reviewer` — voice + claim-defensibility + legal-flag gate before publish
- **Skills (4)**:
    - `/bootstrap-marketing` — one-time setup; writes the `marketing:` block into `.claude/project.yaml` and drops the `marketing/` directory
    - `/voice-define` — brand voice capture with three paths (from scratch, from existing examples, anchored to reference brands) and freely mixable
    - `/campaign-file` — strategist entry point; turns a signal into a `brief.md`
    - `/hypeman` — meta command (version, upgrade, info)
- **Profile**: `dev-tool` — engineering blog primary, HN + X dev community, code-first hooks
- **Templates**: `VOICE.md`, `STYLE.md`, `PLAYBOOK.md`, `ICP.md`, `BRIEF.md`, manifest block, CLAUDE.md managed section
- **Library**: `lib/telemetry.sh` — mirrors cornerman's schema so events from both plugins land in the same `.claude/loop-events.jsonl`
- **Docs**: manifest schema, voice bootstrap, campaign loop, publish policy

### Known gaps (slated for v0.2+)

- `signal-scout`, `content-architect`, `distributor`, `analyst`, `playbook-updater` agents
- API integration for analytics ingestion — v0.1 uses manual `metrics.json` per campaign
- `/loop` integration for scheduled cadence
- Profiles beyond `dev-tool` (early-stage-saas, consumer-app, b2b-enterprise, personal-brand)
- `scripts/new-agent.sh`, `scripts/new-skill.sh`, `scripts/new-profile.sh`, `scripts/validate.sh`, `scripts/release.sh`
