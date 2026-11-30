import streamlit as st
import mariadb

from src.config import settings

def create_connection(user: str, password: str) -> None|mariadb.Connection:
    try: 
        connection = mariadb.connect(
            user = user,
            password = password,
            host = settings.host.get_secret_value(),
            port = int(settings.port.get_secret_value()),
            database = settings.database.get_secret_value(),
        )
        return connection
    except mariadb.Error as e:
        print(f"Error de conexión con MariaDB: {e}")
        return None

def get_connection() -> mariadb.Connection:
    return st.session_state.connection