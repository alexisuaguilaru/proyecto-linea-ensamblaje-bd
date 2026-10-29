from mimesis import Schema
import pandas as pd

from src.utils import get_default_field

def get_data_requerimientos(
        df_materias_primas: pd.DataFrame, 
        df_productos: pd.DataFrame,
        num_requerimientos: int = 50,
    ) -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "id_materia_prima": field("choice", items=df_materias_primas["id_materia_prima"].to_list(), length=20),
        "cantidad": field("numeric.integers", start=1, end=20, n=20),
    }

    schema = Schema(schema=schema_definition, iterations=num_requerimientos)
    requerimientos = schema.create()

    df_list_requerimientos = []
    for id_producto, data_requerimientos in zip(df_productos["id_producto"], requerimientos):
        df_requerimiento = pd.DataFrame(data=data_requerimientos)
        df_requerimiento["id_producto"] = id_producto
        df_list_requerimientos.append(df_requerimiento)

    df_requerimientos = pd.concat(df_list_requerimientos)
    df_requerimientos.__table_name__ = "Requerimientos"
    return df_requerimientos