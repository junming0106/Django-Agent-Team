# 編碼慣例

> 這個檔案由 Agent 在每次任務結束後自動更新。
> 記錄從你的 review 意見和偏好中學到的習慣。

## Django 慣例（預設值）

### View
- 優先使用 CBV（Class-Based Views）
- 需要登入的 view 加 `LoginRequiredMixin`（放繼承列表第一位）
- Redirect 用 `reverse_lazy()`

### Model
- 每個 model 必須有 `__str__`
- `Meta.ordering` 明確設定
- `on_delete` 必須明確指定

### URL
- 用 `path()` 不用 `re_path()`（除非需要 regex）
- 每個 URL 有 `name`
- 各 app 有獨立 `urls.py`，在主 `urls.py` 用 `include()`

### Template
- 繼承 `base.html`
- Block 名稱：`content`、`extra_css`、`extra_js`（依專案實際調整）
- 表單必須有 `{% csrf_token %}`

### 測試
- 測試放在 `tests/` 目錄
- 使用 `@pytest.mark.django_db`
- Fixture 集中在 `conftest.py`

---

## Next.js 慣例（預設值）

### Router
- 優先沿用既有 App Router 或 Pages Router，不在同一功能混用兩套路由。
- App Router 預設使用 Server Component；只有需要狀態、事件或瀏覽器 API 時才加 `"use client"`。

### Component
- 優先重用現有 design system、components、hooks 與 utilities。
- 表單、互動元件與資料載入要有 loading、empty、error、disabled 狀態。
- 樣式預設使用 Tailwind CSS utility classes，避免新增未經確認的 CSS framework。

### API / Server Action
- 驗證輸入、權限與錯誤狀態。
- 不把 token、secret 或內部錯誤細節回傳到 client。
- API Route 預設使用統一 JSON envelope；Server Action 若直接給 UI 使用，回傳同等結構的 typed result。

### 測試
- 優先使用專案既有工具：Vitest / Jest / Testing Library / Playwright。
- 至少執行專案提供的 `lint`、`typecheck`、`test`、`build` 中可用的指令。

---

## 你的個人偏好

> 以下由 Agent 從你的 review 和指示中學習，初始為空白

（尚無記錄）

---

## 不喜歡的做法

> 以下由 Agent 從你的 PR review 中學習

（尚無記錄）

---

## Base Template 資訊

> Agent 第一次讀 template 時會自動更新

- **Base template 路徑**：（待偵測）
- **Content block 名稱**：（待偵測）
- **Static files 設定**：（待偵測）

## Next.js UI 資訊

> Agent 第一次讀 components 時會自動更新

- **Router 類型**：（待偵測）
- **主要 layout**：（待偵測）
- **Design system / CSS**：Tailwind CSS（待偵測設定檔與 tokens）

## Tailwind CSS 慣例

- 新 UI 優先使用 Tailwind utility classes。
- 沿用既有 `tailwind.config.*`、`globals.css`、CSS variables、theme tokens 與 component class 慣例。
- 不新增 Bootstrap、Bulma、Material UI 或其他 CSS framework，除非使用者明確要求。
- 常用樣式若重複出現，優先抽成既有 component 或小型 helper，而不是散落大量不一致 class。

## API 格式慣例

除非既有專案已有不同契約，新增 JSON API 預設使用統一 envelope。

成功：

```json
{
  "success": true,
  "data": {},
  "meta": {}
}
```

失敗：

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

- `data` 放主要資料；列表用 array。
- `meta` 放 pagination、total、requestId 等輔助資訊；沒有資訊可省略或用空物件。
- `error.code` 使用穩定的大寫 snake case，例如 `UNAUTHORIZED`、`FORBIDDEN`、`NOT_FOUND`、`VALIDATION_ERROR`、`CONFLICT`。
- HTTP status 必須正確使用，不只依賴 `success`。
- 錯誤訊息不要暴露 stack trace、SQL、token 或內部路徑。

## 資安防護慣例

- 安全決策必須在 server side 執行；前端只負責互動與提示。
- 所有資料讀寫都要檢查登入、owner / tenant / role 權限。
- 不新增未審查的 `csrf_exempt`、`dangerouslySetInnerHTML`、raw SQL、open redirect、寬鬆 CORS 或硬編碼 secret。
- JSON API 錯誤不得暴露 stack trace、SQL、secret、token 或內部路徑。
- 涉及登入、權限、資料寫入、API、檔案上傳、付款、個資或 secrets 的功能，PR 前必須做 Security Review。
