-- Pergunta: avião mais velho atrasa mais?
-- Técnicas: CTE, JOIN com a tabela de aviões, faixas com CASE
-- Os voos são de 2013, então idade = 2013 - ano de fabricação.

WITH voos_com_idade AS (
    SELECT
        v.atraso_chegada_min,
        a.prefixo,
        CASE
            WHEN 2013 - a.ano_fabricacao < 5  THEN '1. até 4 anos'
            WHEN 2013 - a.ano_fabricacao < 10 THEN '2. de 5 a 9 anos'
            WHEN 2013 - a.ano_fabricacao < 20 THEN '3. de 10 a 19 anos'
            ELSE                                   '4. 20 anos ou mais'
        END AS idade_aviao
    FROM voos v
    JOIN avioes a ON a.prefixo = v.prefixo_aviao
    WHERE a.ano_fabricacao IS NOT NULL
      AND v.atraso_chegada_min IS NOT NULL
)
SELECT
    idade_aviao,
    COUNT(*)                            AS voos,
    COUNT(DISTINCT prefixo)             AS avioes,
    ROUND(AVG(atraso_chegada_min), 1)   AS atraso_medio_chegada_min
FROM voos_com_idade
GROUP BY idade_aviao
ORDER BY idade_aviao;
