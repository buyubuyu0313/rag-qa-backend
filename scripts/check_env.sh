#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/.." || exit 1
echo "== rag-qa-backend 环境自检 =="
docker info >/dev/null 2>&1 && echo "docker: up" || echo "docker: down（先打开 Docker Desktop）"
docker compose ps 2>/dev/null
for p in 5433 6380; do
  if python3 -c "import socket, sys; s = socket.socket(); s.settimeout(1); sys.exit(0 if s.connect_ex(('127.0.0.1', $p)) == 0 else 1)"; then
    echo "port $p: OK"
  else
    echo "port $p: DOWN"
  fi
done
if [ -x .venv/bin/python ]; then
  echo "python: $(.venv/bin/python -V 2>&1)"
  .venv/bin/python - <<'PY'
import importlib

for name in [
    "fastapi",
    "uvicorn",
    "pydantic_settings",
    "sqlalchemy",
    "alembic",
    "psycopg",
    "pgvector",
    "redis",
    "arq",
    "httpx",
]:
    try:
        importlib.import_module(name)
        print(f"import {name}: OK")
    except Exception as exc:
        print(f"import {name}: FAIL ({exc})")
PY
else
  echo "python: .venv 缺失"
fi
