import streamlit as st

from components.base_layout import header, footer
from components.orders import list_orders_component, add_order_button, show_created_order
from src.orders import get_orders

header()

orders = get_orders()
add_order_button()
show_created_order()

col_orders_pendientes, col_orders_procesando, col_orders_completadas = st.columns([1, 1, 1])
orders_pendientes = orders["PENDIENTE"]
orders_procesando = orders["PROCESANDO"]
orders_completadas = orders["COMPLETADA"]

with col_orders_pendientes:
    st.markdown("#### 🔴 Pendientes", text_alignment="center")
    list_orders_component(orders_pendientes)

with col_orders_procesando:
    st.markdown("#### 🟡 :gray[Procesando]", text_alignment="center")
    list_orders_component(orders_procesando)

with col_orders_completadas:
    st.markdown("#### 🟢 :green[Completadas]", text_alignment="center")
    list_orders_component(orders_completadas)

footer()