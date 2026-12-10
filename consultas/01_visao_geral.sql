-- Pergunta: qual o tamanho da operação e quanto ela atrasa?
-- Técnicas: COUNT, SUM com CASE, AVG
-- Voo cancelado = não tem horário de partida real.

SELECT
    COUNT(*)                                                         AS total_voos,
    SUM(CASE WHEN horario_partida_real IS NULL THEN 1 ELSE 0 END)    AS cancelados,
    ROUND(100.0 * SUM(CASE WHEN horario_partida_real IS NULL THEN 1 ELSE 0 END) / COUNT(*), 2)
                                                                     AS pct_cancelados,
    ROUND(AVG(atraso_chegada_min), 1)                                AS atraso_medio_chegada_min,
    -- "Atrasado" no padrão das companhias: chegou 15 min ou mais depois do previsto
    ROUND(100.0 * SUM(CASE WHEN atraso_chegada_min >= 15 THEN 1 ELSE 0 END)
          / SUM(CASE WHEN atraso_chegada_min IS NOT NULL THEN 1 ELSE 0 END), 1)
                                                                     AS pct_atrasados_15min
FROM voos;
