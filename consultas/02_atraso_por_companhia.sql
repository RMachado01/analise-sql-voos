-- Pergunta: quais companhias mais atrasam?
-- Técnicas: JOIN, GROUP BY, HAVING, RANK()
-- O HAVING tira companhias com poucos voos, que distorcem a média.

SELECT
    RANK() OVER (ORDER BY AVG(v.atraso_chegada_min) DESC)  AS posicao,
    c.nome                                                  AS companhia,
    COUNT(*)                                                AS voos,
    ROUND(AVG(v.atraso_chegada_min), 1)                     AS atraso_medio_min,
    ROUND(100.0 * SUM(CASE WHEN v.atraso_chegada_min >= 15 THEN 1 ELSE 0 END)
          / COUNT(v.atraso_chegada_min), 1)                 AS pct_atrasados_15min
FROM voos v
JOIN companhias c ON c.sigla = v.companhia
WHERE v.atraso_chegada_min IS NOT NULL      -- só voos que chegaram
GROUP BY c.nome
HAVING COUNT(*) >= 1000
ORDER BY posicao, companhia;
