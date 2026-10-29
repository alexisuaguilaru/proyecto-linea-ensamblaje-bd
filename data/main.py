from pathlib import Path

from src import *

if __name__ == "__main__":
    data = get_all_data()

    base_path = Path("../database/02_dml.sql")
    with open(base_path, "w", encoding="utf8") as sql_file:
        insert_comments_header(sql_file)
        for table in data:
            dump_data_to_file(sql_file, table)