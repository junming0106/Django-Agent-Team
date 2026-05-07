#!/usr/bin/env bash
# Generate a conservative local Docker environment for a Django or Next.js project.

set -euo pipefail

mode="${1:-plan}"
python_image="${PYTHON_DOCKER_IMAGE:-python:3.12-slim}"
node_image="${NODE_DOCKER_IMAGE:-node:22-slim}"
port="${DJANGO_DOCKER_PORT:-8000}"
next_port="${NEXT_DOCKER_PORT:-3000}"
mysql_image="${MYSQL_DOCKER_IMAGE:-mysql:8.4}"
mysql_port="${MYSQL_DOCKER_PORT:-3306}"
force="${DOCKER_LOCAL_FORCE:-0}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

is_django=0
is_next=0

if [ -f "manage.py" ]; then
  is_django=1
fi

if [ -f "package.json" ] && grep -q '"next"' package.json; then
  is_next=1
fi

if [ "$is_django" -eq 0 ] && [ "$is_next" -eq 0 ]; then
  echo "FAIL no supported project detected. Run from a Django or Next.js project root." >&2
  exit 1
fi

settings_module=""
project_module=""

if [ "$is_django" -eq 1 ]; then
  settings_module="$(
    { grep -E "DJANGO_SETTINGS_MODULE" manage.py 2>/dev/null || true; } |
      sed -E "s/.*['\"]([^'\"]+)['\"].*/\1/" |
      head -1
  )"
  settings_module="${settings_module:-config.settings}"
  project_module="${settings_module%%.*}"
fi

write_file() {
  local path="$1"
  local label="$2"

  if [ -f "$path" ] && [ "$force" != "1" ]; then
    printf "%b\n" "${YELLOW}SKIP${NC} $path already exists"
    return 0
  fi

  printf "%b\n" "${GREEN}WRITE${NC} $path ($label)"
  case "$path" in
    Dockerfile)
      if [ "$is_django" -eq 1 ]; then
        cat > "$path" <<EOF
FROM ${python_image}

ENV PYTHONDONTWRITEBYTECODE=1 \\
    PYTHONUNBUFFERED=1 \\
    PIP_NO_CACHE_DIR=1

WORKDIR /app

