"""
Testes: o banco carrega inteiro e cada consulta dá o mesmo resultado no
DuckDB e no SQLite (ou seja, é SQL padrão de verdade).
"""

import pytest

import rodar_consultas as rc
from banco import TABELAS, criar_duckdb, criar_sqlite


@pytest.fixture(scope="module")
def bancos():
    # scope="module": cria os bancos uma vez só pra todos os testes deste arquivo
    return criar_duckdb(), criar_sqlite()


def test_carga_completa(bancos):
    esperado = {"companhias": 16, "aeroportos": 1458, "avioes": 3322, "voos": 336776, "clima": 26115}
    for con in bancos:
        for tabela in TABELAS:
            assert con.execute(f"SELECT COUNT(*) FROM {tabela}").fetchone()[0] == esperado[tabela]


@pytest.mark.parametrize("arquivo", rc.CONSULTAS, ids=lambda a: a.stem)
def test_mesmo_resultado_nos_dois_bancos(bancos, arquivo):
    duck, lite = bancos
    sql = arquivo.read_text(encoding="utf-8")
    _, linhas_duck = rc.executar(duck, sql)
    _, linhas_lite = rc.executar(lite, sql)
    assert linhas_duck, "a consulta não devolveu nada"
    assert rc.iguais(linhas_duck, linhas_lite)


def test_visao_geral_bate_com_contagem_direta(bancos):
    duck, _ = bancos
    sql = (rc.PASTA / "consultas" / "01_visao_geral.sql").read_text(encoding="utf-8")
    _, [linha] = rc.executar(duck, sql)
    total, cancelados = linha[0], linha[1]
    assert total == 336776
    assert cancelados == duck.execute(
        "SELECT COUNT(*) FROM voos WHERE horario_partida_real IS NULL"
    ).fetchone()[0]


def test_clima_nao_duplica_voos(bancos):
    """A CTE da consulta 05 tem que deixar uma linha de clima por hora."""
    duck, _ = bancos
    sql = (rc.PASTA / "consultas" / "05_clima_e_atraso.sql").read_text(encoding="utf-8")
    _, linhas = rc.executar(duck, sql)
    voos_na_consulta = sum(l[1] for l in linhas)
    voos_com_clima = duck.execute("""
        SELECT COUNT(*) FROM voos v
        WHERE v.atraso_partida_min IS NOT NULL
          AND EXISTS (SELECT 1 FROM clima c
                      WHERE c.origem = v.origem AND c.ano = v.ano AND c.mes = v.mes
                        AND c.dia = v.dia AND c.hora = v.hora_partida_prevista)
    """).fetchone()[0]
    assert voos_na_consulta == voos_com_clima
