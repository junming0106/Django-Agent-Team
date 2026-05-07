# /ui-check

## 用法

```
/ui-check <url>
/ui-check <url> <reference-screenshot-path>
```

## 說明

針對前端 UI 進行截圖驗證。適合：

- 使用者提供參考截圖，要求 Agent 依照版面刻 UI
- 新功能包含 template / CSS / JS / 前端互動
- Debug layout、responsive、文字溢出或 console error

---

## Step 1：確認頁面可開啟

若尚未啟動本地 server，先啟動服務，例如：

```bash
# Django
python manage.py runserver 127.0.0.1:8000

# Next.js
npm run dev -- --hostname 127.0.0.1 --port 3000
```

若使用 Docker：

```bash
docker compose up --build
```

---

## Step 2：擷取截圖

沒有參考截圖：

```bash
bash scripts/agent-screenshot.sh <url> <頁面名稱>
```

有參考截圖：

```bash
SCREENSHOT_REFERENCE="<reference-screenshot-path>" \
bash scripts/agent-screenshot.sh <url> <頁面名稱>
```

可指定必須出現在頁面的文字：

```bash
SCREENSHOT_REQUIRE_TEXT="標題文字,主要按鈕文字" \
bash scripts/agent-screenshot.sh <url> <頁面名稱>
```

---

## Step 3：Agent 檢查重點

讀取輸出的 `.agent-artifacts/screenshots/<timestamp>-<name>/README.md`，並檢查：

- Desktop 與 mobile 截圖是否都符合需求
- 參考截圖中的主要區塊、間距、對齊、字級、顏色、狀態是否有落差
- 文字是否溢出、重疊、被遮擋
- responsive 是否合理
- console / page errors 是否為空
- `SCREENSHOT_REQUIRE_TEXT` 是否缺漏

若有落差，回到 Dev Agent 修正，修正後重新執行截圖。

---

## Playwright 需求

若 script 回報 Playwright 未安裝，執行：

```bash
python -m pip install playwright
python -m playwright install chromium
```

---

## 回報格式

```
## UI Check

- URL: <url>
- Artifacts: .agent-artifacts/screenshots/<folder>
- Desktop: pass/fail
- Mobile: pass/fail
- Console errors: none / <摘要>
- Reference match: pass/fail / not provided
- 修正項目：
  - <若有>
```
