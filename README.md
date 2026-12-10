# Análise de atrasos de voos em SQL

[![CI](https://github.com/RMachado01/analise-sql-voos/actions/workflows/ci.yml/badge.svg)](https://github.com/RMachado01/analise-sql-voos/actions/workflows/ci.yml)
![SQL](https://img.shields.io/badge/SQL-padr%C3%A3o-336791)
![DuckDB](https://img.shields.io/badge/DuckDB-FFF000?logo=duckdb&logoColor=black)
![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white)

Dez consultas SQL sobre os 336 mil voos que saíram de Nova York em 2013,
respondendo perguntas como "qual companhia mais atrasa?", "em que horário
vale mais a pena voar?" e "visibilidade ruim aumenta o atraso?".

As consultas são SQL padrão: rodam no DuckDB e no SQLite e dão o mesmo
resultado nos dois (os testes conferem isso). Para o SQL Server as diferenças
são poucas e estão em [docs/sql-server.md](docs/sql-server.md).

## O banco

Cinco tabelas. `voos` é a tabela fato; as outras descrevem as colunas dela.

```text
companhias (sigla)  ◄──  voos.companhia
aeroportos (codigo) ◄──  voos.origem, voos.destino
avioes (prefixo)    ◄──  voos.prefixo_aviao
clima (origem, ano, mes, dia, hora) ◄── voos (origem, ano, mes, dia, hora_partida_prevista)
```

A estrutura completa, com o que cada coluna significa, está em
[schema.sql](schema.sql).

## As perguntas

| # | Pergunta | Técnicas | Resultado |
| --- | --- | --- | --- |
| 01 | [Tamanho da operação e atraso geral](resultados/01_visao_geral.md) | `COUNT`, `SUM` com `CASE` | 2,45% dos voos foram cancelados; 24,5% chegaram 15 min ou mais atrasados |
| 02 | [Companhias que mais atrasam](resultados/02_atraso_por_companhia.md) | `JOIN`, `HAVING`, `RANK()` | Entre as que têm mil voos ou mais, AirTran lidera (20,1 min de média) e American tem a menor (0,4 min) |
| 03 | [Rotas mais movimentadas](resultados/03_rotas_mais_movimentadas.md) | mesma tabela em dois `JOIN`s, `LEFT JOIN` | JFK → Los Angeles é a maior, com 11.262 voos |
| 04 | [Melhor horário para voar](resultados/04_melhor_horario.md) | `GROUP BY`, taxa com `CASE` | Às 5h, 6,3% dos voos saem 15 min atrasados; às 21h, 37,8% |
| 05 | [Visibilidade e atraso](resultados/05_clima_e_atraso.md) | CTE, `JOIN` com chave composta | Com menos de 1 milha de visibilidade, o atraso médio na partida é 29,7 min; com céu limpo, 11 min |
| 06 | [Companhias acima da média geral](resultados/06_companhias_acima_da_media.md) | subconsulta no `HAVING` | 9 companhias ficam acima da média; Frontier, 15 min acima |
| 07 | [Tendência mês a mês](resultados/07_tendencia_mensal.md) | `LAG`, média móvel com `ROWS BETWEEN` | Junho, julho e dezembro são os piores meses; setembro a novembro, os melhores |
| 08 | [Top 3 destinos por companhia](resultados/08_top3_destinos_por_companhia.md) | `ROW_NUMBER()` com `PARTITION BY` | Atlanta é 22% dos voos da Delta |
| 09 | [Idade do avião e atraso](resultados/09_idade_do_aviao.md) | CTE, faixas com `CASE` | Não aparece relação clara entre idade e atraso |
| 10 | [Qualidade do cadastro de aviões](resultados/10_qualidade_dos_dados.md) | `LEFT JOIN` + `IS NULL` | 96% dos voos da Envoy e 69% da American não têm o avião no cadastro |

A consulta 10 explica uma limitação da 09: como faltam os aviões de quase
toda a Envoy e de boa parte da American, essas duas companhias quase não
entram na análise de idade.

Dois cuidados que aparecem nas consultas:

- **Clima duplicado (05):** a tabela `clima` tem três horários repetidos, na
  troca do horário de verão. Juntar direto contaria esses voos duas vezes, então
  a CTE deixa primeiro uma linha por aeroporto e hora. Um teste confere que
  nenhum voo é contado em dobro.
- **Companhias pequenas (02):** com poucos voos a média oscila muito, então a
  consulta 02 só ranqueia companhias com mil voos ou mais. A 06 não tem esse
  filtro, e por isso a Frontier (685 voos) aparece nela.

## Rodando

```bash
python -m venv .venv
source .venv/bin/activate        # no Windows: .venv\Scripts\activate
pip install -r requirements.txt

python rodar_consultas.py   # roda as 10 consultas nos dois bancos e atualiza resultados/
python banco.py             # cria voos.duckdb e voos.sqlite pra você consultar à vontade
pytest -v                   # testes
```

Com o `voos.sqlite` criado, dá pra abrir o banco no DBeaver ou no DB Browser
for SQLite e rodar as consultas da pasta `consultas/` direto.

## Estrutura

```text
schema.sql          criação das tabelas
consultas/          as 10 consultas, cada uma com a pergunta e as técnicas no topo
resultados/         o resultado de cada consulta, gerado pelo rodar_consultas.py
banco.py            carrega os CSVs no DuckDB e no SQLite
rodar_consultas.py  roda tudo nos dois bancos e confere se os resultados batem
dados/              os dados em CSV compactado
preparar_dados.py   como os CSVs foram gerados a partir da fonte
docs/sql-server.md  o que muda para rodar no SQL Server
tests/              testes com pytest
```

## Fonte dos dados

[nycflights13](https://github.com/tidyverse/nycflights13): voos que saíram dos
aeroportos de Nova York (JFK, LaGuardia e Newark) em 2013, com dados do
Bureau of Transportation Statistics dos EUA. Domínio público (CC0). Os nomes
de tabelas e colunas foram traduzidos para o português; distâncias continuam
em milhas e temperaturas em Fahrenheit, como na fonte.
