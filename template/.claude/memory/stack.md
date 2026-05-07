# 技術棧

> 安裝後請執行 `claude "/setup"` 讓 Agent 自動偵測並填寫這個檔案。
> 或手動填寫下方資訊。

## 環境

- **Django 版本**：（執行 `python -m django --version`）
- **Python 版本**：（執行 `python --version`）
- **資料庫**：SQLite / PostgreSQL / MySQL
- **DJANGO_SETTINGS_MODULE**：`config.settings`（請確認）

## 虛擬環境

```bash
# 啟動方式（二擇一）：
source .venv/bin/activate
source venv/bin/activate
```

## 已安裝的主要套件

```
# 執行後貼上結果：
# pip freeze | grep -E "Django|pytest|Pillow|celery|redis|rest_framework|crispy"
```

## 專案結構

```
# 執行後貼上結果：
# find . -name "apps.py" | sed 's|/apps.py||' | sed 's|^\./||'
```

Django apps：（列出專案的 app 名稱）

## GitHub

- **Repo URL**：`https://github.com/<你的帳號>/<repo名稱>`
- **Main branch**：`main`
- **Branch 命名**：`feature/<name>` 或 `fix/<name>`

## Agent Scripts

```bash
bash scripts/agent-doctor.sh
bash scripts/agent-test.sh quick
bash scripts/agent-test.sh all
bash scripts/agent-browser-debug.sh http://127.0.0.1:8000/
bash scripts/agent-docker-local.sh plan
bash scripts/agent-devlog.sh summary
bash scripts/agent-devlog.sh current
bash scripts/agent-screenshot.sh help
```
