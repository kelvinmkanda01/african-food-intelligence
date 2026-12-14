from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict


# Neon CLI writes to .env when it already exists; otherwise it creates .env.local.
# Match that behaviour so the application reads the file Neon actually updates.
ENV_FILE = ".env" if Path(".env").exists() else ".env.local"


class Settings(BaseSettings):
    database_url: str
    app_env: str = "development"
    log_level: str = "INFO"

    model_config = SettingsConfigDict(
        env_file=ENV_FILE,
        env_file_encoding="utf-8",
        extra="ignore",
    )


def get_settings() -> Settings:
    return Settings()
