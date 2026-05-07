# 技術棧

> 安裝後請執行 `claude "/setup"` 讓 Agent 自動偵測並填寫這個檔案。
> 或手動填寫下方資訊。

## 環境

- **已選框架**：Django / Next.js（由 Agent 與使用者確認後填寫）
- **CSS / UI 技術棧**：Tailwind CSS
- **選擇理由**：（例如資料模型/後台/CRUD 選 Django；React 互動/SEO/App Router 選 Next.js）

### Django

- **Django 版本**：（執行 `python -m django --version`）
- **Python 版本**：（執行 `python --version`）
- **資料庫**：SQLite / PostgreSQL / MySQL
- **DJANGO_SETTINGS_MODULE**：`config.settings`（請確認）

### Next.js

- **Next.js 版本**：（執行 `npm ls next --depth=0`）
- **Node 版本**：（執行 `node --version`）
- **Package manager**：npm / pnpm / yarn / bun
- **Router**：App Router / Pages Router
- **TypeScript**：是 / 否
- **Tailwind CSS**：是 / 否（執行 `npm ls tailwindcss --depth=0` 或檢查 `tailwind.config.*`）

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
# npm ls --depth=0
# npm ls tailwindcss --depth=0
```

## 專案結構

```
# 執行後貼上結果：
# find . -name "apps.py" | sed 's|/apps.py||' | sed 's|^\./||'
```

Django apps：（列出專案的 app 名稱）
Next.js routes/components：（列出 `app/`、`pages/`、`components/`、`src/` 重點）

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
