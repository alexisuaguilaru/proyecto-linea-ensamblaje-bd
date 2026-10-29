from typing import List

import pandas as pd

from .proveedores import get_data_proveedores
from .materias_primas import get_data_materias_primas
from .productos import get_data_productos
from .requerimientos import get_data_requerimientos
from .estaciones_trabajo import get_data_estaciones_trabajo
from .etapas_produccion import get_data_etapas_produccion

def get_all_data() -> List[pd.DataFrame]:
    proveedores = get_data_proveedores()
    materias_primas = get_data_materias_primas(proveedores)
    productos = get_data_productos()
    requerimientos = get_data_requerimientos(materias_primas, productos)
    estaciones_trabajo = get_data_estaciones_trabajo()
    etapas_produccion = get_data_etapas_produccion(estaciones_trabajo, productos)

    return [
        proveedores,
        materias_primas,
        productos,
        requerimientos,
        estaciones_trabajo,
        etapas_produccion,
    ]