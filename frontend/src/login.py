import streamlit as st

from src.database import create_connection

def login(user: str, password: str) -> bool:
    connection = create_connection(user, password)
    if connection:
        st.session_state.connection = connection
        st.session_state.logged = True
        return True
    else:
        st.session_state.logged = False
        return False