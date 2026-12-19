# rag-qa-backend · RAG 知识库问答后端

> 状态：**进行中**（2026-12-19 起）｜版本：**v0.1.0（第一版）**｜学习计划：`/Users/mac/rag-qa-backend/rag_daily.md`
> 起点 2026-12-21，寒假全职冲刺 2027-01-18 — 2027-02-28，2/28 冻结。
> 本仓在 `/Users/mac/rag-qa-backend`（`rag_daily.md` 就在本仓里）。2026-12-19 第一版：库 `rag_qa`、容器 `rag-qa-postgres` / `rag-qa-redis`、GitHub / Gitee 仓 `rag-qa-backend`。

## 目标

做出一个可公网访问、可评测、能讲清的 RAG 知识库问答后端：注册登录 + JWT 刷新 + 角色权限、知识库与文档上传（PDF/MD/TXT）、异步解析切片与向量化、混合检索 + 重排 + 引用来源、`/chat` SSE 流式回答 + 会话历史、Redis 限流缓存、统一错误与日志、测试与部署。

**本期不做**：Agent、GraphRAG、微调、K8s、Kafka、Elasticsearch；不碰 `RAG_GuangxiQA`。

## 技术栈

- API：FastAPI + Pydantic v2 + SQLAlchemy 2.0（先同步）+ Alembic
- 存储：PostgreSQL 17 + pgvector（宿主 `127.0.0.1:5433`）、Redis 8（宿主 `127.0.0.1:6380`）
- 异步与调用：ARQ（文档解析/切片/向量化）、httpx（外部请求 / 测试客户端）、LangChain（RAG 编排：loaders / splitter / OllamaEmbeddings / PGVector / LCEL）
- 测试与工具：pytest + httpx TestClient + ruff + Docker Compose + Nginx
- 本地模型（Ollama，0 元）：LLM `qwen3.5:4b`、embedding `bge-m3`（1024 维）、rerank `bge-reranker-v2-m3`；统一封装在 `app/rag/`，测试里 mock

## 目录（按功能长，不提前建空壳）

```text
rag-qa-backend/
├── app/
│   ├── main.py              # create_app + include router
│   ├── core/config.py       # pydantic-settings
│   └── routers/health.py    # GET /health
├── tests/                   # pytest + httpx
├── scripts/                 # check_env.sh、test.sh、push-all.sh
├── docs/
│   ├── api.md               # 接口契约：先改这里，再改代码，最后补测试
│   ├── notes.md             # 四栏笔记
│   └── ledger/              # 周账（文件名用周一日期）
├── data/  out/              # 原始语料与产物，不入 Git
├── docker-compose.yml       # postgres(pgvector) + redis
├── .env.example
├── pyproject.toml
├── requirements.txt / requirements-dev.txt / requirements.lock.txt
├── VERSIONS.md / bug_note.md / README.md
```

后续按学习计划长（RAG 周次 W1 = 2026-12-20 — 12-26 起）：W5 起加 `app/schemas/`、`app/core/{exceptions,logging}.py`；W6 加 `app/db/`、`app/models/`、`app/services/`、`alembic/`；W7—W8 加 `app/rag/`；W9 加 `app/workers/`、`app/rag/retrieval.py`、`app/rag/rerank.py`；W10 加 `Dockerfile`、Nginx 配置与部署脚本。

## 快速开始

```bash
cd /Users/mac/rag-qa-backend
source .venv/bin/activate
docker compose up -d
bash scripts/check_env.sh
bash scripts/test.sh
uvicorn app.main:app --port 8001
curl -s http://127.0.0.1:8001/health
```

- 数据库连接（DBeaver → PostgreSQL，连接名 `PostgreSQL@rag-qa-backend`）：Host `127.0.0.1`，Port `5433`，Database `rag_qa`，Username `rag`，Password 见本机 `.env` 的 `POSTGRES_PASSWORD`。连接没有保存用户名 / 密码：首次打开时先填 Username `rag` 与 Password 再 Test Connection。
- 进库后验证 pgvector：`CREATE EXTENSION IF NOT EXISTS vector;`
- 首次从 `.env.example` 复制 `.env` 后要填自己的密码；`.env` 不进 Git。

## 规则

- 改接口先改 `docs/api.md`，再改 `app/`，最后补 `tests/`；`bash scripts/test.sh` 全绿才算完成。
- `.env` 不准进 Git：`scripts/push-all.sh` 会查；发现 `.env` 被跟踪/暂存会直接拒绝。
- 每天收尾写日志 + `git commit`；坑记 `docs/notes.md` 与 `bug_note.md`。
- 记录分仓：蓝桥在 `/Users/mac/LanQiao_LianXi`，本仓只记 RAG 后端。
- 3 月维护期加练：`practice/rag_handwritten/` 手搓一版 RAG 核心（不用 LangChain，同一套 Ollama），跟主线 LangChain 版对照；不写第二套后端。
- 依赖变更同步 `requirements*.txt`、`requirements.lock.txt`、`VERSIONS.md`。
- 每天开工可跑 `bash scripts/check_env.sh`，确认 Docker、端口、`.venv` 导入都正常。
