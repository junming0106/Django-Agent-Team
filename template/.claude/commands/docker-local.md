# /docker-local

## 用法

```
/docker-local plan
/docker-local init
/docker-local up
```

## 說明

規劃或建立 Django 或 Next.js 專案的本地 Docker 開發環境。

---

## Step 1：先看規劃

```bash
bash scripts/agent-docker-local.sh plan
```

向使用者摘要：

- 偵測到的框架與 `DJANGO_SETTINGS_MODULE` / Node 版本
- 會建立哪些檔案
- Django：`docker-compose.yml` 會包含 `web` 與 MySQL `db` service
- Next.js：`docker-compose.yml` 會包含 `web` service，預設 port 3000
- Django 是否需要調整 settings 以讀取 `DATABASE_URL`
- 是否已有既存 Docker 檔案會被跳過

若使用者只要求 plan，停在這裡。

---

## Step 2：建立檔案

若使用者要求 init：

```bash
bash scripts/agent-docker-local.sh init
```

建立後回報：

- `Dockerfile`
- `docker-compose.yml`
- `.dockerignore`
- `.env.docker.example`
- `.env.docker`
- `.gitignore` 是否已加入 `.env.docker`
- Django：`docker-compose.yml` 是否包含 `db` service、healthcheck、`mysql_data` volume
- Next.js：`docker-compose.yml` 是否包含 `web` service、volume 與對應 dev command

---

## Step 3：啟動環境

若使用者要求 up，先確認 Docker 可用：

```bash
docker --version
docker compose version
```

再執行：

```bash
bash scripts/agent-docker-local.sh up
```

若 Docker 未安裝或 daemon 未啟動，清楚回報需要使用者啟動 Docker Desktop / Docker Engine。

---

## 安全原則

- 不覆蓋既有 Docker 檔案，除非使用者明確要求 `DOCKER_LOCAL_FORCE=1`
- 不提交 `.env.docker`
- 不自動改 production settings
- 不自動修改 Django settings；若專案尚未支援 `DATABASE_URL` 或 MySQL `DATABASES` 設定，回報需要使用者或 Dev Agent 補上
- 不自動修改 Next.js production env；若 build 需要環境變數，回報需要使用者補 `.env.local` 或 CI Secrets
