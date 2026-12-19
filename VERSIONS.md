# VERSIONS · v0.1.0（第一版）

基线日期 2026-12-19 ｜ 生效区间 2026-12-19 — 2027-04-10

规则：一行一改，升级另起一行，不覆盖旧行。改这里的同时必须改 `requirements.txt` / `requirements-dev.txt`；精确清单以 `requirements.lock.txt` 为准。

## 容器镜像（docker-compose.yml 锁定）

| 组件 | 镜像 | 宿主端口 |
|---|---|---|
| PostgreSQL + pgvector | `pgvector/pgvector:pg17` | `127.0.0.1:5433 → 5432` |
| Redis | `redis:8-alpine` | `127.0.0.1:6380 → 6379` |

本仓 compose 只跑上面两个；Milvus / etcd / MinIO 不在第一版里。Ollama 跑在本机（不进 compose）。

## 本地模型与 RAG 编排（第一版，0 元）

| 用途 | 用什么 | 说明 |
|---|---|---|
| LLM | Ollama `qwen3.5:4b` | 本机已有 |
| embedding | Ollama `bge-m3` | 1024 维，`ollama pull bge-m3` |
| rerank | `BAAI/bge-reranker-v2-m3` | LangChain `CrossEncoderReranker` 本地跑 |
| RAG 编排 | LangChain | `langchain-ollama`、`langchain-text-splitters`、`langchain-community`、LCEL |

LangChain 依赖 2026-12-19 已提前装好（原计划 W3–W4），见下表。

## Python 依赖（v0.1.0，`.venv` 实测）

| 依赖 | 版本 | 用途 |
|---|---|---|
| fastapi | 0.168.3 | 接口框架 |
| uvicorn | 0.58.0 | ASGI 运行，端口 8001 |
| pydantic | 2.14.4 | 请求响应校验（随 fastapi） |
| pydantic-settings | 2.16.4 | 读取 `.env` 配置 |
| sqlalchemy | 2.1.10 | ORM（先用同步） |
| alembic | 1.20.1 | 数据库迁移 |
| psycopg[binary] | 3.3.10 | PostgreSQL 驱动 |
| pgvector | 0.5.1 | SQLAlchemy 向量类型 |
| redis | 5.3.1 | 缓存/限流/队列连接（arq 要求 `<6`） |
| arq | 0.28.0 | 异步任务队列 |
| httpx | 0.29.0 | 调外部 API 与测试客户端 |
| langchain-core | 1.9.5 | LangChain 核心（LCEL / Document） |
| langchain-ollama | 1.2.0 | ChatOllama / OllamaEmbeddings |
| langchain-text-splitters | 1.2.0 | RecursiveCharacterTextSplitter |
| langchain-community | 0.4.2 | PyPDFLoader / TextLoader |
| pytest | 9.2.0 | 测试（开发） |
| ruff | 0.17.8 | 静态检查（开发） |

完整清单见 `requirements.lock.txt`（72 个包，含开发依赖）。一致性校验：`pip check` → `No broken requirements found`。

## 本机环境

- Python 3.11.9（`.venv`）
- Docker Desktop

## 变更记录

| 日期 | 版本 | 变更 |
|---|---|---|
| 2026-12-19 | v0.1.0 | 第一版骨架：`app/`（main / core / routers）+ `tests/`（2 个测试）；compose：pgvector/pgvector:pg17（5433）+ redis:8-alpine（6380）；依赖：FastAPI + SQLAlchemy 2.x + Alembic + psycopg + pgvector + Redis + ARQ + httpx + pytest + ruff；`.venv` 新建，pytest 2 passed、ruff 全过、pip check 无冲突；本地模型 Ollama（qwen3.5:4b / bge-m3 / bge-reranker-v2-m3）+ RAG 编排 LangChain，预算 0 元；提前装 LangChain 依赖并 smoke test（OllamaEmbeddings 1024 维 / ChatOllama 正常） |
