# /debug

## 用法
```
/debug <問題描述或錯誤訊息>
```

## 範例
```
/debug pytest 跑到 test_bookmark_view 時出現 404
/debug CI 失敗，不知道哪裡錯了
/debug TemplateSyntaxError: Invalid block tag on line 23: 'endblock'
/debug migration 衝突
/debug Next.js build 失敗，出現 hydration error
```

---

## Step 1：自動蒐集情境

**不要先問使用者**，直接執行：

```bash
# 共用診斷入口
bash scripts/agent-doctor.sh

# 最近的 git 改動
git log --oneline -5
git diff HEAD~1 --stat

# 若是測試失敗
bash scripts/agent-test.sh quick 2>&1 | tail -80

# 若是 CI 失敗
bash scripts/agent-ci-debug.sh 2>&1 | tail -120

# 若是瀏覽器/前端問題，且 Chrome 有開 remote debugging
bash scripts/agent-browser-debug.sh 2>&1 | tail -120

# 若是 UI / layout 問題，對問題頁面擷取 desktop/mobile 截圖
bash scripts/agent-screenshot.sh <url> debug-ui 2>&1 | tail -120

# Migration 狀態
python manage.py showmigrations 2>&1 | grep -E "\[ \]|ERROR"

# Next.js 狀態
if [ -f package.json ]; then
  npm run lint
  npm run build
fi
```

---

## Step 2：根因分析與修復（QA Agent）

```
Task(
  prompt=qa.md 的完整內容 + 以下資訊,
  context="
    問題描述：<使用者描述>
    蒐集到的 log：
    <Step 1 的所有輸出>

    請找出根本原因（不是症狀），嘗試修復，
    若需要修改 code 請直接修改並回報修改內容。
  "
)
```

---

## Step 3：若需要修改 code（Dev Agent）

```
Task(
  prompt=dev.md 的完整內容 + 以下指示,
  context="
    QA 診斷結果：<QA 的分析>
    請執行以下修復：<具體修復指示>
  "
)
```

---

## Step 4：驗證

```bash
# 重跑失敗的測試（若有）
python -m pytest <specific_test> -v
npm test -- <specific_test>

# 確認沒有引入新問題
bash scripts/agent-test.sh quick
```

---

## Step 5：回報

向使用者說明：
1. **根本原因**是什麼
2. **做了什麼修復**
3. 是否需要使用者做任何事（例如：設定環境變數）

若無法自動修復，清楚說明問題和建議方向。
