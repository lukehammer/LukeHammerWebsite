#!/usr/bin/env bash
# Writes build-info.json (when the code last changed, when it was deployed, last 5 changes) for the
# "last updated" footer. Run from the repo root after "Publish Client".
#
# Inputs (environment, never inlined into shell by the workflow):
#   PR_NUMBER, PR_TITLE, PR_HEAD_SHA  only on pull request runs (preview sites)
#   GITHUB_REPOSITORY                 owner/name, for commit links
#   BUILD_INFO_OUT                    output path (default client-publish/wwwroot/build-info.json)
# Everything comes from public git history. No secrets.
# Usage: scripts/write-build-info.sh [--self-test]
set -euo pipefail

export LC_ALL=C.UTF-8
PACIFIC=America/Los_Angeles
# Some minimal environments (e.g. Git Bash on Windows) have no time zone database; PST8PDT has the same US rules.
if [ "$(TZ=$PACIFIC date -d @1768509000 +%Z)" != "PST" ]; then PACIFIC=PST8PDT; fi
MAX_DESC=80

# Epoch seconds -> "Dec 1, 2026 9:42 PM" in Pacific time (PST/PDT switch on their own).
format_pacific() { TZ=$PACIFIC date -d "@$1" '+%b %-d, %Y %-I:%M %p'; }
format_utc() { date -u -d "@$1" '+%Y-%m-%dT%H:%M:%SZ'; }

# Trims to about 80 characters, after dropping a trailing " (preview)" / " (preview only)" (any case).
trim_desc() {
  local s
  s=$(printf '%s' "$1" | sed -E 's/[[:space:]]*\((preview|preview only)\)[[:space:]]*$//I')
  if [ "${#s}" -gt "$MAX_DESC" ]; then s="${s:0:$((MAX_DESC - 1))}…"; fi
  printf '%s' "$s"
}

# Description of one commit: the PR title for merge commits (first non-empty body line), else the subject.
describe_commit() {
  local sha="$1" parents subject body
  parents=$(git log -1 --format=%P "$sha" | wc -w)
  subject=$(git log -1 --format=%s "$sha")
  if [ "$parents" -gt 1 ]; then
    body=$(git log -1 --format=%b "$sha" | sed -e 's/\r$//' | grep -m1 -v '^[[:space:]]*$' || true)
    if [ -n "$body" ]; then subject="$body"; fi
  fi
  trim_desc "$subject"
}

self_test() {
  local fail=0 got
  check() { if [ "$2" != "$3" ]; then echo "FAIL $1: expected '$3' got '$2'"; fail=1; else echo "ok   $1: $2"; fi; }
  # 2026-01-15 20:30:00 UTC is 12:30 PM PST (UTC-8)
  got=$(format_pacific "$(date -u -d '2026-01-15 20:30:00' +%s)"); check "winter PST" "$got" "Jan 15, 2026 12:30 PM"
  # 2026-07-15 20:30:00 UTC is 1:30 PM PDT (UTC-7)
  got=$(format_pacific "$(date -u -d '2026-07-15 20:30:00' +%s)"); check "summer PDT" "$got" "Jul 15, 2026 1:30 PM"
  # Early UTC next day is still the previous Pacific evening
  got=$(format_pacific "$(date -u -d '2026-12-02 05:42:00' +%s)"); check "evening before UTC midnight" "$got" "Dec 1, 2026 9:42 PM"
  got=$(trim_desc "$(printf 'x%.0s' $(seq 1 100))"); check "trim length" "${#got}" "80"
  got=$(trim_desc "Footer on every page (preview)"); check "strip (preview)" "$got" "Footer on every page"
  got=$(trim_desc "Footer on every page (Preview Only)"); check "strip (preview only), any case" "$got" "Footer on every page"
  got=$(trim_desc "Preview pages stay (previewed) here"); check "keep other text" "$got" "Preview pages stay (previewed) here"
  exit "$fail"
}

if [ "${1:-}" = "--self-test" ]; then self_test; fi

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

repo="${GITHUB_REPOSITORY:-lukehammer/LukeHammerWebsite}"
out="${BUILD_INFO_OUT:-client-publish/wwwroot/build-info.json}"
pr_number="${PR_NUMBER:-}"
head="${PR_HEAD_SHA:-HEAD}"
if [ -n "$pr_number" ] && ! [[ "$pr_number" =~ ^[0-9]+$ ]]; then echo "PR_NUMBER must be a number" >&2; exit 1; fi

commit=$(git rev-parse "$head")
changed=$(git log -1 --format=%ct "$commit")
description=$(describe_commit "$commit")
preview=false
if [ -n "$pr_number" ]; then
  preview=true
  if [ -n "${PR_TITLE:-}" ]; then description=$(trim_desc "$PR_TITLE"); fi
fi
deployed=$(date -u +%s)
base="https://github.com/$repo/commit"

recent="[]"
while IFS= read -r sha; do
  [ -n "$sha" ] || continue
  item=$(jq -n \
    --arg short "${sha:0:7}" --arg url "$base/$sha" \
    --arg desc "$(describe_commit "$sha")" \
    --arg when "$(format_pacific "$(git log -1 --format=%ct "$sha")")" \
    '{shortCommit:$short, commitUrl:$url, description:$desc, changedPacific:$when}')
  recent=$(jq -c --argjson i "$item" '. + [$i]' <<<"$recent")
done < <(git log --first-parent -5 --format=%H "$commit")

mkdir -p "$(dirname "$out")"
jq -n \
  --arg commit "$commit" --arg short "${commit:0:7}" --arg url "$base/$commit" \
  --arg desc "$description" \
  --arg cu "$(format_utc "$changed")" --arg cp "$(format_pacific "$changed")" \
  --arg du "$(format_utc "$deployed")" --arg dp "$(format_pacific "$deployed")" \
  --argjson preview "$preview" --arg pr "$pr_number" --argjson recent "$recent" \
  '{commit:$commit, shortCommit:$short, commitUrl:$url, description:$desc,
    codeChangedUtc:$cu, codeChangedPacific:$cp, deployedUtc:$du, deployedPacific:$dp,
    preview:$preview, pullRequestNumber:(if $pr == "" then null else ($pr|tonumber) end),
    recent:$recent}' > "$out"
echo "Wrote $out"
