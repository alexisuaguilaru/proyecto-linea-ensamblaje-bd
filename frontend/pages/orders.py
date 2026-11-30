import streamlit as st
import pandas as pd

from src.orders import get_orders, search_order

def list_orders_component(group_orders: pd.DataFrame):
    with st.container(height=500, border=True, horizontal_alignment="center"):
        for order in group_orders.iloc:
            id_order = order.loc["id_orden"]
            st.button(label= f"Orden {id_order.split("-")[-1]}", key=id_order, width="stretch", on_click=show_order, args=[id_order])

@st.dialog("Información sobre Orden")
def show_order(id_order: str):
    total_price, products_order = search_order(id_order)

    if not total_price:
        st.markdown("Información no encontrada de orden con ID: {id_order}")
    else:
        st.markdown(f"**Orden**: {id_order}")
        st.markdown(f"**Total** (MXN): {total_price:,}")
        st.table(products_order)
orders = get_orders()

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