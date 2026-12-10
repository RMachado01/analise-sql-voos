-- Pergunta: o cadastro de aviões cobre todos os voos?
-- Técnicas: LEFT JOIN + IS NULL ("anti-join": acha o que NÃO tem par)
-- Antes de confiar numa análise com JOIN, vale checar quanto se perde nele.

SELECT
    c.nome                                                       AS companhia,
    COUNT(*)                                                     AS voos,
    SUM(CASE WHEN a.prefixo IS NULL THEN 1 ELSE 0 END)           AS voos_sem_aviao_cadastrado,
    ROUND(100.0 * SUM(CASE WHEN a.prefixo IS NULL THEN 1 ELSE 0 END) / COUNT(*), 1)
                                                                 AS pct_sem_cadastro
FROM voos v
JOIN companhias c   ON c.sigla = v.companhia
LEFT JOIN avioes a  ON a.prefixo = v.prefixo_aviao
GROUP BY c.nome
HAVING SUM(CASE WHEN a.prefixo IS NULL THEN 1 ELSE 0 END) > 0
ORDER BY pct_sem_cadastro DESC, companhia;
