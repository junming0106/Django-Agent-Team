# 🤖 Django / Next.js AI Agent Team

專為 Django 與 Next.js 專案設計的 Claude Code / Codex AI 工程團隊。
一行指令安裝，讓 AI 自動開發功能、測試、debug、調用 Chrome DevTools Protocol、送 PR。

收到使用者需求時，Agent 會先與使用者來回確認適合的框架，再從 **Django** 或 **Next.js** 中選擇合適技術棧進行開發；前端樣式預設使用 **Tailwind CSS**，JSON API 預設使用一致 response envelope。

預設 API 格式：

```json
{
  "success": true,
  "data": {},
  "meta": {}
}
```

錯誤格式：

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "輸入資料不正確",
    "details": {}
  }
}
```

## 架構

基於 [LangChain Context Engineering](https://www.langchain.com/blog/context-engineering-for-agents) 的四策略設計：

```
你的需求
    │
    ▼
框架選擇（Django / Next.js）
    │
    ▼
Orchestrator (CLAUDE.md / AGENTS.md)
    │
    ├── 🏗️  Architect Agent  → 技術規劃、model / route / component 設計
    ├── 💻  Dev Agent        → 實作、migration / API / UI、自動修復
    ├── 🔍  QA Agent         → pytest / npm scripts、debug、補測試
    ├── 🛡️  Security Agent   → 資安防護、權限/API/secrets 審查
    └── 📬  PR Agent         → git branch、commit、開 PR
```

每個 agent 有獨立的 context window，透過 LangGraph Isolate 策略避免互相干擾。
Claude 會讀 `CLAUDE.md`，Codex 會讀 `AGENTS.md`；兩者共用同一份 memory 與 scripts，避免流程分叉。

## 安裝

在你的 Django 專案根目錄（有 `manage.py`）或 Next.js 專案根目錄（有含 `next` dependency 的 `package.json`）執行：

```bash
curl -fsSL https://raw.githubusercontent.com/OWNER/django-agent-team/main/install.sh | bash
```

> 將 `OWNER` 替換成你的 GitHub 帳號名稱。

安裝時若是互動式終端，會詢問是否立即建立 Docker 本地開發環境。
自動化安裝可用環境變數控制：

```bash
curl -fsSL https://raw.githubusercontent.com/OWNER/django-agent-team/main/install.sh | AGENT_TEAM_DOCKER=1 bash
curl -fsSL https://raw.githubusercontent.com/OWNER/django-agent-team/main/install.sh | AGENT_TEAM_DOCKER=0 bash
```

安裝後會建立以下結構（不會覆蓋你現有的檔案）：

若你要強制更新已存在的模板檔，可改用：

```bash
curl -fsSL https://raw.githubusercontent.com/OWNER/django-agent-team/main/install.sh | AGENT_TEAM_FORCE=1 bash
```

```
your-django-or-next-project/
├── CLAUDE.md                        ← Orchestrator 設定
├── AGENTS.md                        ← Codex Orchestrator 設定
├── pytest.ini                       ← Django pytest 設定（Django 專案且不存在才建立）
├── scripts/
│   ├── agent-doctor.sh              ← 環境、pytest / npm、gh、Chrome CDP 診斷
│   ├── agent-test.sh                ← Django check / pytest 或 Next.js npm scripts 共用入口
│   ├── agent-ci-debug.sh            ← 讀取 GitHub Actions 失敗 log
│   ├── agent-browser-debug.sh       ← Chrome DevTools Protocol 診斷
│   ├── agent-docker-local.sh        ← Docker 本地開發環境規劃/建立
│   ├── agent-devlog.sh              ← 開發紀錄讀寫
│   └── agent-screenshot.sh          ← 前端 UI 截圖驗證
├── .claude/
│   ├── agents/
│   │   ├── architect.md
│   │   ├── dev.md
│   │   ├── qa.md
│   │   ├── security.md
│   │   └── pr.md
│   ├── commands/
│   │   ├── new-feature.md
│   │   ├── debug.md
│   │   ├── ship.md
│   │   ├── review-ci.md
│   │   ├── setup.md
│   │   ├── docker-local.md
│   │   ├── dev-log.md
│   │   └── ui-check.md
│   └── memory/
│       ├── stack.md                 ← 專案環境（Agent 自動填寫）
│       ├── conventions.md           ← 編碼慣例（Agent 自動學習）
│       ├── ci.md                    ← CI 設定說明
│       └── development-log.md       ← 功能開發紀錄
└── .github/
    └── workflows/
        └── ci.yml                   ← GitHub Actions（若不存在才建立，支援 Django / Next.js 條件式流程）