RUN apt-get update \\
    && apt-get install -y --no-install-recommends build-essential curl default-libmysqlclient-dev pkg-config \\
    && rm -rf /var/lib/apt/lists/*

COPY . .

RUN if [ -f requirements.txt ]; then \\
      pip install -r requirements.txt; \\
    elif [ -f pyproject.toml ] && grep -q "^\\[project\\]" pyproject.toml; then \\
      pip install -e .; \\
    else \\
      pip install "Django>=4,<6" pytest pytest-django; \\
    fi \\
    && pip install "mysqlclient>=2.2" dj-database-url

EXPOSE 8000

CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
EOF
      else
        cat > "$path" <<EOF
FROM ${node_image}

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 3000

CMD ["npm", "run", "dev", "--", "--hostname", "0.0.0.0", "--port", "3000"]
EOF
      fi
      ;;
    docker-compose.yml)
      if [ "$is_django" -eq 1 ]; then
        cat > "$path" <<EOF
services:
  web:
    build:
      context: .
      dockerfile: Dockerfile
    command: sh -c "python manage.py migrate && python manage.py runserver 0.0.0.0:8000"
    env_file:
      - .env.docker
    environment:
      DJANGO_SETTINGS_MODULE: ${settings_module}
    ports:
      - "${port}:8000"
    volumes:
      - .:/app
    depends_on:
      db:
        condition: service_healthy

  db:
    image: ${mysql_image}
    env_file:
      - .env.docker
    ports:
      - "${mysql_port}:3306"
    volumes:
      - mysql_data:/var/lib/mysql
    healthcheck:
      test: ["CMD-SHELL", "mysqladmin ping -h 127.0.0.1 -u\$\$MYSQL_USER -p\$\$MYSQL_PASSWORD"]
      interval: 5s
      timeout: 5s
      retries: 10

volumes:
  mysql_data:
EOF
      else
        cat > "$path" <<EOF
services:
  web:
    build:
      context: .
      dockerfile: Dockerfile
    command: npm run dev -- --hostname 0.0.0.0 --port 3000
    env_file:
      - .env.docker
    ports:
      - "${next_port}:3000"
    volumes:
      - .:/app
      - /app/node_modules
      - /app/.next
EOF
      fi
      ;;
    .dockerignore)
      cat > "$path" <<'EOF'
.git
.github
.claude
.venv
venv
env
__pycache__
*.pyc
*.pyo
.pytest_cache
.mypy_cache
.ruff_cache
.coverage
htmlcov
node_modules
.next
out
staticfiles
media
db.sqlite3
.env
.env.*
!.env.docker
!.env.docker.example
EOF
      ;;
    .env.docker.example)
      if [ "$is_django" -eq 1 ]; then
        cat > "$path" <<EOF
SECRET_KEY=local-docker-only-change-me
DEBUG=True
DJANGO_SETTINGS_MODULE=${settings_module}
ALLOWED_HOSTS=localhost,127.0.0.1,0.0.0.0
MYSQL_DATABASE=django
MYSQL_USER=django
MYSQL_PASSWORD=django
MYSQL_ROOT_PASSWORD=django-root
MYSQL_HOST=db
MYSQL_PORT=3306
DATABASE_URL=mysql://django:django@db:3306/django
EOF
      else
        cat > "$path" <<EOF
NODE_ENV=development
NEXT_TELEMETRY_DISABLED=1
EOF
      fi
      ;;
    .env.docker)
      if [ "$is_django" -eq 1 ]; then
        cat > "$path" <<EOF
SECRET_KEY=local-docker-only-change-me
DEBUG=True
DJANGO_SETTINGS_MODULE=${settings_module}
ALLOWED_HOSTS=localhost,127.0.0.1,0.0.0.0
MYSQL_DATABASE=django
MYSQL_USER=django
MYSQL_PASSWORD=django
MYSQL_ROOT_PASSWORD=django-root
MYSQL_HOST=db
MYSQL_PORT=3306
DATABASE_URL=mysql://django:django@db:3306/django
EOF
      else
        cat > "$path" <<EOF
NODE_ENV=development
NEXT_TELEMETRY_DISABLED=1
EOF
      fi
      ;;
  esac
}

ensure_gitignore_entry() {
  local entry=".env.docker"

  if [ ! -f ".gitignore" ]; then
    printf "%b\n" "${GREEN}WRITE${NC} .gitignore (local Docker env exclusion)"
    printf "%s\n" "$entry" > .gitignore
    return 0
  fi

  if grep -qxF "$entry" .gitignore; then
    printf "%b\n" "${YELLOW}SKIP${NC} .gitignore already ignores $entry"
    return 0
  fi

  printf "%b\n" "${GREEN}UPDATE${NC} .gitignore (ignore $entry)"
  {
    printf "\n"
    printf "%s\n" "# Local Docker environment"
    printf "%s\n" "$entry"
  } >> .gitignore
}

print_plan() {
  echo "== Docker local plan =="
  if [ "$is_django" -eq 1 ]; then
    echo "Framework: Django"
    echo "Project module: ${project_module}"
    echo "Settings module: ${settings_module}"
    echo "Python image: ${python_image}"
    echo "Database image: ${mysql_image}"
    echo "Host port: ${port}"
    echo "Database host port: ${mysql_port}"
    echo "Database service: MySQL (service name: db)"
  else
    echo "Framework: Next.js"
    echo "Node image: ${node_image}"
    echo "Host port: ${next_port}"
  fi
  echo
  echo "Files to create when running init:"
  echo "- Dockerfile"
  echo "- docker-compose.yml"
  echo "- .dockerignore"
  echo "- .env.docker.example"
  echo "- .env.docker"
  echo "- .gitignore entry for .env.docker"
  echo
  echo "Generated docker-compose.yml includes:"
  if [ "$is_django" -eq 1 ]; then
    echo "- web service for Django"
    echo "- db service for MySQL"
    echo "- mysql_data named volume"
    echo "- DATABASE_URL=mysql://django:django@db:3306/django"
    echo
    echo "Your Django settings must read DATABASE_URL, or configure DATABASES with ENGINE=django.db.backends.mysql and HOST=db."
  else
    echo "- web service for Next.js"
    echo "- NODE_ENV=development"
    echo "- NEXT_TELEMETRY_DISABLED=1"
  fi
  echo
  echo "Run:"
  echo "  bash scripts/agent-docker-local.sh init"
  echo "  docker compose up --build"
}

case "$mode" in
  plan)
    print_plan
    ;;
  init)
    print_plan
    echo
    if [ "$is_django" -eq 1 ]; then
      write_file "Dockerfile" "Django app image"
    else
      write_file "Dockerfile" "Next.js app image"
    fi
    write_file "docker-compose.yml" "local web service"
    write_file ".dockerignore" "build context exclusions"
    write_file ".env.docker.example" "shareable local env template"
    write_file ".env.docker" "local env file"
    ensure_gitignore_entry
    echo
    echo "Next command:"
    echo "  docker compose up --build"
    ;;
  up)
    bash "$0" init
    docker compose up --build
    ;;
  *)
    echo "Usage: bash scripts/agent-docker-local.sh [plan|init|up]" >&2
    exit 2
    ;;
esac
