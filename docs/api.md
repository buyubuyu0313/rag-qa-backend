# rag-qa-backend 接口契约

规则：**改接口先改这里，再改 `app/`，最后补 `tests/`。** 三处对不上不算完成。

## GET /health

已实现（骨架阶段）。

| 项 | 值 |
|---|---|
| 成功 | 200 `{"status":"ok","service":"rag-qa-backend"}` |
| 用途 | 只证明服务能独立启动，不代表数据库或检索链路可用 |

## 后续接口

`/auth`、`/knowledge-bases`、`/documents`、`/chat` 等按 `rag_daily.md` 逐周落地；落地前先在本文档写清请求、成功响应、错误码和验收命令。
