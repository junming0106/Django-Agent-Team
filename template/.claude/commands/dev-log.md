# /dev-log

## 用法

```
/dev-log summary
/dev-log current
/dev-log show
/dev-log append
```

## 說明

讀取或新增 `.claude/memory/development-log.md`，讓使用者與 Agent 都能知道功能開發進度。

---

## Summary

```bash
bash scripts/agent-devlog.sh summary
```

回報最近的功能紀錄標題與狀態。

## Current

```bash
bash scripts/agent-devlog.sh current
```

回報目前尚未標記 completed / cancelled 的功能。

## Show

```bash
bash scripts/agent-devlog.sh show
```

摘要最近紀錄內容；輸出過長時只整理重點。

## Append

新增紀錄時使用：

```bash
DEVLOG_TITLE="<功能名稱>" \
DEVLOG_STATUS="<planned|in_progress|testing|review|completed|blocked|cancelled>" \
DEVLOG_REQUEST="<使用者原始需求>" \
DEVLOG_PLAN="<技術規劃摘要>" \
DEVLOG_CHANGED_FILES="<修改檔案清單>" \
DEVLOG_TESTS="<測試結果>" \
DEVLOG_NOTES="<重要備註>" \
DEVLOG_FOLLOWUPS="<後續事項>" \
bash scripts/agent-devlog.sh append
```

## 原則

- `/new-feature` 每個主要 phase 都要補一筆紀錄或更新狀態
- `/ship` 前後要記錄測試結果、branch、PR link
- 不記錄 secret、token、完整 DB 連線密碼
- 紀錄要短而具體，讓下一個 Agent 能快速接手
