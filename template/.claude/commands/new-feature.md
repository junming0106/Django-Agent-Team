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

## Phase 1：需求確認

分析功能描述，若以下任一情況成立，先問使用者（問題不超過 3 個）：
- 描述模糊，不清楚邊界
- 涉及刪除資料或破壞性 migration
- 影響範圍不確定

等使用者回答後再進入 Phase 2。

確認需求後，先建立開發紀錄：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="planned" \
DEVLOG_REQUEST="<使用者原始需求 + 補充說明>" \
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
    請先讀 .claude/memory/ 下所有記憶檔案再開始規劃。
  "
)
```

**完成後**：向使用者展示規劃摘要（model、URL、view 核心設計），詢問：
「技術規劃如上，確認後開始實作？或有需要調整的地方？」

同時記錄規劃摘要：

```bash
DEVLOG_TITLE="<簡短功能名稱>" \
DEVLOG_STATUS="planned" \
DEVLOG_REQUEST="<使用者原始需求 + 補充說明>" \
DEVLOG_PLAN="<Architect 規劃摘要：model、URL、view、template、風險>" \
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
DEVLOG_NOTES="<migration、settings、template 或其他重要備註>" \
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

---

## Phase 5：送出 PR（PR Agent）

```
Task(
  prompt=pr.md 的完整內容 + 以下資訊,
  context="
    功能描述：<使用者原始需求>
    QA 測試結果：<QA 報告中的測試數量與結果>
    影響的檔案：<Dev 完成報告中的清單>
    Migration：<是否有新增 migration>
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
⏳ Phase 1：確認需求...
✅ Phase 2 完成：技術規劃 → 新增 2 個 model，3 個 URL，2 個 CBV
✅ Phase 3 完成：實作 → 5 個檔案修改，migration 執行完畢
✅ Phase 4 完成：測試 → 12 passed, 0 failed
✅ Phase 5 完成：PR #42 已送出 → https://github.com/...
📝 Development Log 已更新：.claude/memory/development-log.md
```
