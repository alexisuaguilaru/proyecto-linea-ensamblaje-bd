from mimesis import Schema
import pandas as pd
import numpy as np

from src.utils import get_default_field

def get_data_etapas_produccion(
        df_estaciones_trabajo: pd.DataFrame,
        df_productos: pd.DataFrame,
    ) -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "id_estacion_trabajo": field("choice", items=df_estaciones_trabajo["id_estacion_trabajo"].to_list(), length=10, unique=True),
        "tiempo_completar_operacion": field("numeric.floats", start=10, end=10**4-1, precision=4, n=10),
    }

    schema = Schema(schema=schema_definition, iterations=len(df_productos))
    etapas_produccion = schema.create()

    df_list_etapas_produccion = []
    num_sequence = np.arange(1, 11)
    for id_producto, data_etapas in zip(df_productos["id_producto"], etapas_produccion):
        df_product = pd.DataFrame(data=data_etapas)
        df_product["id_producto"] = id_producto
        df_product["numero_secuencia"] = num_sequence
        df_list_etapas_produccion.append(df_product)

    df_etapas_produccion = pd.concat(df_list_etapas_produccion)
    df_etapas_produccion.__table_name__ = "EtapasProduccion"
    return df_etapas_produccion