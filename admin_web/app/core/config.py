from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    database_url: str = "postgresql://pharmasn:pharmasn_pass@db:5432/pharmasn"
    secret_key: str = "change-me-in-production-use-openssl-rand-hex-32"
    session_max_age: int = 60 * 60 * 8  # 8h

    class Config:
        env_file = ".env"


settings = Settings()
