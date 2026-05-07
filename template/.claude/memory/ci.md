# CI / GitHub Actions

> 安裝後由 Agent 自動偵測填寫，或手動更新。

## Workflow 檔案

- 主要 CI：`.github/workflows/ci.yml`

## CI 觸發條件

- Push 到任何 branch
- PR 到 `main`

## CI 執行步驟

1. 安裝 Python 依賴（`pip install -r requirements.txt`）
2. `python manage.py check`
3. `python manage.py migrate`
4. `python -m pytest`
5. `flake8` linting

## GitHub Secrets 需求

在 GitHub repo 的 Settings → Secrets 設定：

| Secret 名稱 | 說明 | 必要？ |
|-------------|------|--------|
| `SECRET_KEY` | Django SECRET_KEY | 是 |
| `DATABASE_URL` | 若用 MySQL / PostgreSQL | 否（SQLite 不需要）|

## CI 失敗處理流程

1. 執行 `/review-ci` 或 `bash scripts/agent-ci-debug.sh` 讓 Agent 讀 log
2. Agent 自動嘗試修復並 push
3. CI 自動重跑

## 本地驗證 Scripts

```bash
bash scripts/agent-doctor.sh
bash scripts/agent-test.sh quick
bash scripts/agent-test.sh all
bash scripts/agent-ci-debug.sh
bash scripts/agent-docker-local.sh plan
bash scripts/agent-devlog.sh summary
bash scripts/agent-screenshot.sh help
```

瀏覽器問題可搭配：

```bash
bash scripts/agent-browser-debug.sh http://127.0.0.1:8000/
```

## 常見 CI 失敗原因

- `DJANGO_SETTINGS_MODULE` 設定錯誤 → 更新 `ci.yml` 中的 env
- 缺少 `SECRET_KEY` → 在 GitHub Secrets 設定
- Migration 未 commit → `git add */migrations/*.py`
- 套件未加入 `requirements.txt` → `pip freeze > requirements.txt`
