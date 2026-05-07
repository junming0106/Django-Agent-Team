#!/usr/bin/env bash
# Django / Next.js AI Agent Team diagnostic entrypoint.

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
is_django=0
is_next=0

if [ -f "manage.py" ]; then
  ok "Found manage.py"
  is_django=1
else
  warn "manage.py not found"
fi

if [ -f "package.json" ] && grep -q '"next"' package.json; then
  ok "Found Next.js package.json"
  is_next=1
elif [ -f "package.json" ]; then
  warn "package.json found, but Next.js dependency was not detected"
fi

if [ "$is_django" -eq 0 ] && [ "$is_next" -eq 0 ]; then
  fail "No supported project detected. Run from a Django root with manage.py or a Next.js root with package.json."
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
if [ "$is_django" -eq 1 ]; then
  python --version 2>&1 || fail "python is not available"
  python -m django --version 2>&1 || warn "Django import/version check failed"
  python -m pytest --version 2>&1 || warn "pytest is not available"
fi
if [ "$is_next" -eq 1 ]; then
  node --version 2>&1 || fail "node is not available"
  npm --version 2>&1 || fail "npm is not available"
  npm ls next --depth=0 2>&1 || warn "Next.js package check failed"
  npm ls tailwindcss --depth=0 2>&1 || warn "Tailwind CSS package check failed"
fi
git --version 2>&1 || warn "git is not available"
if command -v gh >/dev/null 2>&1; then
  gh --version 2>&1 | head -3
else
  warn "GitHub CLI is not available"
fi

if [ "$is_django" -eq 1 ]; then
  section "Django settings"
  if [ -n "${DJANGO_SETTINGS_MODULE:-}" ]; then
    printf "DJANGO_SETTINGS_MODULE=%s\n" "$DJANGO_SETTINGS_MODULE"
  else
    grep -R "DJANGO_SETTINGS_MODULE" manage.py config 2>/dev/null | head -5 || warn "Could not infer DJANGO_SETTINGS_MODULE"
  fi

  run_required "Django system check" python manage.py check
  run_optional "Migration file drift check" python manage.py makemigrations --check --dry-run
  run_optional "Pytest collection" python -m pytest --co -q
fi

if [ "$is_next" -eq 1 ]; then
  section "Tailwind CSS"
  if ls tailwind.config.* >/dev/null 2>&1; then
    ok "Found tailwind.config.*"
    ls tailwind.config.*
  else
    warn "tailwind.config.* not found"
  fi

  section "Next.js package scripts"
  if command -v node >/dev/null 2>&1; then
    node -e "const p=require('./package.json'); console.log(JSON.stringify(p.scripts || {}, null, 2))" 2>/dev/null || warn "Could not read package scripts"
  fi
  run_optional "Next.js lint" npm run lint --if-present
  run_optional "Next.js typecheck" npm run typecheck --if-present
  run_optional "Next.js test" npm run test --if-present
  run_optional "Next.js build" npm run build --if-present
fi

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