```

## 初始設定

Claude Code 使用者安裝完成後，在專案中執行：

```
/setup
```

Agent 會自動偵測你的專案框架並填寫記憶檔案：

- Django：版本、虛擬環境、app 結構、settings module。
- Next.js：版本、Node 版本、App Router / Pages Router、Tailwind CSS、package scripts、主要元件結構。

若用 Codex，先執行：

```bash
bash scripts/agent-doctor.sh
```

再要求 Codex 根據診斷結果更新 `.claude/memory/stack.md` 與 `.claude/memory/ci.md`。

## 使用方式

### 開發新功能

```
/new-feature 讓使用者可以收藏文章，並在個人頁面看到收藏列表
```

Agent 會自動走完完整流程：

```
⏳ Phase 1：確認需求與框架...
✅ Phase 1：已與使用者確認選 Django（需要資料模型、登入權限與 CRUD）
✅ Phase 2：技術規劃 → 新增 Bookmark model，2 個 URL，1 個 CBV
✅ Phase 3：實作 → 5 個檔案，migration 執行完畢
✅ Phase 4：測試 → 12 passed, 0 failed
✅ Phase 5：Security Review → 通過
✅ Phase 6：PR #8 已送出 → https://github.com/.../pull/8
📝 Development Log 已更新 → .claude/memory/development-log.md
```

若需求較適合 Next.js，流程會改成規劃 route、component、API / Server Action、state 與 npm scripts 驗證。

### 開發紀錄

每個新功能會寫入 `.claude/memory/development-log.md`，讓使用者與下一個 Agent 知道目前做到哪裡。

Claude Code 可使用：

```
/dev-log summary
/dev-log current
/dev-log show
```

也可直接呼叫腳本：

```bash
bash scripts/agent-devlog.sh summary
bash scripts/agent-devlog.sh current
bash scripts/agent-devlog.sh show
```

`/new-feature` 會在需求確認、框架選擇、技術規劃、實作、測試、PR 完成後補紀錄；`/ship` 也會在送出 PR 後補上測試與 PR link。

### 自動 Debug

```
/debug pytest 跑到 test_bookmark_view 時出現 404
/debug CI 失敗，不知道哪裡錯了
/debug Next.js build 出現 hydration error
```

可直接呼叫腳本：

```bash
bash scripts/agent-test.sh quick
bash scripts/agent-ci-debug.sh
```

### Chrome DevTools Debug

若要讓 Agent 針對瀏覽器、console、network、前端錯誤做診斷，先用 remote debugging 啟動 Chrome。

macOS：

```bash
/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome \
  --remote-debugging-port=9222 \
  --user-data-dir=/tmp/agent-team-chrome
```

Linux：

```bash
google-chrome \
  --remote-debugging-port=9222 \
  --user-data-dir=/tmp/agent-team-chrome
```

然後執行：

```bash
bash scripts/agent-browser-debug.sh http://127.0.0.1:8000/
```

腳本會確認 Chrome DevTools Protocol 是否可連線、列出目前 tabs，並提供給 Claude/Codex 的 browser 或 MCP tool 使用。

### UI 截圖驗證

當功能包含 template / CSS / JS / 前端互動，或使用者提供參考截圖要求 Agent 刻版時，執行：

若尚未啟動本地服務，先依框架啟動：

```bash
# Django
python manage.py runserver 127.0.0.1:8000

