-- Pergunta: quais os 3 destinos principais de cada uma das 5 maiores companhias?
-- Técnicas: CTE em etapas, ROW_NUMBER() com PARTITION BY ("top N por grupo")
-- PARTITION BY reinicia a numeração em cada companhia.

WITH maiores AS (
    SELECT companhia
    FROM voos
    GROUP BY companhia
    ORDER BY COUNT(*) DESC
    LIMIT 5
),
destinos AS (
    SELECT v.companhia, v.destino, COUNT(*) AS voos
    FROM voos v
    JOIN maiores m ON m.companhia = v.companhia
    GROUP BY v.companhia, v.destino
),
ranqueado AS (
    SELECT companhia, destino, voos,
           ROW_NUMBER() OVER (PARTITION BY companhia ORDER BY voos DESC, destino) AS posicao,
           -- participação do destino no total da companhia
           ROUND(100.0 * voos / SUM(voos) OVER (PARTITION BY companhia), 1)    AS pct_da_companhia
    FROM destinos
)
SELECT c.nome AS companhia, r.posicao, r.destino, r.voos, r.pct_da_companhia
FROM ranqueado r
JOIN companhias c ON c.sigla = r.companhia
WHERE r.posicao <= 3
ORDER BY c.nome, r.posicao;
