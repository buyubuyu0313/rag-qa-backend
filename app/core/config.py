from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "rag-qa-backend"
    app_version: str = "0.1.0"
    app_env: str = "dev"
    database_url: str = "postgresql+psycopg://rag:changeme@127.0.0.1:5433/rag_qa"
    redis_url: str = "redis://127.0.0.1:6380/0"

    # 本地模型：Ollama（0 元）
    ollama_base_url: str = "http://127.0.0.1:11434"
    llm_model: str = "qwen3.5:4b"
    embed_model: str = "bge-m3"
    rerank_model: str = "BAAI/bge-reranker-v2-m3"
    embedding_dim: int = 1024


@lru_cache
def get_settings() -> Settings:
    return Settings()
