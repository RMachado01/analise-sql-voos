-- Estrutura do banco. SQL padrão: roda igual no DuckDB e no SQLite.
-- (No SQL Server as diferenças são poucas; veja docs/sql-server.md.)

-- Companhias aéreas: uma linha por companhia
CREATE TABLE companhias (
    sigla  VARCHAR(2)  PRIMARY KEY,   -- ex.: AA
    nome   VARCHAR(60) NOT NULL       -- ex.: American Airlines Inc.
);

-- Aeroportos dos EUA (código de 3 letras da FAA)
CREATE TABLE aeroportos (
    codigo        VARCHAR(3)  PRIMARY KEY,
    nome          VARCHAR(80) NOT NULL,
    latitude      DOUBLE,
    longitude     DOUBLE,
    altitude_pes  INTEGER
);

-- Aviões, identificados pelo prefixo (a "placa" do avião)
CREATE TABLE avioes (
    prefixo         VARCHAR(10) PRIMARY KEY,
    ano_fabricacao  INTEGER,                 -- tem avião sem ano informado
    tipo            VARCHAR(40),
    fabricante      VARCHAR(40),
    modelo          VARCHAR(40),
    motores         INTEGER,
    assentos        INTEGER
);

-- Voos que saíram de Nova York em 2013. É a tabela "fato": cada linha é um voo
-- e as colunas companhia, origem, destino e prefixo_aviao apontam pras outras.
-- Não tem FOREIGN KEY de propósito: vários voos têm avião ou destino que não
-- existe no cadastro (a consulta 10 mostra isso), e a chave estrangeira
-- recusaria esses voos na carga.
CREATE TABLE voos (
    ano                    INTEGER NOT NULL,
    mes                    INTEGER NOT NULL,
    dia                    INTEGER NOT NULL,
    hora_partida_prevista  INTEGER NOT NULL,   -- 0 a 23
    horario_partida_real   INTEGER,            -- HHMM; vazio = voo cancelado
    atraso_partida_min     DOUBLE,             -- negativo = saiu adiantado
    atraso_chegada_min     DOUBLE,
    companhia              VARCHAR(2)  NOT NULL,
    numero_voo             INTEGER     NOT NULL,
    prefixo_aviao          VARCHAR(10),
    origem                 VARCHAR(3)  NOT NULL,   -- EWR, JFK ou LGA
    destino                VARCHAR(3)  NOT NULL,
    tempo_voo_min          DOUBLE,
    distancia_milhas       INTEGER     NOT NULL
);

-- Clima de hora em hora em cada aeroporto de origem
CREATE TABLE clima (
    origem               VARCHAR(3) NOT NULL,
    ano                  INTEGER NOT NULL,
    mes                  INTEGER NOT NULL,
    dia                  INTEGER NOT NULL,
    hora                 INTEGER NOT NULL,
    temperatura_f        DOUBLE,
    umidade              DOUBLE,
    vento_mph            DOUBLE,
    chuva_polegadas      DOUBLE,
    visibilidade_milhas  DOUBLE
);
