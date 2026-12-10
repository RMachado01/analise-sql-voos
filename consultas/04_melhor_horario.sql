-- Pergunta: em que horário vale mais a pena voar?
-- Técnicas: GROUP BY numa coluna de hora, CASE para medir taxa
-- O atraso vai se acumulando ao longo do dia: quem voa cedo sofre menos.

SELECT
    hora_partida_prevista                                       AS hora,
    COUNT(*)                                                    AS voos,
    ROUND(AVG(atraso_partida_min), 1)                           AS atraso_medio_partida_min,
    ROUND(100.0 * SUM(CASE WHEN atraso_partida_min >= 15 THEN 1 ELSE 0 END)
          / COUNT(atraso_partida_min), 1)                       AS pct_saiu_15min_atrasado
FROM voos
WHERE atraso_partida_min IS NOT NULL
GROUP BY hora_partida_prevista
HAVING COUNT(*) >= 100        -- a 1h da manhã tem só 1 voo no ano inteiro
ORDER BY hora;
