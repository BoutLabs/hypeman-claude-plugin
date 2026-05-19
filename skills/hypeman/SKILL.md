---
name: hypeman
description: hypeman plugin housekeeping — version, upgrade, info. Use `/hypeman` with a subcommand (`upgrade`, `version`, `info`) to manage the installed plugin.
---

# /hypeman

Meta command for the hypeman plugin itself. Mirror of `/cornerman`. Five
subcommands; each is a small operation, not a full workflow.

## Subcommands

### `/hypeman version`

Print the currently installed version. Reads
`.claude/plugins/hypeman/version.txt`. If the file doesn't exist, the
install is broken — surface clearly.

### `/hypeman info`

Print a summary of what's installed:

- Plugin version (from `version.txt`)
- Agents available (list from `agents/*.md`)
- Skills available (list from `skills/*/SKILL.md`)
- Profiles shipped (list from `profiles/*.yaml`)
- Manifest status — whether `.claude/project.yaml` has a `marketing:` block,
  and which fields are populated vs. empty

### `/hypeman upgrade`

Check GitHub Releases for the newest tag of
`BoutLabs/hypeman-claude-plugin`. If a newer version exists:

1. Show the changelog delta from `CHANGELOG.md` between installed and latest
2. Ask for confirmation before pulling
3. On confirm: `git -C .claude/plugins/hypeman fetch && git checkout
   <tag>`
4. Re-render plugin-managed `CLAUDE.md` sections from the new templates
   (markers like `<!-- hypeman:campaign-loop:start -->`)
5. Leave project-owned content alone: `marketing/VOICE.md`,
   `marketing/STYLE.md`, `marketing/PLAYBOOK.md`, `marketing/icps/*`,
   `marketing/campaigns/*`

If the install isn't a git checkout (e.g., a tarball drop), surface that
upgrade can't run in-place and instruct the user to re-clone.

### `/hypeman doctor`

Quick health check. Surface any of:

- `.claude/plugins/hypeman/` exists and matches the version expected
- `.claude/project.yaml` exists and has a `marketing:` block
- `marketing/VOICE.md` exists and isn't empty
- At least one ICP under `marketing.audiences.path`
- All `marketing.channels.enabled` entries have their `*_env` vars present
  in the shell (don't print values, just whether they're set)
- `lib/telemetry.sh` is sourceable

Report one line per check, ✅ or ❌, with a one-line fix hint for each ❌.

### `/hypeman help`

Print this skill's usage summary — subcommand list with one-line descriptions.

## Default behavior (no subcommand)

If invoked as bare `/hypeman` with no subcommand, run `info` and then
prompt: "What would you like to do? (upgrade / doctor / help)"

## What this skill doesn't do

- Run any agents (use the agent-specific skills like `/campaign-file`)
- Modify `marketing/` content (project-owned)
- Install or remove other plugins
- Reach across multiple repos
