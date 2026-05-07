#!/usr/bin/env bash
# Collect recent GitHub Actions failures for agent debugging.

set -euo pipefail

target="${1:-}"

if ! command -v gh >/dev/null 2>&1; then
  echo "FAIL GitHub CLI is not installed." >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "FAIL GitHub CLI is not authenticated. Run: gh auth login" >&2
  exit 1
fi

echo "== Recent workflow runs =="
gh run list --limit 5

if [ -n "$target" ]; then
  echo
  echo "== PR checks: $target =="
  gh pr checks "$target" || true
fi

echo
echo "== Failed logs =="
if [ -n "$target" ]; then
  run_id="$(gh run list --json databaseId,conclusion,event,headBranch --jq '.[] | select(.conclusion=="failure") | .databaseId' --limit 10 | head -1)"
else
  run_id="$(gh run list --json databaseId,conclusion --jq '.[] | select(.conclusion=="failure") | .databaseId' --limit 10 | head -1)"
fi

if [ -z "${run_id:-}" ]; then
  echo "No failed workflow run found in recent runs."
  exit 0
fi

echo "Using failed run: $run_id"
gh run view "$run_id" --log-failed | tail -200
