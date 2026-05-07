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

# Python & Django 版本
python --version
python -m django --version

# 虛擬環境
ls -la | grep -E "venv|\.venv|env"

# DJANGO_SETTINGS_MODULE
grep -r "DJANGO_SETTINGS_MODULE" manage.py .env* 2>/dev/null | head -5

# 已安裝套件
pip freeze | grep -E "^Django|pytest|Pillow|celery|redis|djangorestframework|crispy"

# App 結構
find . -name "apps.py" | sed 's|/apps.py||' | sed 's|^\./||' | grep -v migrations

# Base template
find . -name "base.html" | grep -v node_modules | head -5
grep -r "{% block content" . --include="*.html" -l | head -5

# 資料庫設定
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

讀取 `.github/workflows/ci.yml`，確認 `DJANGO_SETTINGS_MODULE` 是否需要調整。
若需要調整，直接修改並說明改了什麼。

### Step 4：快速驗證

```bash
bash scripts/agent-test.sh check
python -m pytest --co -q 2>/dev/null | tail -10
bash scripts/agent-devlog.sh summary
```

### Step 5：輸出安裝摘要

```
## ✅ 安裝完成

### 偵測到的環境
- Django X.X / Python X.X
- 虛擬環境：.venv/
- Settings：config.settings
- 資料庫：SQLite / PostgreSQL
- Django apps：app1, app2, ...
- Base template：templates/base.html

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
