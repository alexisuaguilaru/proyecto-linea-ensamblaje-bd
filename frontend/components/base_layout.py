import streamlit as st

def header(layout: str = "wide"):
    st.set_page_config(
        "Proyecto de Línea de Ensamble",
        page_icon = "🏭",
        layout = layout,
        initial_sidebar_state = "collapsed",
    )

    st.markdown(
        """
        <style>
            [data-testid="stSidebar"] {display: none;}
            [data-testid="collapsedControl"] {display: none;}
        </style>
        """,
        unsafe_allow_html=True,
    )

    st.title("Línea de Ensamble")

def footer():
    with st.bottom:
        st.caption(
            'Proyectado elaborado por [Alexis Aguilar](https://github.com/alexisuaguilaru/) para la materia de Base de Datos Avanzadas impartida en la [ENES Unidad Morelia](https://enesmorelia.unam.mx/)', 
            text_alignment = "center",
        )