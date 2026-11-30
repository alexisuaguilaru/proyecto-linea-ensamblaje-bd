import json
import datetime

from mimesis import Schema
import pandas as pd
import uuid7

from src.utils import get_default_field

def get_data_orders(
        df_productos: pd.DataFrame,
        num_orders: int = 150,
    ) -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "comprador": field("person.full_name"),
        "fecha_peticion": field("datetime.date", start=2026, end=2026),
        "id_productos": field("choice", items=df_productos["id_producto"].to_list(), length=5, unique=True),
        "cantidad_productos": field("numeric.integers", start=2, end=20, n=5),
    }

    schema = Schema(schema=schema_definition, iterations=num_orders)
    orders = schema.create()

    for order in orders:
        id_productos = order.pop("id_productos")
        cantidad_productos = order.pop("cantidad_productos")
        products = [{"id_producto": id_producto, "cantidad_unidades": cantidad_unidades} for id_producto, cantidad_unidades in zip(id_productos, cantidad_productos)]
        order["productos"] = json.dumps(products)
    
    df_orders = pd.DataFrame(data=orders)
    current_date = datetime.date.today()
    df_orders.query("fecha_peticion <= @current_date", inplace=True)
    df_orders["id_orden"] = [uuid7.create() for _ in range(len(df_orders))]
    return df_orders