"""
Cria o banco a partir do schema.sql e dos CSVs da pasta dados/.

Funciona com dois bancos, pra mostrar que as consultas são SQL padrão:
  - DuckDB: banco analítico, rápido pra agregação (arquivo voos.duckdb)
  - SQLite: o banco mais comum do mundo, vem junto com o Python (voos.sqlite)
"""

import sqlite3
from pathlib import Path

import duckdb
import pandas as pd

PASTA = Path(__file__).parent
TABELAS = ["companhias", "aeroportos", "avioes", "voos", "clima"]


def _ler_csv(tabela: str) -> pd.DataFrame:
    df = pd.read_csv(PASTA / "dados" / f"{tabela}.csv.gz")
    # O pandas lê coluna inteira com vazio como decimal (517.0). Aqui volta
    # pra inteiro, mantendo o vazio como NULL.
    for coluna in ["horario_partida_real", "ano_fabricacao"]:
        if coluna in df.columns:
            df[coluna] = df[coluna].astype("Int64")
    return df


def criar_duckdb(caminho: str = ":memory:"):
    con = duckdb.connect(caminho)
    con.execute((PASTA / "schema.sql").read_text(encoding="utf-8"))
    for tabela in TABELAS:
        df = _ler_csv(tabela)
        con.register("df_temp", df)  # deixa o DataFrame visível pro SQL
        con.execute(f"INSERT INTO {tabela} SELECT * FROM df_temp")
        con.unregister("df_temp")
    return con


def criar_sqlite(caminho: str = ":memory:"):
    con = sqlite3.connect(caminho)
    con.executescript((PASTA / "schema.sql").read_text(encoding="utf-8"))
    for tabela in TABELAS:
        df = _ler_csv(tabela)
        # if_exists="append": usa a tabela que o schema.sql já criou
        df.to_sql(tabela, con, if_exists="append", index=False)
    con.commit()
    return con


if __name__ == "__main__":
    criar_duckdb("voos.duckdb").close()
    criar_sqlite("voos.sqlite").close()
    print("Bancos criados: voos.duckdb e voos.sqlite")
