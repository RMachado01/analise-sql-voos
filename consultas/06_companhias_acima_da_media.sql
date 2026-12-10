-- Pergunta: quais companhias atrasam mais que a média de todos os voos?
-- Técnicas: subconsulta (subquery) dentro do HAVING
-- A subconsulta calcula a média geral uma vez; o HAVING compara cada companhia com ela.

SELECT
    c.nome                                    AS companhia,
    ROUND(AVG(v.atraso_chegada_min), 1)       AS atraso_medio_min,
    ROUND(AVG(v.atraso_chegada_min)
          - (SELECT AVG(atraso_chegada_min) FROM voos), 1) AS acima_da_media_min
FROM voos v
JOIN companhias c ON c.sigla = v.companhia
GROUP BY c.nome
HAVING AVG(v.atraso_chegada_min) > (SELECT AVG(atraso_chegada_min) FROM voos)
ORDER BY acima_da_media_min DESC, companhia;
