import streamlit as st

if not st.session_state.get("logged", False):
    nav_pages = [st.Page("./pages/login.py")]
else: 
    nav_pages = []

st.navigation(nav_pages).run()