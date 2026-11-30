import streamlit as st

if not st.session_state.get("logged", False):
    nav_pages = [st.Page("./pages/login.py", title="Inicio de Sesión")]
else: 
    nav_pages = [st.Page("./pages/orders.py", title="Ordenes")]

st.navigation(nav_pages).run()