# Next.js
npm run dev -- --hostname 127.0.0.1 --port 3000
```

```bash
bash scripts/agent-screenshot.sh http://127.0.0.1:8000/ home
```

若有參考截圖：

```bash
SCREENSHOT_REFERENCE=docs/reference.png \
bash scripts/agent-screenshot.sh http://127.0.0.1:8000/dashboard dashboard
```

可指定必須出現在頁面的文字：

```bash
SCREENSHOT_REQUIRE_TEXT="Dashboard,Save" \
bash scripts/agent-screenshot.sh http://127.0.0.1:8000/dashboard dashboard
```

輸出會放在 `.agent-artifacts/screenshots/<timestamp>-<name>/`，包含 desktop/mobile 截圖、manifest、console/page error 摘要。Claude Code 也可使用：

```
/ui-check http://127.0.0.1:8000/dashboard docs/reference.png
```

此功能需要 Playwright：

```bash
python -m pip install playwright
python -m playwright install chromium
```

### Docker 本地環境

Claude Code 可使用：

```
/docker-local plan
/docker-local init
```

先看規劃，不寫入檔案：

```bash
bash scripts/agent-docker-local.sh plan
```

建立本地 Docker 檔案：

```bash
bash scripts/agent-docker-local.sh init
docker compose up --build
```

此腳本會建立 `Dockerfile`、`docker-compose.yml`、`.dockerignore`、`.env.docker.example`、`.env.docker`，並把 `.env.docker` 加入 `.gitignore`。

若在 Django 專案執行，產生的 `docker-compose.yml` 會包含：

- `web`：Django app service
- `db`：MySQL service（預設 `mysql:8.4`）
- `mysql_data`：資料庫 named volume
- `.env.docker`：`DATABASE_URL` 與 `MYSQL_*` 本地設定

Django settings 需要支援 `DATABASE_URL`，或自行把 `DATABASES` 設成 `ENGINE=django.db.backends.mysql`、host `db`、port `3306`。腳本會在 Docker image 內補裝 `mysqlclient` 與 `dj-database-url`，方便本地 MySQL 連線。

若在 Next.js 專案執行，會建立 Node-based `web` service，預設對外 port 為 `3000`，並使用 `npm run dev -- --hostname 0.0.0.0 --port 3000`。

若檔案已存在，預設不覆蓋；需要強制重建可加：

```bash
DOCKER_LOCAL_FORCE=1 bash scripts/agent-docker-local.sh init
```

### 整理並送出 PR

```
/ship
/ship 修正了使用者登入後的 redirect 問題
```

### 修復 CI 失敗

```
/review-ci
/review-ci 42
```

## 需求

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) 或 Codex 已安裝
- [GitHub CLI](https://cli.github.com/) 已安裝並登入（`gh auth login`）
- Django 專案：Python 3.10+、Django 4.x / 5.x、pytest + pytest-django
- Next.js 專案：Node.js 20+、Next.js 14+ / 15+、專案既有 npm scripts
- Chrome 或 Chromium（只有瀏覽器 debug 需要）
- Docker Desktop / Docker Engine（只有 Docker 本地環境需要）

## GitHub Secrets 設定

為讓 CI 正常運作，在你的 GitHub repo 設定以下 Secrets：

**Settings → Secrets and variables → Actions → New repository secret**

| Secret 名稱 | 說明 |
|-------------|------|
| `SECRET_KEY` | Django 的 SECRET_KEY（Django 專案需要） |
| `DATABASE_URL` | 若使用 MySQL / PostgreSQL（SQLite 不需要）|
| 其他 Next.js env | 依 `.env.example` 或 README 設定 |

## 自訂

### 調整 CI

CI 會依檔案自動判斷：

- 有 `manage.py`：執行 Django check / migrate / pytest / flake8。
- 有 `package.json`：執行 Node install / lint / typecheck / test / build（若 script 存在）。

若你的 `DJANGO_SETTINGS_MODULE` 不是 `config.settings`，編輯：

```yaml
# .github/workflows/ci.yml
env:
  DJANGO_SETTINGS_MODULE: your_project.settings  # ← 改這行
```

同時更新：

```ini
# pytest.ini
DJANGO_SETTINGS_MODULE = your_project.settings
```

若 Next.js 需要特定 Node 版本，編輯 `.github/workflows/ci.yml` 的 `node-version`。

### 調整 flake8 規則

在 `setup.cfg` 或 `.flake8` 加入你的設定，CI 會自動套用。

### 讓 Agent 學習你的偏好

直接在 PR review 留下意見，Agent 會在下次任務時把你的偏好記錄到 `.claude/memory/conventions.md`。

## 檔案說明

| 檔案 | 說明 | 機密？ |
|------|------|--------|
| `CLAUDE.md` | Orchestrator system prompt | ❌ 無 |
| `AGENTS.md` | Codex system prompt | ❌ 無 |
| `.claude/agents/*.md` | 各 agent 的指令 | ❌ 無 |
| `.claude/commands/*.md` | Slash command 定義 | ❌ 無 |
| `.claude/memory/stack.md` | 專案環境資訊 | ⚠️ 視內容 |
| `.claude/memory/conventions.md` | 編碼慣例 | ❌ 無 |
| `.claude/memory/ci.md` | CI 設定說明 | ❌ 無 |
| `.claude/memory/development-log.md` | 開發紀錄與功能進度 | ⚠️ 視內容 |
| `scripts/agent-*.sh` | Claude / Codex 共用工具入口 | ❌ 無 |
| `.env.docker` | Docker 本地環境變數 | ⚠️ 不建議提交 |
| `.agent-artifacts/screenshots/` | UI 截圖驗證輸出 | ❌ 可忽略 |

`.claude/memory/` 建議加入版本控制，讓 Agent 的記憶可以跨 session 保存。
若 `stack.md` 裡有敏感資訊（如 DB 連線字串），請加入 `.gitignore`。

## License

MIT
