# /ship

## 用法
```
/ship
/ship <額外說明>
```

## 說明

對當前所有未 commit 的改動做快速測試、整理 commit、送出 PR。
適合你手動改了東西後，讓 Agent 幫你收尾。

---

## Step 1：確認改動範圍

```bash
git status
git diff --stat
bash scripts/agent-devlog.sh current
```

向使用者展示改動清單，確認範圍正確。

---

## Step 2：快速測試（QA Agent）

```
Task(
  prompt=qa.md 的完整內容 + 以下指示,
  context="
    以下檔案有改動：<git diff --stat 的輸出>
    請優先執行 bash scripts/agent-test.sh changed。
    不需要補寫新測試，只要確認現有測試通過即可。
  "
)
```

若測試失敗，詢問使用者：「測試有 Y 個失敗，要先修復再 ship，還是直接送出？」

---

## Step 3：送出 PR（PR Agent）

```
Task(
  prompt=pr.md 的完整內容 + 以下資訊,
  context="
    改動內容：<git diff --stat>
    使用者說明：<額外說明（若有）>
    測試結果：<QA 結果>
  "
)
```

---

## Step 4：回報 PR 連結

送出 PR 後補開發紀錄：

```bash
DEVLOG_TITLE="<本次 ship 摘要>" \
DEVLOG_STATUS="completed" \
DEVLOG_CHANGED_FILES="<git diff --stat>" \
DEVLOG_TESTS="<QA 結果>" \
DEVLOG_PR="<PR link>" \
DEVLOG_NOTES="<使用者額外說明（若有）>" \
bash scripts/agent-devlog.sh complete
```
