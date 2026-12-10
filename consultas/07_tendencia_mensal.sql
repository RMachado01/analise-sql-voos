-- Pergunta: como o atraso varia mês a mês, e ele está subindo ou caindo?
-- Técnicas: CTE + funções de janela LAG (mês anterior) e AVG móvel de 3 meses

WITH por_mes AS (
    SELECT mes,
           COUNT(*)                 AS voos,
           AVG(atraso_partida_min)  AS atraso_medio
    FROM voos
    WHERE atraso_partida_min IS NOT NULL
    GROUP BY mes
)
SELECT
    mes,
    voos,
    ROUND(atraso_medio, 1)                                          AS atraso_medio_min,
    ROUND(atraso_medio - LAG(atraso_medio) OVER (ORDER BY mes), 1)  AS variacao_vs_mes_anterior,
    ROUND(AVG(atraso_medio) OVER (
        ORDER BY mes ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1)  AS media_movel_3_meses
FROM por_mes
ORDER BY mes;
