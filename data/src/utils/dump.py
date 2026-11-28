import io
from typing import Any
import datetime
from pathlib import Path

import pandas as pd
import numpy as np

def dump_data_to_dml_file(
        sql_file: io.TextIOWrapper, 
        table: pd.DataFrame,
        last_table: bool,
    ) -> None:
    sql_file.write(_insert_dml_header(table))
    sql_file.write(_insert_dml_values(table, last_table))

def dump_orders_to_orders_file(
        sql_file: io.TextIOWrapper, 
        orders_data: pd.DataFrame,
    ) -> None:
    procedure_call = "CALL sp__CrearOrden('{comprador}', '{fecha_peticion}', '{productos}', @id_orden);\n"
    for order in map(dict, orders_data.iloc[:-1].iloc):
        create_order = procedure_call.format_map(order)
        sql_file.write(create_order)

    order = dict(orders_data.iloc[-1])
    create_order = procedure_call.format_map(order)[:-1]
    sql_file.write(create_order)

def insert_dml_comments_header(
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

def insert_orders_comments_header(
        sql_file: io.TextIOWrapper,
    ) -> None:
    comments_header = (
        "--------------------\n"
        "-- ETAPA 06: Población de tablas de `Ordenes` y `OrdenesProductos`.\n"
        "--  Poblado de las tablas empleando el procedimiento almacenado `CrearOrden`\n"
        "--  Los datos fueron escogidos de forma aleatoria usando `mimesis` y los datos previamente generados\n"
        "--  El proceso completo en código se encuentra en la carpeta `./data` del proyecto\n"
        "--------------------\n\n"
    )
    sql_file.write(comments_header)

def write_sql_script(script_sql: io.TextIOWrapper, database_path: Path) -> None:
    for file_sql in database_path.iterdir():
        with open(file_sql, "r", encoding="utf8") as sql:
            script_sql.write(sql.read())
            script_sql.write("\n\n\n")

def _insert_dml_header(table: pd.DataFrame) -> str:
    table_name = table.__table_name__
    columns = ", ".join(table.columns)
    return f"INSERT INTO {table_name} ({columns}) VALUES \n"

def _insert_dml_values(table: pd.DataFrame, last_table: bool) -> str:
    inserts = ""
    for row in table.iloc:
        insert = ", ".join((_stringify(value) for value in row))
        inserts += f"\t({insert}),\n"

    if not last_table:
        inserts = inserts[:-2]+";\n\n"
    else:
        inserts = inserts[:-2]+";"
    return inserts

def _stringify(value: Any) -> str:
    dtype = type(value)
    if dtype in [np.int64, np.float64, int, float]:
        return str(value)
    elif dtype in [str, datetime.date]:
        return f"'{value}'"
    else:
        raise Exception(f"{dtype} not considered")