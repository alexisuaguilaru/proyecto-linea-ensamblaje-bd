from pydantic import SecretStr
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    MARIADB_HOST: SecretStr = "127.0.0.1"
    MARIADB_PORT: SecretStr = "3306"
    MARIADB_DATABASE: SecretStr = "LineaEnsamblaje"

settings = Settings()