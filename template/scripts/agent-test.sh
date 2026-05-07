#!/usr/bin/env bash
# Shared Django test runner for Claude and Codex agents.

set -euo pipefail

mode="${1:-quick}"

if [ ! -f "manage.py" ]; then
  echo "FAIL manage.py not found. Run from the Django project root." >&2
  exit 1
fi

run_check() {
  python manage.py check
}

run_migration_check() {
  python manage.py makemigrations --check --dry-run
}

run_pytest_quick() {
  python -m pytest --tb=short -q
}

run_pytest_changed() {
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "WARN not a git repository; falling back to quick pytest" >&2
    run_pytest_quick
    return
  fi

  changed="$(git diff --name-only HEAD 2>/dev/null | grep -E '(^tests/|/tests/|test_.*\.py$|_test\.py$)' || true)"
  if [ -n "$changed" ]; then
    python -m pytest --tb=short -q $changed
  else
    echo "No changed test files detected; running full quick pytest."
    run_pytest_quick
  fi
}

run_lint() {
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

case "$mode" in
  quick)
    run_check
    run_migration_check
    run_pytest_quick
    ;;
  all)
    run_check
    run_migration_check
    run_pytest_quick
    run_lint
    ;;
  changed)
    run_check
    run_pytest_changed
    ;;
  lint)
    run_lint
    ;;
  check)
    run_check
    run_migration_check
    ;;
  *)
    echo "Usage: bash scripts/agent-test.sh [quick|all|changed|lint|check]" >&2
    exit 2
    ;;
esac
