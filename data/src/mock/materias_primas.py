from mimesis import Schema
import pandas as pd

from src.utils import get_default_field

materials_industries = {
    "metal": [
        "Aluminio", "Acero", "Cobre", "Latón", "Bronce", "Titanio", "Zinc", "Níquel", "Plomo", "Hierro",
        "Acero inoxidable", "Perfil T", "Varilla", "Lámina", "Tubo", "Platina", "Ángulo", "Brida",
        "Malla metálica", "Lingote"
    ],
    "electrónica": [
        "Resistencia", "Condensador", "Diodo", "Transistor", "Inductor", "Microcontrolador", "Microprocesador",
        "Placa PCB", "Conector", "Diodo LED", "Optoacoplador", "Relé", "Potenciómetro", "Cristal oscilador",
        "Zócalo", "Fusible", "Termistor", "Varistor", "Tiristor", "MOSFET", "Antena", "Display LCD",
        "Sensor IR", "Memoria Flash", "Regulador voltaje"
    ],
    "hardware": [
        "Tornillo", "Tuerca", "Perno", "Arandela", "Remache", "Abrazadera", "Pasador", "Espárrago",
        "Anillo elástico", "Grapa", "Tirafondo", "Anclaje", "Inserto roscado", "Cierre rápido", "Soporte",
        "Escuadra", "Cojinete", "Polea", "Engranaje", "Cadena", "Guía lineal", "Bisagra", "Resorte", "Muelle"
    ],
    "aislante": [
        "Fibra de vidrio", "Lana mineral", "Poliuretano", "Corcho", "Mica", "Baquelita", "Teflón",
        "Poliestireno", "Aerogel", "Caucho", "Espuma acústica", "Perlita", "Cerámica técnica", "Neopreno",
        "Silicona aislante", "Fibra cerámica", "Vinilo acústico", "Lana de roca", "Elastómero", "Poliéster expandido"
    ],
    "plástico": [
        "Polietileno", "Polipropileno", "PVC", "Poliestireno", "Policarbonato", "ABS", "Nailon", "Acrílico",
        "PET", "Poliuretano", "PTFE", "POM (Acetal)", "Resina epóxica", "Silicona", "Poliamida",
        "Elastómero termoplástico", "Celuloide", "Poliéster moldeable", "Polifenileno", "Polibutadieno"
    ],
    "textiles": [
        "Algodón", "Lana", "Seda", "Lino", "Poliéster textil", "Nailon textil", "Acrílico textil", "Rayón",
        "Spandex", "Kevlar", "Nomex", "Cordura", "Fieltro", "Terciopelo", "Lienzo", "Satén",
        "Mezclilla (Denim)", "Gasa", "Tafetán", "Fibra de carbono", "Fibra de vidrio textil", "Twill",
        "Oxford", "Lana merino", "Viscosa"
    ]
}

materials = sum(materials_industries.values(), [])

def get_data_materias_primas(
        df_proveedores: pd.DataFrame,
        num_materias_primas: int = 100,
    ) -> pd.DataFrame:
    field = get_default_field()
    schema_definition = lambda: {
        "id_materia_prima": field("numeric.integer_number", start=10**5, end=10**6-1),
        "id_proveedor": field("choice", items=df_proveedores["id_proveedor"].to_list()),
        "nombre": field("choice", items=materials),
        "cantidad": field("numeric.integer_number", start=1, end=1000),
    }

    schema = Schema(schema=schema_definition, iterations=num_materias_primas)
    materias_primas = schema.create()

    df_materias_primas = pd.DataFrame(data=materias_primas)
    df_materias_primas.__table_name__ = "MateriasPrimas"
    return df_materias_primas