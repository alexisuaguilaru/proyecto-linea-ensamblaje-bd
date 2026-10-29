from mimesis import Schema
import pandas as pd

from src.utils import get_default_field

industries = ["metal", "electrónica", "hardware", "aislante", "plástico", "textiles"]

def get_data_proveedores(
        num_proveedores: int = 100,
    ) -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "id_proveedor": field("numeric.integer_number", start=10**5, end=10**6-1),
        "nombre": field("person.full_name"),
        "categorias": field("choice", items=industries, length=4, unique=True),
    }

    schema = Schema(schema=schema_definition, iterations=num_proveedores)
    proveedores = schema.create()

    df_proveedores = pd.DataFrame(data=proveedores)
    df_proveedores["categorias"] = df_proveedores["categorias"].apply(lambda values: ",".join(values))
    df_proveedores.__table_name__ = "Proveedores"
    return df_proveedores