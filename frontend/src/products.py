import streamlit as st
import pandas as pd

from src.database import get_connection

st.cache_data(ttl=180)
def get_products() -> pd.DataFrame:
    connection = get_connection()

    with connection.cursor() as cursor:
        cursor.execute("SELECT * FROM view__cantidad_producto")
        raw_products = cursor.fetchall()

    data_products = pd.DataFrame(raw_products, columns=["id_producto", "nombre_producto", "precio", "cantidad"])
    data_products.drop(columns=["cantidad"], inplace=True)
    return data_products