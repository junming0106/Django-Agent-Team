#!/usr/bin/env bash
# Append and inspect the shared development log for Claude/Codex agents.

set -euo pipefail

command="${1:-summary}"
shift || true

log_file="${DEVLOG_FILE:-.claude/memory/development-log.md}"
limit="${DEVLOG_LIMIT:-20}"

ensure_log() {
  mkdir -p "$(dirname "$log_file")"
  if [ ! -f "$log_file" ]; then
    cat > "$log_file" <<'EOF'
# Development Log

> 這個檔案記錄功能開發進度，讓使用者與 Agent 都能快速了解目前做到哪裡。
> 請保留在版本控制中，除非內容包含敏感資訊。

---

EOF
  fi
}

current_branch() {
  git branch --show-current 2>/dev/null || true
}

print_section() {
  local title="$1"
  local value="$2"

  printf "\n### %s\n\n" "$title"
  if [ -n "$value" ]; then
    printf "%s\n" "$value"
  else
    printf "%s\n" "(none)"
  fi
}

append_entry() {
  ensure_log

  local title="${DEVLOG_TITLE:-${1:-Untitled change}}"
  local status="${DEVLOG_STATUS:-in_progress}"
  local request="${DEVLOG_REQUEST:-$title}"
  local branch="${DEVLOG_BRANCH:-$(current_branch)}"
  local pr="${DEVLOG_PR:-}"
  local plan="${DEVLOG_PLAN:-}"
  local changed_files="${DEVLOG_CHANGED_FILES:-}"
  local tests="${DEVLOG_TESTS:-}"
  local notes="${DEVLOG_NOTES:-}"
  local followups="${DEVLOG_FOLLOWUPS:-}"
  local timestamp
  timestamp="$(date '+%Y-%m-%d %H:%M')"

  {
    printf "\n## %s - %s\n\n" "$timestamp" "$title"
    printf "Status: %s\n" "$status"
    printf "Branch: %s\n" "${branch:-unknown}"
    printf "PR: %s\n" "${pr:-none}"
    printf "Request: %s\n" "$request"
    print_section "Plan" "$plan"
    print_section "Changed Files" "$changed_files"
    print_section "Tests" "$tests"
    print_section "Notes" "$notes"
    print_section "Follow-ups" "$followups"
    printf "\n---\n"
  } >> "$log_file"

  echo "Appended development log entry: $title ($status)"
}

summary() {
  ensure_log
  echo "== Development log summary =="
  grep -n '^## ' "$log_file" | tail -n "$limit" || true
}

current() {
  ensure_log
  echo "== Current / unfinished development log entries =="
  awk '
    /^## / {
      heading=$0
      title=$0
      sub(/^## /, "", title)
      sub(/^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9][0-9]:[0-9][0-9] - /, "", title)
      current_title=title
      latest_heading[title]=heading
    }
    /^Status: / {
      status=$0
      sub(/^Status: /, "", status)
      latest_status[current_title]=status
    }
    END {
      count=0
      for (title in latest_status) {
        if (latest_status[title] !~ /^(completed|cancelled)$/) {
          print latest_heading[title]
          print "Status: " latest_status[title]
          print ""
          count++
        }
      }
      if (count == 0) {
        print "No unfinished development log entries."
      }
    }
  ' "$log_file"
}

show_recent() {
  ensure_log
  tail -n "${DEVLOG_TAIL:-160}" "$log_file"
}

usage() {
  cat <<'EOF'
Usage:
  bash scripts/agent-devlog.sh summary
  bash scripts/agent-devlog.sh current
  bash scripts/agent-devlog.sh show
  bash scripts/agent-devlog.sh append [title]
  bash scripts/agent-devlog.sh start [title]
  bash scripts/agent-devlog.sh complete [title]

Environment fields for append/start/complete:
  DEVLOG_TITLE
  DEVLOG_STATUS
  DEVLOG_REQUEST
  DEVLOG_PLAN
  DEVLOG_CHANGED_FILES
  DEVLOG_TESTS
  DEVLOG_NOTES
  DEVLOG_FOLLOWUPS
  DEVLOG_BRANCH
  DEVLOG_PR

Examples:
  DEVLOG_TITLE="user bookmarks" DEVLOG_STATUS="planned" DEVLOG_REQUEST="讓使用者收藏文章" bash scripts/agent-devlog.sh append
  DEVLOG_TITLE="user bookmarks" DEVLOG_STATUS="completed" DEVLOG_TESTS="12 passed" bash scripts/agent-devlog.sh complete
EOF
}

case "$command" in
  summary)
    summary
    ;;
  current)
    current
    ;;
  show)
    show_recent
    ;;
  append)
    append_entry "${1:-${DEVLOG_TITLE:-Untitled change}}"
    ;;
  start)
    DEVLOG_STATUS="${DEVLOG_STATUS:-planned}" append_entry "${1:-${DEVLOG_TITLE:-Untitled change}}"
    ;;
  complete)
    DEVLOG_STATUS="${DEVLOG_STATUS:-completed}" append_entry "${1:-${DEVLOG_TITLE:-Untitled change}}"
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
