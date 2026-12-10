-- Pergunta: visibilidade ruim aumenta o atraso?
-- Técnicas: CTE (WITH), JOIN com chave composta, faixas com CASE
--
-- Cuidado: a tabela clima tem 3 horários repetidos (troca do horário de verão).
-- Se juntasse direto, esses voos seriam contados duas vezes. Por isso a CTE
-- primeiro deixa UMA linha por aeroporto e hora.

WITH clima_por_hora AS (
    SELECT origem, ano, mes, dia, hora,
           AVG(visibilidade_milhas) AS visibilidade
    FROM clima
    GROUP BY origem, ano, mes, dia, hora
),
voos_com_clima AS (
    SELECT
        v.atraso_partida_min,
        CASE
            WHEN c.visibilidade < 1  THEN '1. menos de 1 milha'
            WHEN c.visibilidade < 5  THEN '2. de 1 a 5 milhas'
            WHEN c.visibilidade < 10 THEN '3. de 5 a 10 milhas'
            ELSE                          '4. 10 milhas (céu limpo)'
        END AS faixa_visibilidade
    FROM voos v
    JOIN clima_por_hora c
      ON  c.origem = v.origem
      AND c.ano    = v.ano
      AND c.mes    = v.mes
      AND c.dia    = v.dia
      AND c.hora   = v.hora_partida_prevista
    WHERE v.atraso_partida_min IS NOT NULL
)
SELECT
    faixa_visibilidade,
    COUNT(*)                          AS voos,
    ROUND(AVG(atraso_partida_min), 1) AS atraso_medio_partida_min
FROM voos_com_clima
GROUP BY faixa_visibilidade
ORDER BY faixa_visibilidade;
