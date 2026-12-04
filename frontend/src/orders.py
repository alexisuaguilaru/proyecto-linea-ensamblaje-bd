import json
from decimal import Decimal

import streamlit as st
import pandas as pd

from src.database import get_connection

ORDER_STATUS = ["PENDIENTE", "PROCESANDO", "COMPLETADA"]

def get_orders() -> dict[str, pd.DataFrame]:
    connection = get_connection()
    
    with connection.cursor() as cursor:
        cursor.execute("SELECT * FROM view__ordenes")
        raw_orders = cursor.fetchall()

    data_orders = pd.DataFrame(raw_orders, columns=["id_orden", "comprador", "fecha_peticion", "estado"])
    grouped_orders = data_orders.groupby("estado")

    orders = dict()
    for status in ORDER_STATUS:
        try:
            orders[status] = grouped_orders.get_group(status)
        except:
            orders[status] = pd.DataFrame(columns=["id_orden", "comprador", "fecha_peticion", "estado"])

    return orders

def search_order(id_order: str) -> tuple[Decimal|None, pd.DataFrame]:
    connection = get_connection()

    total_price = None
    products_order = []

    try:
        with connection.cursor() as cursor:
            cursor.callproc("sp__BuscarOrden", (id_order, None))

            if not cursor.sp_outparams:    
                total_price = cursor.fetchone()[0]
                cursor.nextset()
                products_order = cursor.fetchall()
    except:
        pass
    
    products_order = pd.DataFrame(products_order, columns=["Producto", "Unidades", "Subtotal (MXN)", "Estado"])
    products_order["Estado"] = products_order["Estado"].apply(_format_status_text)
    products_order["Unidades"] = products_order["Unidades"].apply(lambda units: f"{units:,}")
    products_order["Subtotal (MXN)"] = products_order["Subtotal (MXN)"].apply(lambda subtotal: f"{subtotal:,}")
    return total_price, products_order

def create_order(client_name: str, order: dict) -> str:
    connection = get_connection()
    with connection.cursor() as cursor:
        products = _format_order(order)
        cursor.execute("SET @_temp_id_orden = NULL")
        cursor.execute("CALL sp__CrearOrden(?, NULL, ?, @_temp_id_orden)", (client_name, products))
        cursor.execute("SELECT @_temp_id_orden")
        id_order = cursor.fetchone()[0]
    print(f"ORDER CREATED: {id_order}")
    return id_order

def delete_order(id_order: str) -> None:
    connection = get_connection()
    with connection.cursor() as cursor:
        cursor.callproc("sp__EliminarOrden", (id_order, None))

def _format_status_text(status_text: str) -> str:
    if status_text == "PENDIENTE":
        status_text = f":gray[{status_text}]"
    elif status_text == "COMPLETADA":
        status_text = f":green[{status_text}]"
    
    return status_text

def _format_order(order: dict) -> str:
    formatted_order = []
    for id_product, units in order.items():
        formatted_order.append({"id_producto": int(id_product), "cantidad_unidades": units})
    return json.dumps(formatted_order)