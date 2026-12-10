-- Pergunta: quais são as 10 rotas com mais voos, com o nome dos aeroportos?
-- Técnicas: JOIN na mesma tabela duas vezes (com apelidos), LEFT JOIN
-- A tabela aeroportos entra duas vezes: uma pra origem (o) e outra pro destino (d).
-- LEFT JOIN no destino porque alguns destinos não estão no cadastro.

SELECT
    v.origem || ' -> ' || v.destino   AS rota,
    o.nome                            AS aeroporto_origem,
    COALESCE(d.nome, '(sem cadastro)') AS aeroporto_destino,
    COUNT(*)                          AS voos,
    COUNT(DISTINCT v.companhia)       AS companhias
FROM voos v
JOIN aeroportos o      ON o.codigo = v.origem
LEFT JOIN aeroportos d ON d.codigo = v.destino
GROUP BY v.origem, v.destino, o.nome, d.nome
ORDER BY voos DESC, rota
LIMIT 10;
