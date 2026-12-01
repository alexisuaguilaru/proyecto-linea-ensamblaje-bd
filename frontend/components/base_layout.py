import streamlit as st

def header(layout: str = "wide"):
    st.set_page_config(
        "Proyecto de Línea de Ensamble",
        page_icon = "🏭",
        layout = layout,
    )

    st.title("Línea de Ensamble")

def footer():
    with st.bottom:
        st.caption(
            'Proyectado elaborado por [Alexis Aguilar](https://github.com/alexisuaguilaru/) para la materia de Base de Datos Avanzadas impartida en la [ENES Unidad Morelia](https://enesmorelia.unam.mx/)', 
            text_alignment = "center",
        )