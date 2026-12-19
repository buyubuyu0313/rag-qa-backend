from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "rag-qa-backend"
    app_version: str = "0.1.0"
    app_env: str = "dev"
    database_url: str = "postgresql+psycopg://rag:changeme@127.0.0.1:5433/rag_qa"
    redis_url: str = "redis://127.0.0.1:6380/0"


@lru_cache
def get_settings() -> Settings:
    return Settings()
