#!/usr/bin/env bash
# Shared Django / Next.js test runner for Claude and Codex agents.

set -euo pipefail

mode="${1:-quick}"

is_django=0
is_next=0

if [ -f "manage.py" ]; then
  is_django=1
fi

if [ -f "package.json" ] && grep -q '"next"' package.json; then
  is_next=1
fi

if [ "$is_django" -eq 0 ] && [ "$is_next" -eq 0 ]; then
  echo "FAIL no supported project detected. Run from a Django or Next.js project root." >&2
  exit 1
fi

run_django_check() {
  python manage.py check
}

run_django_migration_check() {
  python manage.py makemigrations --check --dry-run
}

run_django_pytest_quick() {
  python -m pytest --tb=short -q
}

run_django_pytest_changed() {
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "WARN not a git repository; falling back to quick pytest" >&2
    run_django_pytest_quick
    return
  fi

  changed="$(git diff --name-only HEAD 2>/dev/null | grep -E '(^tests/|/tests/|test_.*\.py$|_test\.py$)' || true)"
  if [ -n "$changed" ]; then
    python -m pytest --tb=short -q $changed
  else
    echo "No changed test files detected; running full quick pytest."
    run_django_pytest_quick
  fi
}

run_django_lint() {
  if python -m flake8 --version >/dev/null 2>&1; then
    python -m flake8 . \
      --max-line-length=120 \
      --exclude=migrations,venv,.venv,node_modules,__pycache__ \
      --count \
      --statistics
  else
    echo "WARN flake8 is not installed; skipping lint." >&2
  fi
}

run_next_script() {
  local script="$1"
  if ! command -v npm >/dev/null 2>&1; then
    echo "FAIL npm is not available." >&2
    exit 1
  fi
  npm run "$script" --if-present
}

run_next_check() {
  run_next_script lint
  run_next_script typecheck
}

run_next_quick() {
  run_next_script lint
  run_next_script typecheck
  run_next_script test
  run_next_script build
}

run_next_changed() {
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "WARN not a git repository; falling back to quick Next.js checks" >&2
    run_next_quick
    return
  fi

  changed="$(git diff --name-only HEAD 2>/dev/null | grep -E '\.(test|spec)\.(js|jsx|ts|tsx)$' || true)"
  if [ -n "$changed" ]; then
    npm run test --if-present -- $changed
  else
    echo "No changed Next.js test files detected; running quick checks."
    run_next_quick
  fi
}

run_check() {
  if [ "$is_django" -eq 1 ]; then
    run_django_check
    run_django_migration_check
  fi
  if [ "$is_next" -eq 1 ]; then
    run_next_check
  fi
}

run_quick() {
  if [ "$is_django" -eq 1 ]; then
    run_django_check
    run_django_migration_check
    run_django_pytest_quick
  fi
  if [ "$is_next" -eq 1 ]; then
    run_next_quick
  fi
}

run_changed() {
  if [ "$is_django" -eq 1 ]; then
    run_django_check
    run_django_pytest_changed
  fi
  if [ "$is_next" -eq 1 ]; then
    run_next_changed
  fi
}

run_lint() {
  if [ "$is_django" -eq 1 ]; then
    run_django_lint
  fi
  if [ "$is_next" -eq 1 ]; then
    run_next_script lint
  fi
}

case "$mode" in
  quick)
    run_quick
    ;;
  all)
    run_quick
    run_lint
    ;;
  changed)
    run_changed
    ;;
  lint)
    run_lint
    ;;
  check)
    run_check
    ;;
  *)
    echo "Usage: bash scripts/agent-test.sh [quick|all|changed|lint|check]" >&2
    exit 2
    ;;
esac
