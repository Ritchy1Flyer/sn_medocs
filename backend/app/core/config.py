from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "PharmaSN API"
    debug: bool = False

    database_url: str = "postgresql://pharmasn:pharmasn_pass@db:5432/pharmasn"

    secret_key: str = "change-me-in-production-use-openssl-rand-hex-32"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60 * 24  # 24h
    refresh_token_expire_days: int = 30

    cors_origins: list[str] = ["*"]

    class Config:
        env_file = ".env"


settings = Settings()
