from mimesis import Schema
import pandas as pd

from src.utils import get_default_field

products = [
    "Lámpara LED", "Carcasa", "Casco", "Silla", "Mesa", "Zapatilla", "Mochila", "Cable USB",
    "Conector", "Placa base", "Radiador", "Tubería", "Válvula", "Interruptor", "Enchufe",
    "Carrito", "Carpa", "Colchón", "Almohada", "Cojín", "Cortina", "Alfombra", "Guante",
    "Mascarilla", "Delantal", "Estuche", "Cartera", "Cinturón", "Sombrero", "Chaleco",
    "Sudadera", "Chaqueta", "Pantalón", "Camisa", "Botella", "Termo", "Lonchera",
    "Contenedor", "Caja", "Bandeja", "Cesto", "Maceta", "Taza", "Plato", "Cubierto",
    "Cuchillo", "Tijera", "Alicates", "Destornillador", "Taladro"
]

def get_data_productos(
        num_productos: int = 50,
    ) -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "id_producto": field("numeric.integer_number", start=10**5, end=10**6-1),
        "descripcion": field("text.text", quantity=2),
        "precio_unidad": field("numeric.float_number", start=100, end=10**6, precision=2),
        "cantidad": field("numeric.integer_number", start=1, end=500),
    }

    schema = Schema(schema=schema_definition, iterations=num_productos)
    productos = schema.create()
    
    df_productos = pd.DataFrame(data=productos)
    df_productos["nombre"] = products
    df_productos.__table_name__ = "Productos"
    return df_productos