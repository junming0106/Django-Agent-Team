# /new-feature

## 用法
```
/new-feature <功能描述>
```

## 範例
```
/new-feature 讓使用者可以收藏文章，並在個人頁面看到收藏列表
/new-feature 加入文章標籤系統，支援多標籤篩選
/new-feature 新增管理員可以封鎖特定使用者的功能
```

---

## Phase 1：需求確認與框架選擇

分析功能描述，若以下任一情況成立，先問使用者（問題不超過 3 個）：
- 描述模糊，不清楚邊界
- 使用者未指定框架，且 Django / Next.js 都是合理選項
- 涉及刪除資料或破壞性 migration
- 影響範圍不確定

等使用者回答後再進入 Phase 2。

### 框架選擇問題範例

依需求挑必要問題，不要機械式全問：

- 這個功能比較偏資料模型/後台/CRUD，還是偏 React 互動介面/SEO 頁面？
- 專案目前主要是 Django 還是 Next.js？若兩者都還沒建立，你偏好哪個維護方式？
- 是否需要 Django admin、ORM、伺服器端表單？或需要 Next.js App Router、API Routes、Client Components？

選擇方向：

- **Django**：資料模型、權限、後台管理、伺服器端表單、傳統多頁式 CRUD。
- **Next.js**：React 互動介面、App Router / API Routes、SEO 頁面、前後端同 repo。

確認需求後，先建立開發紀錄：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="planned" \
DEVLOG_REQUEST="<使用者原始需求 + 補充說明 + 已選框架與理由>" \
DEVLOG_NOTES="需求已確認，準備進入 Architect phase" \
bash scripts/agent-devlog.sh start
```

---

## Phase 2：技術規劃（Architect Agent）

```
Task(
  prompt=architect.md 的完整內容 + 以下需求,
  context="
    功能需求：<使用者描述 + 補充說明>
    已選框架：<Django 或 Next.js>
    選擇理由：<與使用者確認後的理由>
    請先讀 .claude/memory/ 下所有記憶檔案再開始規劃。
  "
)
```

**完成後**：向使用者展示規劃摘要（Django：model、URL、view、template；Next.js：route、component、API/data flow、state、測試；若有 JSON API，列出 response 格式），詢問：
「技術規劃如上，確認後開始實作？或有需要調整的地方？」

同時記錄規劃摘要：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="planned" \
DEVLOG_REQUEST="<使用者原始需求 + 補充說明 + 已選框架>" \
DEVLOG_PLAN="<Architect 規劃摘要：Django model/URL/view/template 或 Next.js route/component/API/data flow、API response 格式、風險>" \
bash scripts/agent-devlog.sh append
```

---

## Phase 3：實作（Dev Agent）

```
Task(
  prompt=dev.md 的完整內容 + 以下指示,
  context="
    請依照以下技術規劃實作：
    <Architect 輸出的完整規劃>
  "
)
```

完成後確認：
```bash
bash scripts/agent-test.sh check
```

實作完成後記錄修改檔案：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="in_progress" \
DEVLOG_CHANGED_FILES="<Dev 完成報告中的檔案清單>" \
DEVLOG_NOTES="<migration、settings、template、route、component、API 或其他重要備註>" \
bash scripts/agent-devlog.sh append
```

---

## Phase 4：測試與 Debug（QA Agent）

```
Task(
  prompt=qa.md 的完整內容 + 以下指示,
  context="
    Dev Agent 已完成實作，影響的檔案：
    <Dev 完成報告中的檔案清單>

    原始功能需求：
    <使用者的功能描述>

    請補寫測試並確保全部通過。
  "
)
```

若 QA 回報有無法自動修復的問題：
- 向使用者說明問題
- 詢問處理方向
- 根據指示重新呼叫 Dev Agent 修復

測試完成後記錄測試結果：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="testing" \
DEVLOG_TESTS="<QA 測試結果：X passed / failed、執行過的指令>" \
DEVLOG_FOLLOWUPS="<若有未完成事項或風險，列在這裡>" \
bash scripts/agent-devlog.sh append
```

若本功能包含 UI / template / CSS / JS，或使用者提供參考截圖，必須執行 UI 截圖驗證：

```bash
# 先確保本地 server 已啟動，然後依功能頁面 URL 執行
bash scripts/agent-screenshot.sh <功能頁面 URL> <簡短功能名稱>

# 若使用者提供參考截圖
SCREENSHOT_REFERENCE="<reference-screenshot-path>" \
bash scripts/agent-screenshot.sh <功能頁面 URL> <簡短功能名稱>
```

把 artifacts 路徑寫入 development log：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="testing" \
DEVLOG_TESTS="<pytest 結果 + UI screenshot artifacts 路徑>" \
DEVLOG_NOTES="<desktop/mobile 是否符合需求；若有參考截圖，說明差異>" \
bash scripts/agent-devlog.sh append
```

## Phase 5：Security Review（Security Agent）

只要本功能涉及登入、權限、資料寫入、JSON API、檔案上傳、付款、個資、secrets、外部 URL 或第三方整合，PR 前必須執行 Security Review。

```
Task(
  prompt=security.md 的完整內容 + 以下資訊,
  context="
    功能描述：<使用者原始需求>
    已選框架：<Django 或 Next.js>
    技術規劃：<Architect 規劃摘要>
    Dev 修改檔案：<Dev 完成報告中的檔案清單>
    QA 測試結果：<QA 報告中的測試數量與結果>
    API 格式：<若有 JSON API，列出 response 格式與 status code>

    請做防禦式 Security Review，檢查 auth、authorization、input validation、CSRF、XSS、injection、API error、secrets、rate limit 與 dependency 風險。
  "
)
```

若 Security Review 結果是「不通過」或有 High 風險：
- 回到 Dev Agent 修復
- 再跑 QA 相關測試
- 再跑一次 Security Review

Security Review 完成後記錄：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="security_review" \
DEVLOG_TESTS="<QA 測試結果 + Security Review 結論>" \
DEVLOG_FOLLOWUPS="<Security 建議或剩餘風險，若無填 none>" \
bash scripts/agent-devlog.sh append
```

---

## Phase 6：送出 PR（PR Agent）

```
Task(
  prompt=pr.md 的完整內容 + 以下資訊,
  context="
    功能描述：<使用者原始需求>
    已選框架：<Django 或 Next.js>
    QA 測試結果：<QA 報告中的測試數量與結果>
    Security Review：<Security Review 結論與必修項目狀態>
    影響的檔案：<Dev 完成報告中的清單>
    Migration / Schema：<是否有新增 Django migration 或 Next.js 相關 schema/API 變更>
  "
)
```

PR 送出後回報連結，流程結束。

PR 送出後標記完成：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="completed" \
DEVLOG_PR="<PR number 或 URL>" \
DEVLOG_TESTS="<最終測試結果>" \
DEVLOG_CHANGED_FILES="<最終影響檔案>" \
DEVLOG_FOLLOWUPS="<後續追蹤事項，若無填 none>" \
bash scripts/agent-devlog.sh complete
```

---

## 進度格式

```
⏳ Phase 1：確認需求與框架...
✅ Phase 2 完成：技術規劃 → 已選 Django，新增 2 個 model，3 個 URL，2 個 CBV
✅ Phase 3 完成：實作 → 5 個檔案修改，migration 執行完畢
✅ Phase 4 完成：測試 → 12 passed, 0 failed
✅ Phase 5 完成：Security Review → 通過
✅ Phase 6 完成：PR #42 已送出 → https://github.com/...
📝 Development Log 已更新：.claude/memory/development-log.md
```
