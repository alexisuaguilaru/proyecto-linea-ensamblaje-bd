from mimesis import Schema
import pandas as pd

from src.utils import get_default_field

workstation_conditions = {
    "EXCELENTE": 0.85,
    "NORMAL": 0.15,
    "FALLA": 0.,
    "MANTENIMIENTO": 0.,
}

workstations = [
    "Ensamblaje", "Soldadura", "Pruebas", "Empaque", "Calidad",
    "CNC", "Fresado", "Torno", "Pintura", "Inspección",
    "Prototipado", "Reparación", "Mantenimiento", "Calibración", "Diseño",
    "Programación", "Estampado", "Moldeado", "Fundición", "Pulido",
    "Esmerilado", "Corte", "Taladrado", "Acabado", "Limpieza",
    "Almacén", "Embarque", "Recepción", "Clasificación", "Doblar",
    "SMT", "DIP", "Retrabajo", "Burn-in", "Etiquetado",
    "Automatización", "Robótica", "Impresión", "Troquelado", "Termofijado",
    "Inyección", "Extrusión", "Laminación", "Serigrafía", "Sublimación",
    "Ensayo", "Empalme", "Precisión", "Medición", "Monitoreo"
]

def get_data_estaciones_trabajo() -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "id_estacion_trabajo": field("numeric.integer_number", start=10**5, end=10**6-1),
        "condicion_funcionamiento": field("random.weighted_choice", choices=workstation_conditions),
        "ultimo_mantenimiento": field("datetime.date", start=2025, end=2026),
        "tiempo_evaluacion": field("numeric.float_number", start=1, end=9, precision=2),
    }

    schema = Schema(schema=schema_definition, iterations=len(workstations))
    estaciones_trabajo = schema.create()
    
    df_estaciones_trabajo = pd.DataFrame(data=estaciones_trabajo)
    df_estaciones_trabajo["nombre"] = workstations
    df_estaciones_trabajo.__table_name__ = "EstacionesTrabajo"
    return df_estaciones_trabajo