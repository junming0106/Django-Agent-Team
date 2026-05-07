#!/usr/bin/env bash
# Django / Next.js AI Agent Team — 安裝腳本
# 使用方式：在你的 Django 或 Next.js 專案根目錄執行
#   curl -fsSL https://raw.githubusercontent.com/OWNER/REPO/main/install.sh | bash
#
# 或下載後執行：
#   bash install.sh

set -e

REPO="${REPO:-OWNER/django-agent-team}"   # ← 安裝後請將 OWNER 改成你的 GitHub 帳號
BRANCH="${BRANCH:-main}"
BASE_URL="${BASE_URL:-https://raw.githubusercontent.com/${REPO}/${BRANCH}/template}"
FORCE="${AGENT_TEAM_FORCE:-0}"
DOCKER_CHOICE="${AGENT_TEAM_DOCKER:-ask}"

# 顏色
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "🤖 Django / Next.js AI Agent Team 安裝程式"
echo "================================"
echo ""

IS_DJANGO=0
IS_NEXT=0

if [ -f "manage.py" ]; then
  IS_DJANGO=1
fi

if [ -f "package.json" ] && grep -q '"next"' package.json; then
  IS_NEXT=1
fi

# 確認在支援的專案根目錄
if [ "$IS_DJANGO" -eq 0 ] && [ "$IS_NEXT" -eq 0 ]; then
  echo -e "${RED}❌ 錯誤：找不到 Django manage.py 或 Next.js package.json${NC}"
  echo "   請在 Django 或 Next.js 專案根目錄執行這個腳本。"
  exit 1
fi

if [ "$IS_DJANGO" -eq 1 ]; then
  echo -e "${GREEN}✅ 偵測到 Django 專案${NC}"
fi
if [ "$IS_NEXT" -eq 1 ]; then
  echo -e "${GREEN}✅ 偵測到 Next.js 專案${NC}"
fi
echo ""

# 建立目錄結構
echo "📁 建立目錄結構..."
mkdir -p .claude/agents
mkdir -p .claude/commands
mkdir -p .claude/memory
mkdir -p .github/workflows
mkdir -p scripts

# 下載函式
download_file() {
  local src="$1"
  local dst="$2"
  local mode="${3:-skip}"

  if [ -f "$dst" ] && [ "$FORCE" != "1" ] && [ "$mode" != "overwrite" ]; then
    echo -e "   ${YELLOW}↷${NC} ${dst} 已存在，跳過"
    return 0
  fi

  if curl -fsSL "${BASE_URL}/${src}" -o "${dst}" 2>/dev/null; then
    echo -e "   ${GREEN}✓${NC} ${dst}"
  else
    echo -e "   ${RED}✗${NC} ${dst} （下載失敗）"
  fi
}

# 下載主要檔案
echo ""
echo "📥 下載 Agent 設定檔..."

download_file "CLAUDE.md" "CLAUDE.md"
download_file "AGENTS.md" "AGENTS.md"

download_file ".claude/agents/architect.md" ".claude/agents/architect.md"
download_file ".claude/agents/dev.md"       ".claude/agents/dev.md"
download_file ".claude/agents/qa.md"        ".claude/agents/qa.md"
download_file ".claude/agents/security.md"  ".claude/agents/security.md"
download_file ".claude/agents/pr.md"        ".claude/agents/pr.md"

download_file ".claude/commands/new-feature.md" ".claude/commands/new-feature.md"
download_file ".claude/commands/debug.md"       ".claude/commands/debug.md"
download_file ".claude/commands/ship.md"        ".claude/commands/ship.md"
download_file ".claude/commands/review-ci.md"   ".claude/commands/review-ci.md"
download_file ".claude/commands/setup.md"       ".claude/commands/setup.md"
download_file ".claude/commands/docker-local.md" ".claude/commands/docker-local.md"
download_file ".claude/commands/dev-log.md"     ".claude/commands/dev-log.md"
download_file ".claude/commands/ui-check.md"    ".claude/commands/ui-check.md"

