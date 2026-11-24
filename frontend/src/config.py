from pydantic import SecretStr
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    host: SecretStr = "127.0.0.1"
    port: SecretStr = "3306"
    database: SecretStr = "LineaEnsamblaje"

settings = Settings()