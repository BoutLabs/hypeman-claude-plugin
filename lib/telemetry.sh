#!/usr/bin/env bash
#
# Hypeman telemetry helper. Mirrors cornerman's schema so events from
# both plugins land in the same .claude/loop-events.jsonl when both are
# installed.
#
# Source into an agent's shell session:
#   . .claude/plugins/hypeman/lib/telemetry.sh
#
# Then emit events:
#   RUN_ID="$(telemetry_new_run_id)"
#   telemetry_emit start agent=strategist run_id="$RUN_ID"
#   ... work ...
#   telemetry_emit end agent=strategist run_id="$RUN_ID" outcome=filed brief=marketing/campaigns/2026-05-18-rust-perf/brief.md
#
# Schema (one JSON object per line):
#   ts            — ISO-8601 timestamp (UTC, with milliseconds)
#   event         — start | end | timeout | brief_filed | draft_written | review_posted | published | metric_pulled | custom
#   agent         — agent or skill name (e.g., "strategist", "copywriter", "brand-reviewer")
#   run_id        — opaque sortable ID; pair start/end events
#   brief         — path to brief.md (optional)
#   draft         — path to draft.md (optional)
#   campaign      — campaign slug (optional)
#   outcome       — string, free-form on `end` events (filed | drafted | clear | block | suggestions | published | error)
#   parent_run_id — set when a parent agent spawned this as a subagent
#   ...           — any additional kv= pairs the caller supplies
#
# Output is .gitignored; see .gitignore.
#
# Coexistence with cornerman: if cornerman's telemetry.sh is already
# sourced in the same shell, hypeman's helper writes to the same file
# (same env var resolution); the schemas are compatible by design.

# Resolve project root: env override → cwd
_TELEMETRY_PROJECT_ROOT="${HYPEMAN_PROJECT_ROOT:-${CORNERMAN_PROJECT_ROOT:-$(pwd)}}"
_TELEMETRY_FILE="${HYPEMAN_TELEMETRY_FILE:-${CORNERMAN_TELEMETRY_FILE:-$_TELEMETRY_PROJECT_ROOT/.claude/loop-events.jsonl}}"

# Generate a new run_id: <UTC date-time>-<6 hex chars>. Sortable lexicographically.
telemetry_new_run_id() {
  local ts hex
  ts="$(date -u +%Y%m%dT%H%M%S)"
  if command -v openssl >/dev/null 2>&1; then
    hex="$(openssl rand -hex 3)"
  else
    hex="$(printf '%06x' "$RANDOM$RANDOM" | head -c 6)"
  fi
  printf '%s-%s' "$ts" "$hex"
}

# Internal: ISO-8601 timestamp with milliseconds, UTC.
_telemetry_now() {
  python3 -c 'import datetime; print(datetime.datetime.utcnow().isoformat(timespec="milliseconds") + "Z")'
}

# Internal: ensure the directory exists before append.
_telemetry_ensure_dir() {
  mkdir -p "$(dirname "$_TELEMETRY_FILE")"
}

# telemetry_emit <event> [key=value ...]
#
# Builds a JSON object with `ts` + `event` + each kv pair, and appends one
# line to the telemetry file. kv values may contain spaces; quoting via
# shell is enough since we serialize through python.
telemetry_emit() {
  local event="${1:-}"
  shift || true
  [[ -n "$event" ]] || { echo "telemetry_emit: missing event arg" >&2; return 2; }

  _telemetry_ensure_dir

  # Pass kv pairs to python via env to avoid argv quoting hell.
  TELEMETRY_KV="$(printf '%s\n' "$@")" \
  TELEMETRY_EVENT="$event" \
  TELEMETRY_TS="$(_telemetry_now)" \
  python3 <<'PY' >> "$_TELEMETRY_FILE"
import json, os, sys
out = {"ts": os.environ["TELEMETRY_TS"], "event": os.environ["TELEMETRY_EVENT"]}
for line in os.environ.get("TELEMETRY_KV", "").splitlines():
    if not line: continue
    if "=" not in line:
        out.setdefault("_unparsed", []).append(line)
        continue
    k, v = line.split("=", 1)
    if v.isdigit():
        out[k] = int(v)
    elif v in ("true", "false"):
        out[k] = (v == "true")
    else:
        out[k] = v
print(json.dumps(out))
PY
}

# Convenience: emit a structured campaign-state-change event.
telemetry_emit_campaign() {
  local stage="${1:-}" campaign="${2:-}" outcome="${3:-}"
  telemetry_emit campaign_state \
    "stage=$stage" \
    "campaign=$campaign" \
    "outcome=$outcome"
}
