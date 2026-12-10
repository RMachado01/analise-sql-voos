"""
Roda todas as consultas da pasta consultas/ no DuckDB e no SQLite, confere se
os dois bancos dão o mesmo resultado e salva cada resultado em resultados/.

    python rodar_consultas.py
"""

import math
from pathlib import Path

from banco import criar_duckdb, criar_sqlite

PASTA = Path(__file__).parent
CONSULTAS = sorted((PASTA / "consultas").glob("*.sql"))


def executar(con, sql: str):
    """Roda a consulta e devolve (nomes das colunas, linhas)."""
    cursor = con.execute(sql)
    colunas = [c[0] for c in cursor.description]
    return colunas, [tuple(linha) for linha in cursor.fetchall()]


def iguais(linhas_a, linhas_b) -> bool:
    """Compara resultados aceitando diferença mínima de arredondamento."""
    if len(linhas_a) != len(linhas_b):
        return False
    for la, lb in zip(linhas_a, linhas_b):
        for va, vb in zip(la, lb):
            if isinstance(va, float) or isinstance(vb, float):
                if va is None or vb is None or not math.isclose(va, vb, abs_tol=0.051):
                    return False
            elif va != vb:
                return False
    return True


def _formatar(valor) -> str:
    if valor is None:
        return ""
    if isinstance(valor, float):
        texto = f"{valor:,.2f}".rstrip("0").rstrip(".") if valor % 1 else f"{valor:,.0f}"
    elif isinstance(valor, int):
        texto = f"{valor:,}"
    else:
        return str(valor)
    # padrão brasileiro: 1,234.5 -> 1.234,5
    return texto.replace(",", "X").replace(".", ",").replace("X", ".")


def tabela_markdown(colunas, linhas) -> str:
    texto = "| " + " | ".join(colunas) + " |\n"
    texto += "| " + " | ".join("---" for _ in colunas) + " |\n"
    for linha in linhas:
        texto += "| " + " | ".join(_formatar(v) for v in linha) + " |\n"
    return texto


def main():
    duck, lite = criar_duckdb(), criar_sqlite()
    (PASTA / "resultados").mkdir(exist_ok=True)

    for arquivo in CONSULTAS:
        sql = arquivo.read_text(encoding="utf-8")
        colunas, linhas = executar(duck, sql)
        _, linhas_sqlite = executar(lite, sql)
        if not iguais(linhas, linhas_sqlite):
            raise SystemExit(f"{arquivo.name}: DuckDB e SQLite deram resultados diferentes")

        # o comentário do topo do .sql (a pergunta) vira o cabeçalho do resultado
        pergunta = sql.splitlines()[0].removeprefix("-- ").strip()
        saida = PASTA / "resultados" / f"{arquivo.stem}.md"
        saida.write_text(
            f"# {arquivo.stem}\n\n{pergunta}\n\n"
            f"Consulta: [`consultas/{arquivo.name}`](../consultas/{arquivo.name})\n\n"
            + tabela_markdown(colunas, linhas),
            encoding="utf-8",
        )
        print(f"ok  {arquivo.name}  ({len(linhas)} linhas, igual nos 2 bancos)")


if __name__ == "__main__":
    main()