download_file "scripts/agent-doctor.sh"        "scripts/agent-doctor.sh"
download_file "scripts/agent-test.sh"          "scripts/agent-test.sh"
download_file "scripts/agent-ci-debug.sh"      "scripts/agent-ci-debug.sh"
download_file "scripts/agent-browser-debug.sh" "scripts/agent-browser-debug.sh"
download_file "scripts/agent-docker-local.sh"  "scripts/agent-docker-local.sh"
download_file "scripts/agent-devlog.sh"        "scripts/agent-devlog.sh"
download_file "scripts/agent-screenshot.sh"    "scripts/agent-screenshot.sh"
chmod +x scripts/agent-*.sh 2>/dev/null || true

should_init_docker() {
  case "$DOCKER_CHOICE" in
    1|yes|YES|true|TRUE)
      return 0
      ;;
    0|no|NO|false|FALSE)
      return 1
      ;;
  esac

  if [ -r /dev/tty ] && [ -w /dev/tty ]; then
    echo ""
    echo "🐳 Docker 本地開發環境"
    bash scripts/agent-docker-local.sh plan || true
    echo ""
    read -p "   是否現在建立 Dockerfile / docker-compose.yml？(y/N) " -n 1 -r < /dev/tty
    echo ""
    [[ $REPLY =~ ^[Yy]$ ]]
  else
    return 1
  fi
}

if [ -x "scripts/agent-docker-local.sh" ]; then
  if should_init_docker; then
    echo ""
    echo "🐳 建立 Docker 本地開發環境..."
    if bash scripts/agent-docker-local.sh init; then
      echo -e "   ${GREEN}✓${NC} Docker 本地環境已建立"
    else
      echo -e "   ${YELLOW}↷${NC} Docker 初始化失敗，請稍後手動執行 bash scripts/agent-docker-local.sh init"
    fi
  else
    echo -e "   ${YELLOW}↷${NC} Docker 本地環境未建立，可稍後執行 bash scripts/agent-docker-local.sh init"
  fi
fi

# 只在記憶檔案不存在時才下載（避免覆蓋已有的記憶）
for f in stack.md conventions.md ci.md development-log.md; do
  if [ ! -f ".claude/memory/${f}" ]; then
    download_file ".claude/memory/${f}" ".claude/memory/${f}"
  else
    echo -e "   ${YELLOW}↷${NC} .claude/memory/${f} 已存在，跳過"
  fi
done

# pytest.ini：只在 Django 專案且不存在時下載
if [ "$IS_DJANGO" -eq 1 ] && [ ! -f "pytest.ini" ] && [ ! -f "pyproject.toml" ]; then
  download_file "pytest.ini" "pytest.ini"
else
  echo -e "   ${YELLOW}↷${NC} pytest.ini 不需要或已存在，跳過"
fi

# GitHub Actions CI
if [ ! -f ".github/workflows/ci.yml" ]; then
  download_file ".github/workflows/ci.yml" ".github/workflows/ci.yml"
else
  echo -e "   ${YELLOW}↷${NC} .github/workflows/ci.yml 已存在，跳過"
fi

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✅ 安裝完成！${NC}"
echo ""
echo "📋 下一步："
echo ""
echo "  1. 用 Claude Code 或 Codex 開啟這個專案"
echo "     cd $(pwd)"
echo "     claude"
echo "     # 或 codex"
echo ""
echo "  2. 執行初始設定（自動偵測專案環境）"
echo "     /setup"
echo "     # 或 bash scripts/agent-doctor.sh"
echo ""
echo "  3. 開始開發第一個功能"
echo "     /new-feature <你的需求描述>"
echo ""
echo "📖 其他指令："
echo "   /debug <問題>   — 自動 debug"
echo "   /ship           — commit + 送 PR"
echo "   /review-ci      — 修復 CI 失敗"
echo "   /docker-local   — 規劃或建立 Docker 本地環境"
echo "   /dev-log        — 查看或新增開發紀錄"
echo "   /ui-check       — 擷取前端 UI 截圖並檢查"
echo "   bash scripts/agent-browser-debug.sh <URL> — Chrome DevTools Protocol 診斷"
echo "   bash scripts/agent-docker-local.sh init — 建立 Docker 本地開發環境"
echo "   bash scripts/agent-devlog.sh summary — 查看開發紀錄摘要"
echo "   bash scripts/agent-screenshot.sh <URL> — 擷取 desktop/mobile 截圖"
echo ""
