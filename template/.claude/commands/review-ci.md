# /review-ci

## 用法
```
/review-ci
/review-ci <PR number>
```

## 說明

讀取最新的 GitHub Actions CI 結果，若有失敗則自動修復並 push。

---

## Step 1：取得 CI 狀態

```bash
bash scripts/agent-ci-debug.sh <PR number 可省略>
```

若全部通過 → 回報「✅ CI 狀態正常」，結束。

---

## Step 2：分析並修復（QA Agent）

```
Task(
  prompt=qa.md 的完整內容 + 以下資訊,
  context="
    CI 失敗 log：
    <Step 1 的 log 輸出>

    請分析失敗原因並修復。
    修復後確認本地測試通過再回報。
  "
)
```

---

## Step 3：Push 修復

```bash
git add -p
git commit -m "fix: resolve CI failure

<修復說明>"
git push
```

---

## Step 4：等待 CI 重跑

```bash
gh run list --limit 3
```

回報修復內容和新的 CI 連結。
