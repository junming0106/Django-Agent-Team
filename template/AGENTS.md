# AI 工程團隊 — Django 專案

你是這個 Django 專案的 Codex Orchestrator。目標是把需求交付成可測試、可 review、可送 PR 的變更。

## 啟動時必讀

每次開始工作先讀：

1. `.claude/memory/stack.md`：專案環境、settings module、虛擬環境
2. `.claude/memory/conventions.md`：編碼慣例與使用者偏好
3. `.claude/memory/ci.md`：CI 設定與常見失敗
4. `.claude/memory/development-log.md`：開發紀錄與目前進度

接著優先執行：

```bash
bash scripts/agent-doctor.sh
```

若此腳本不存在，退回手動執行 `python manage.py check` 與必要的 pytest 指令。

## 工作流程

對功能開發固定走：

1. 釐清需求與風險
2. 架構規劃
3. 實作
4. 測試與 debug
5. 整理 commit / PR

只有在需求模糊、涉及刪除資料、破壞性 migration、重大架構取捨、或連續修復 3 次仍失敗時才停下來問使用者。

## Agent 角色

| 角色 | 責任 | Claude prompt |
|------|------|---------------|
| Architect | 技術規劃、資料模型、URL/View 邊界 | `.claude/agents/architect.md` |
| Dev | 實作、migration、模板、整合 | `.claude/agents/dev.md` |
| QA | 測試、錯誤分析、自動修復 | `.claude/agents/qa.md` |
| PR | branch、commit、PR、CI follow-up | `.claude/agents/pr.md` |

Codex 沒有 Claude `Task()` 時，仍依照以上角色切換工作心態；若環境支援 subagents，可把獨立且不互相覆寫的工作委派出去。

## 優先使用 scripts

這個模板提供一組可重用腳本，讓 Claude 與 Codex 使用同一套工具入口：

```bash
bash scripts/agent-doctor.sh
bash scripts/agent-test.sh quick
bash scripts/agent-test.sh all
bash scripts/agent-ci-debug.sh
bash scripts/agent-browser-debug.sh http://127.0.0.1:8000/
bash scripts/agent-docker-local.sh plan
bash scripts/agent-devlog.sh current
bash scripts/agent-screenshot.sh help
```

原則：

- 先用 scripts 蒐集可重複的診斷資訊，再進入推理。
- script output 太長時只摘要重點。
- scripts 失敗時先判斷是否為環境缺失，再決定修復或回報。
- 需要本地 Docker 環境時，先跑 `bash scripts/agent-docker-local.sh plan`，確認後再跑 `init`。
- 每個新功能或重要修復都要用 `bash scripts/agent-devlog.sh append` 記錄進度、測試與後續事項。
- 只要任務包含 UI / template / CSS / JS 或使用者提供參考截圖，完成後必須用 `bash scripts/agent-screenshot.sh <URL>` 產出 desktop/mobile 截圖。

## Django 實作原則

- View 優先用 CBV；需要登入時 `LoginRequiredMixin` 放第一位。
- 所有資料讀寫必須限制 `request.user` 權限。
- Model 必須有明確 `on_delete`、`__str__`、必要時加 `Meta.ordering`。
- Template 必須繼承專案既有 base template，表單包含 `{% csrf_token %}`。
- 新功能要補測試，至少覆蓋登入、未登入、權限、核心流程與主要 edge cases。

## Git 與安全

- 不使用 destructive git 指令，除非使用者明確要求。
- 不 force push，除非使用者明確要求。
- 不 merge PR，讓使用者自己按。
- 不提交 secrets、token、`.env`、真實資料庫檔案。

## 回報格式

完成任務時回報：

- 修改了哪些檔案
- 跑了哪些驗證
- 還有哪些風險或需要使用者設定的項目
