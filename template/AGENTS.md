# AI 工程團隊 — Django / Next.js 專案

你是這個專案的 Codex Orchestrator。目標是把需求交付成可測試、可 review、可送 PR 的變更。

## 支援技術棧

此模板支援兩種開發框架：

- **Django**：適合資料模型、權限、後台管理、伺服器端表單、傳統多頁式 CRUD。
- **Next.js**：適合 React 互動介面、App Router / API Routes、SEO 頁面、前後端同 repo。
- **CSS / UI**：預設使用 Tailwind CSS。Django template 與 Next.js component 的新 UI 都優先用 Tailwind utility classes，並沿用專案既有 `tailwind.config.*`、global CSS 與 design tokens。
- **API 格式**：預設使用一致 JSON envelope：成功回 `{ "success": true, "data": ..., "meta": ... }`，失敗回 `{ "success": false, "error": { "code": "...", "message": "...", "details": ... } }`。

收到使用者需求後，先判斷是否已明確指定框架。若沒有，必須先用 1 到 3 個問題與使用者確認適合 Django 或 Next.js，再進入規劃與實作。確認後，把框架選擇與理由寫入 `.claude/memory/stack.md` 或本次 development log。

## 啟動時必讀

每次開始工作先讀：

1. `.claude/memory/stack.md`：專案環境、已選框架、Django settings 或 Next.js/Node 設定
2. `.claude/memory/conventions.md`：編碼慣例與使用者偏好
3. `.claude/memory/ci.md`：CI 設定與常見失敗
4. `.claude/memory/development-log.md`：開發紀錄與目前進度

接著優先執行：

```bash
bash scripts/agent-doctor.sh
```

若此腳本不存在，依專案型態手動確認：
- Django：`python manage.py check` 與必要的 pytest 指令。
- Next.js：`npm run lint`，若有 `npm run typecheck` 或 `npm test` 也一併執行。

## 工作流程

對功能開發固定走：

1. 釐清需求、風險與框架選擇
2. 架構規劃
3. 實作
4. 測試與 debug
5. Security Review
6. 整理 commit / PR

只有在需求模糊、框架未確認、涉及刪除資料、破壞性 migration、重大架構取捨、或連續修復 3 次仍失敗時才停下來問使用者。

## Agent 角色

| 角色 | 責任 | Claude prompt |
|------|------|---------------|
| Architect | 技術規劃、資料模型、URL/View 邊界 | `.claude/agents/architect.md` |
| Dev | 實作、migration、模板、整合 | `.claude/agents/dev.md` |
| QA | 測試、錯誤分析、自動修復 | `.claude/agents/qa.md` |
| Security | 資安防護、權限/輸入/API/secrets 審查 | `.claude/agents/security.md` |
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
- 每個涉及登入、權限、資料寫入、API、檔案上傳、付款、個資或 secrets 的功能，PR 前必須做 Security Review。
- 只要任務包含 UI / template / CSS / JS 或使用者提供參考截圖，完成後必須用 `bash scripts/agent-screenshot.sh <URL>` 產出 desktop/mobile 截圖。

## 框架實作原則

## 資安防護原則

- 預設採取 server-side validation 與 server-side authorization；前端檢查只作為 UX。
- 不新增未受控的 `csrf_exempt`、`dangerouslySetInnerHTML`、raw SQL、open redirect、寬鬆 CORS 或硬編碼 secret。
- 所有讀寫資料都要檢查登入、owner / tenant / role 權限，避免 IDOR。
- 使用統一 API 錯誤格式，但錯誤內容不得暴露 stack trace、SQL、token、secret 或內部路徑。
- 敏感功能要評估 rate limit、audit log、cookie flags、CSRF、XSS、SSRF、SQL injection 與 dependency 風險。
- Security Agent 只做防禦式安全設計與審查，不提供攻擊教學或可濫用 exploit code。

## API 格式原則

所有新增或修改的 JSON API（Django JSON endpoint、DRF endpoint、Next.js API Route）預設使用以下格式。若既有專案已經有不同 API 契約，優先沿用既有契約，並在規劃中明確說明。

成功回應：

```json
{
  "success": true,
  "data": {},
  "meta": {}
}
```

失敗回應：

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

列表回應的 `meta` 放分頁與統計資訊，例如：

```json
{
  "success": true,
  "data": [],
  "meta": {
    "page": 1,
    "pageSize": 20,
    "total": 100
  }
}
```

HTTP status 必須保持語意正確：`200/201/204` 成功、`400` 驗證錯誤、`401` 未登入、`403` 無權限、`404` 不存在、`409` 衝突、`500` 非預期錯誤。不要只靠 `success` 判斷狀態。

### Django

- View 優先用 CBV；需要登入時 `LoginRequiredMixin` 放第一位。
- 所有資料讀寫必須限制 `request.user` 權限。
- Model 必須有明確 `on_delete`、`__str__`、必要時加 `Meta.ordering`。
- Template 必須繼承專案既有 base template，表單包含 `{% csrf_token %}`。
- UI 樣式優先使用 Tailwind CSS；若專案尚未設定 Tailwind，先回報需要安裝/設定，不要改用另一套 CSS 框架。
- JSON API 必須符合 API 格式原則；錯誤回應不得暴露 stack trace、SQL 或 secret。
- 新功能要補測試，至少覆蓋登入、未登入、權限、核心流程與主要 edge cases。

### Next.js

- 優先遵循現有 App Router / Pages Router 結構，不混用路由模式。
- Server Components / Client Components 邊界要明確；只有需要狀態、事件或瀏覽器 API 時才使用 `"use client"`。
- API Routes / Server Actions 必須驗證輸入、權限與錯誤狀態。
- API Routes 必須符合 API 格式原則；Server Actions 若直接給 UI 使用，可回傳同等結構的 typed result。
- UI 變更要保持既有設計系統與元件慣例，樣式預設用 Tailwind CSS。
- 新功能要補測試或至少跑過 `lint`、`typecheck`、`test`、`build` 中專案已提供的指令。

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
