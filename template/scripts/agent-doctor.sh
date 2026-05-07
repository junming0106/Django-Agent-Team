#!/usr/bin/env bash
# Django AI Agent Team diagnostic entrypoint.

set -u

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

status=0

section() {
  printf "\n%s\n" "== $1 =="
}

ok() {
  printf "%b\n" "${GREEN}OK${NC} $1"
}

warn() {
  printf "%b\n" "${YELLOW}WARN${NC} $1"
}

fail() {
  printf "%b\n" "${RED}FAIL${NC} $1"
  status=1
}

run_required() {
  local label="$1"
  shift
  section "$label"
  if "$@"; then
    ok "$label"
  else
    fail "$label"
  fi
}

run_optional() {
  local label="$1"
  shift
  section "$label"
  if "$@"; then
    ok "$label"
  else
    warn "$label"
  fi
}

section "Project"
if [ -f "manage.py" ]; then
  ok "Found manage.py"
else
  fail "manage.py not found. Run this script from the Django project root."
  exit "$status"
fi

if [ -d ".venv" ]; then
  ok "Virtualenv candidate: .venv"
elif [ -d "venv" ]; then
  ok "Virtualenv candidate: venv"
else
  warn "No .venv/ or venv/ directory found"
fi

section "Tool versions"
python --version 2>&1 || fail "python is not available"
python -m django --version 2>&1 || warn "Django import/version check failed"
python -m pytest --version 2>&1 || warn "pytest is not available"
git --version 2>&1 || warn "git is not available"
if command -v gh >/dev/null 2>&1; then
  gh --version 2>&1 | head -3
else
  warn "GitHub CLI is not available"
fi

section "Settings"
if [ -n "${DJANGO_SETTINGS_MODULE:-}" ]; then
  printf "DJANGO_SETTINGS_MODULE=%s\n" "$DJANGO_SETTINGS_MODULE"
else
  grep -R "DJANGO_SETTINGS_MODULE" manage.py config 2>/dev/null | head -5 || warn "Could not infer DJANGO_SETTINGS_MODULE"
fi

run_required "Django system check" python manage.py check
run_optional "Migration file drift check" python manage.py makemigrations --check --dry-run
run_optional "Pytest collection" python -m pytest --co -q

section "Chrome DevTools Protocol"
cdp_url="${CHROME_CDP_URL:-http://127.0.0.1:9222}"
if command -v curl >/dev/null 2>&1 && curl -fsS "$cdp_url/json/version" >/tmp/agent-team-chrome-version.json 2>/dev/null; then
  ok "Chrome DevTools Protocol reachable at $cdp_url"
  cat /tmp/agent-team-chrome-version.json
else
  warn "Chrome DevTools Protocol not reachable at $cdp_url"
  printf "%s\n" "Start Chrome with remote debugging when browser-level debug is needed:"
  printf "%s\n" "macOS: /Applications/Google\\ Chrome.app/Contents/MacOS/Google\\ Chrome --remote-debugging-port=9222 --user-data-dir=/tmp/agent-team-chrome"
  printf "%s\n" "Linux: google-chrome --remote-debugging-port=9222 --user-data-dir=/tmp/agent-team-chrome"
fi

exit "$status"
