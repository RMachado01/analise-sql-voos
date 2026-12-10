# Rodando no SQL Server

As consultas foram escritas em SQL padrão e testadas no DuckDB e no SQLite.
No SQL Server quase tudo roda igual. Estas são as diferenças:

| Aqui | No SQL Server | Onde aparece |
| --- | --- | --- |
| `LIMIT 10` no fim | `SELECT TOP (10) ...` no começo | consultas 03 e 08 |
| `a \|\| ' -> ' \|\| b` | `CONCAT(a, ' -> ', b)` | consulta 03 |
| tipo `DOUBLE` | tipo `FLOAT` | schema.sql |
| texto com acento em `VARCHAR` | `NVARCHAR` se o texto tiver acento | schema.sql |

O que já está escrito pensando no SQL Server:

- **Divisão inteira:** no SQL Server (e no SQLite), `5 / 2` dá `2`. Por isso
  os percentuais usam `100.0 * ... / ...`: o `100.0` força a conta a ser
  decimal.
- **`AVG` de coluna inteira:** no SQL Server, a média de uma coluna `INT`
  volta inteira (`AVG` de 1 e 2 dá 1). As médias aqui são de colunas
  decimais, então não tem esse problema. Se precisar fazer média de coluna
  inteira, use `AVG(coluna * 1.0)`.
- **`GROUP BY 1`** (agrupar pela posição da coluna) não existe no SQL Server.
  A consulta 09 usa uma CTE pra poder agrupar pelo nome da faixa.
- **Funções de janela** (`ROW_NUMBER`, `RANK`, `LAG`, `AVG ... OVER` com
  `ROWS BETWEEN`) funcionam do SQL Server 2012 em diante.

## Carregando os dados

Descompacte os arquivos `dados/*.csv.gz` e importe cada CSV na tabela de mesmo
nome, pelo assistente de importação do SQL Server Management Studio ou com
`BULK INSERT`. A primeira linha de cada arquivo é o cabeçalho.
