import streamlit as st
import mariadb

from src.config import settings

def create_connection(user: str, password: str) -> None|mariadb.Connection:
    try: 
        connection = mariadb.connect(
            user = user,
            password = password,
            host = settings.MARIADB_HOST.get_secret_value(),
            port = int(settings.MARIADB_PORT.get_secret_value()),
            database = settings.MARIADB_DATABASE.get_secret_value(),
        )
        return connection
    except mariadb.Error as e:
        print(f"Error de conexión con MariaDB: {e}")
        return None

def get_connection() -> mariadb.Connection:
    return st.session_state.connection