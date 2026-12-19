from app.core.config import Settings


def _clear(monkeypatch):
    for key in (
        "APP_NAME",
        "APP_VERSION",
        "APP_ENV",
        "DATABASE_URL",
        "REDIS_URL",
        "OLLAMA_BASE_URL",
        "LLM_MODEL",
        "EMBED_MODEL",
        "RERANK_MODEL",
        "EMBEDDING_DIM",
    ):
        monkeypatch.delenv(key, raising=False)


def test_defaults(monkeypatch):
    _clear(monkeypatch)
    s = Settings(_env_file=None)
    assert s.app_name == "rag-qa-backend"
    assert s.app_version == "0.1.0"
    assert s.database_url.endswith("/rag_qa")
    assert s.redis_url.startswith("redis://")
    assert s.ollama_base_url == "http://127.0.0.1:11434"
    assert s.llm_model == "qwen3.5:4b"
    assert s.embed_model == "bge-m3"
    assert s.rerank_model == "BAAI/bge-reranker-v2-m3"
    assert s.embedding_dim == 1024


def test_env_override(monkeypatch):
    _clear(monkeypatch)
    monkeypatch.setenv("OLLAMA_BASE_URL", "http://127.0.0.1:19999")
    monkeypatch.setenv("LLM_MODEL", "other-model")
    monkeypatch.setenv("EMBEDDING_DIM", "512")
    s = Settings(_env_file=None)
    assert s.ollama_base_url == "http://127.0.0.1:19999"
    assert s.llm_model == "other-model"
    assert s.embedding_dim == 512


def test_reads_dotenv(monkeypatch, tmp_path):
    _clear(monkeypatch)
    env = tmp_path / ".env"
    env.write_text("EMBED_MODEL=from-dotenv\nEMBEDDING_DIM=768\n", encoding="utf-8")
    s = Settings(_env_file=str(env))
    assert s.embed_model == "from-dotenv"
    assert s.embedding_dim == 768
