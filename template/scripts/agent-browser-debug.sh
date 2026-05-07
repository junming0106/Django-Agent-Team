#!/usr/bin/env bash
# Browser diagnostics through Chrome DevTools Protocol discovery endpoints.

set -euo pipefail

target_url="${1:-}"
cdp_url="${CHROME_CDP_URL:-http://127.0.0.1:9222}"

if ! command -v curl >/dev/null 2>&1; then
  echo "FAIL curl is required." >&2
  exit 1
fi

echo "== Chrome DevTools Protocol =="
if ! curl -fsS "$cdp_url/json/version" >/tmp/agent-team-cdp-version.json 2>/dev/null; then
  echo "FAIL Chrome DevTools Protocol is not reachable at $cdp_url" >&2
  echo
  echo "Start Chrome with remote debugging, then rerun this script:"
  echo "macOS:"
  echo "/Applications/Google\\ Chrome.app/Contents/MacOS/Google\\ Chrome --remote-debugging-port=9222 --user-data-dir=/tmp/agent-team-chrome"
  echo
  echo "Linux:"
  echo "google-chrome --remote-debugging-port=9222 --user-data-dir=/tmp/agent-team-chrome"
  exit 1
fi

cat /tmp/agent-team-cdp-version.json
echo

if [ -n "$target_url" ]; then
  echo "== Open target tab =="
  curl -fsS -X PUT "$cdp_url/json/new?$target_url" || true
  echo
fi

echo "== Open pages =="
curl -fsS "$cdp_url/json/list" | python -m json.tool

echo
echo "For console/network inspection, connect your agent's Chrome DevTools MCP or browser tool to:"
echo "$cdp_url"
