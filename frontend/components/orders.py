import streamlit as st
import pandas as pd

from src.orders import search_order, create_order, delete_order
from src.products import get_products

def list_orders_component(group_orders: pd.DataFrame):
    with st.container(height=500, border=True, horizontal_alignment="center"):
        for order in group_orders.iloc:
            id_order = order.loc["id_orden"]
            st.button(label= f"Orden {id_order.split("-")[-1]}", key=id_order, width="stretch", on_click=show_order, args=[id_order])

@st.dialog("Información sobre Orden")
def show_order(id_order: str):
    total_price, products_order = search_order(id_order)

    if not total_price:
        print(f"ORDER NOT FOUND: {id_order}")
        st.rerun()
    else:
        st.markdown(f"**Orden**: {id_order}")
        st.markdown(f"**Total** (MXN): {total_price:,}")
        st.table(products_order)
        if st.button("Eliminar orden"):
            delete_order(id_order)
            st.session_state["deleted_order"] = True
            st.rerun()

def add_order_button():
    return st.button("Añadir nueva orden", "add_order", on_click=add_new_order)

@st.dialog("Productos disponibles")
def add_new_order():
    new_order = st.session_state.get("new_order", {})
    if new_order != dict():
        col_total, col_confirm, col_reset = st.columns([1, 1, 1], vertical_alignment="center")
        with col_total:
            current_total = _calculate_total_order(new_order)
            st.markdown(f"Total: ${current_total:,}")
        with col_confirm:
            client_name = st.session_state.get("in_client_name")
            if client_name:
                if st.button("Confirmar orden",):
                    id_order = create_order(client_name, new_order)
                    reset_new_order()
                    del st.session_state["in_client_name"]
                    st.session_state["new_id_order"] = id_order 
                    st.rerun()
        with col_reset:
            st.button("Reiniciar orden", on_click=reset_new_order)                

    st.text_input(
        "Nombre del comprador:", 
        key = "in_client_name",
        max_chars = 128,
    )
    st.divider()
    new_order = st.session_state.get("new_order", {})
    add_product_buttons(new_order)

def add_product_buttons(new_order: dict) -> None:
    products = get_products()
    with st.container():
        for product in products.iloc:
            product_name = product.loc["nombre_producto"]
            price = product.loc["precio"]
            id_product = product.loc["id_producto"]
            st.number_input(
                label = f"*{product_name}* (${price:,}/cu)", 
                min_value = 0, 
                value = new_order.get(id_product, 0),
                max_value = 100,
                key = f"id_prod_{id_product}",
                on_change = update_new_order,
                args = [id_product],
            )

def show_created_order() -> None:
    if st.session_state.get("new_id_order"):
        st.toast("Se creó exitosamente la orden")
        del st.session_state["new_id_order"]

def show_deleted_order() -> None:
    if st.session_state.get("deleted_order"):
        st.toast("Se eliminó exitosamente la orden")
        del st.session_state["deleted_order"]

def update_new_order(id_product: int) -> None:
    new_order = st.session_state.get("new_order", {})
    product_units = st.session_state.get(f"id_prod_{id_product}", 0)
    new_order[id_product] = product_units
    st.session_state["new_order"] = new_order

def reset_new_order() -> None:
    for id_product in st.session_state["new_order"]:
        st.session_state[f"id_prod_{id_product}"] = 0
    del st.session_state["new_order"]

def _calculate_total_order(new_order: dict) -> float:
    products = get_products()
    total_order = 0
    for id_product, units in new_order.items():
        product_price = products.query(f"id_producto == {id_product}").iloc[0]["precio"]
        total_order += units*product_price
    return total_order