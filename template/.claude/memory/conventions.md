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
