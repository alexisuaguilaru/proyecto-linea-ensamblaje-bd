import io
from typing import Any
import datetime

import pandas as pd
import numpy as np

def dump_data_to_file(
        sql_file: io.TextIOWrapper, 
        table: pd.DataFrame,
    ) -> None:
    sql_file.write(_insert_header(table))
    sql_file.write(_insert_values(table))

def insert_comments_header(
        sql_file: io.TextIOWrapper,
    ) -> None:
    comments_header = (
        "--------------------\n"
        "-- ETAPA 02: Población de tablas (DML) de la Base de Datos.\n"
        "--  Poblado de las tablas empleando datos generados sintéticamente\n"
        "--  Los datos fueron generados con `mimesis` principalmente y se auxilio de la IA para definir ciertos valores y categorías\n"
        "--  El proceso completo en código se encuentra en la carpeta `./data` del proyecto\n"
        "--------------------\n\n"
    )
    sql_file.write(comments_header)

def _insert_header(table: pd.DataFrame) -> str:
    table_name = table.__table_name__
    columns = ", ".join(table.columns)
    return f"INSERT INTO {table_name} ({columns}) VALUES \n"

def _insert_values(table: pd.DataFrame) -> str:
    inserts = ""
    for row in table.iloc:
        insert = ", ".join((_stringify(value) for value in row))
        inserts += f"\t({insert}),\n"
    
    inserts = inserts[:-2]+";\n\n"
    return inserts

def _stringify(value: Any) -> str:
    dtype = type(value)
    if dtype in [np.int64, np.float64, int, float]:
        return str(value)
    elif dtype in [str, datetime.date]:
        return f"'{value}'"
    else:
        raise Exception(f"{dtype} not considered")