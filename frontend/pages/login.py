import streamlit as st

from components.base_layout import header, footer
from src.login import login

header("centered") 

with st.form("login_form"):
    st.subheader("Inicio de Sesión")
    user = st.text_input("Usuario")
    password = st.text_input("Contraseña", type="password")
    submitted = st.form_submit_button("Ingresar")

    if submitted:
        if login(user, password):
            print(f"LOGIN USER: {user}")
            st.rerun()
        else:
            st.error("Usuario inexistente o contraseña incorrecta.")

footer()