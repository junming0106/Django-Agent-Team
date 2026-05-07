# /setup

## 說明

第一次安裝後執行，自動偵測專案環境並填寫記憶檔案。
讓 Agent 團隊能夠立刻了解你的專案結構。

---

## 執行流程

### Step 1：偵測環境

```bash
# 優先使用共用診斷腳本
bash scripts/agent-doctor.sh

# 判斷框架
test -f manage.py && echo "Django project"
test -f package.json && grep -q '"next"' package.json && echo "Next.js project"

# Python & Django 版本（Django 專案）
python --version
python -m django --version

# Node & Next.js 版本（Next.js 專案）
node --version
npm --version
npm ls next --depth=0 2>/dev/null

# 虛擬環境（Django）
ls -la | grep -E "venv|\.venv|env"

# DJANGO_SETTINGS_MODULE
grep -r "DJANGO_SETTINGS_MODULE" manage.py .env* 2>/dev/null | head -5

# 已安裝套件（Django）
pip freeze | grep -E "^Django|pytest|Pillow|celery|redis|djangorestframework|crispy"

# App 結構（Django）
find . -name "apps.py" | sed 's|/apps.py||' | sed 's|^\./||' | grep -v migrations

# Base template（Django）
find . -name "base.html" | grep -v node_modules | head -5
grep -r "{% block content" . --include="*.html" -l | head -5

# Next.js 結構
find . -maxdepth 3 -type d \( -name app -o -name pages -o -name components -o -name src \) | grep -v node_modules
find . -maxdepth 3 -type f \( -name "next.config.*" -o -name "tsconfig.json" -o -name "tailwind.config.*" \)
node -e "const p=require('./package.json'); console.log(p.scripts || {})" 2>/dev/null
npm ls tailwindcss --depth=0 2>/dev/null

# 資料庫設定（Django）
python manage.py shell -c "
from django.conf import settings
db = settings.DATABASES.get('default', {})
print('Engine:', db.get('ENGINE', 'unknown'))
print('Name:', db.get('NAME', 'unknown'))
" 2>/dev/null

# GitHub remote
git remote get-url origin 2>/dev/null
```

### Step 2：填寫記憶檔案

根據 Step 1 的結果，更新以下檔案：
- `.claude/memory/stack.md`
- `.claude/memory/ci.md`
- `.claude/memory/development-log.md`（若不存在，使用 `bash scripts/agent-devlog.sh summary` 建立）

### Step 3：確認 CI 設定

讀取 `.github/workflows/ci.yml`，確認是否符合偵測到的框架：
- Django：確認 `DJANGO_SETTINGS_MODULE` 是否需要調整。
- Next.js：確認有安裝 Node、執行 `npm ci`、`npm run lint` / `test` / `build`。

若需要調整，直接修改並說明改了什麼。

### Step 4：快速驗證

```bash
bash scripts/agent-test.sh check
python -m pytest --co -q 2>/dev/null | tail -10
npm run lint 2>/dev/null
npm test -- --runInBand 2>/dev/null
bash scripts/agent-devlog.sh summary
```

### Step 5：輸出安裝摘要

```
## ✅ 安裝完成

### 偵測到的環境
- 框架：Django / Next.js
- CSS / UI：Tailwind CSS
- Django：Django X.X / Python X.X / Settings：config.settings / 資料庫：SQLite / PostgreSQL
- Next.js：Next.js X.X / Node X.X / Router：App Router 或 Pages Router
- 主要目錄：app1, app2, ... 或 app/, pages/, components/

### 已更新的檔案
- .claude/memory/stack.md
- .claude/memory/ci.md
- .github/workflows/ci.yml（若有調整）

### 下一步
執行 `/new-feature <描述>` 開始你的第一個功能開發！

### 需要你手動確認
- GitHub Secrets：SECRET_KEY 是否已設定？
  → https://github.com/<repo>/settings/secrets/actions
```
