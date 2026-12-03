from pathlib import Path

from src import *

if __name__ == "__main__":
    base_path = Path("../database")
    
    dml_data, orders_data = get_all_data()

    path_dml = base_path/"02_dml.sql"
    with open(path_dml, "w", encoding="utf8") as dml_sql:
        insert_dml_comments_header(dml_sql)
        for index, table in enumerate(dml_data, 1):
            last_table = (index==len(dml_data))
            dump_data_to_dml_file(dml_sql, table, last_table)

    path_orders = base_path/"08_orders.sql"
    with open(path_orders, "w", encoding="utf8") as orders_sql:
        insert_orders_comments_header(orders_sql)
        dump_orders_to_orders_file(orders_sql, orders_data)
        modified_products_orders_status(orders_sql, orders_data)

    path_script = Path("../documentation/PF_AguilarUribeAlexisUriel_LineaEnsamblaje.sql")
    with open(path_script, "w", encoding="utf8") as script_sql:
        write_sql_script(script_sql, base_path)