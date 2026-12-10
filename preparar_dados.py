"""
Gera os arquivos da pasta dados/ a partir do pacote nycflights13.

Você NÃO precisa rodar isto: os CSVs já estão no repositório. O script fica
aqui pra mostrar de onde os dados vieram e o que foi mudado neles:
  - nomes de tabelas e colunas traduzidos pro português
  - só as colunas usadas nas análises
  - unidades originais mantidas (milhas, Fahrenheit), com a unidade no nome

Pra rodar mesmo assim:  pip install nycflights13 "setuptools<81"
(o pacote ainda usa o pkg_resources, que saiu das versões novas do setuptools)
"""

import nycflights13 as nyc

SAIDA = "dados"

tabelas = {
    "companhias": nyc.airlines.rename(columns={"carrier": "sigla", "name": "nome"}),
    "aeroportos": nyc.airports.rename(
        columns={"faa": "codigo", "name": "nome", "lat": "latitude", "lon": "longitude", "alt": "altitude_pes"}
    )[["codigo", "nome", "latitude", "longitude", "altitude_pes"]],
    "avioes": nyc.planes.rename(
        columns={"tailnum": "prefixo", "year": "ano_fabricacao", "type": "tipo", "manufacturer": "fabricante",
                 "model": "modelo", "engines": "motores", "seats": "assentos"}
    )[["prefixo", "ano_fabricacao", "tipo", "fabricante", "modelo", "motores", "assentos"]],
    "voos": nyc.flights.rename(
        columns={"year": "ano", "month": "mes", "day": "dia", "hour": "hora_partida_prevista",
                 "dep_time": "horario_partida_real", "dep_delay": "atraso_partida_min",
                 "arr_delay": "atraso_chegada_min", "carrier": "companhia", "flight": "numero_voo",
                 "tailnum": "prefixo_aviao", "origin": "origem", "dest": "destino",
                 "air_time": "tempo_voo_min", "distance": "distancia_milhas"}
    )[["ano", "mes", "dia", "hora_partida_prevista", "horario_partida_real", "atraso_partida_min",
       "atraso_chegada_min", "companhia", "numero_voo", "prefixo_aviao", "origem", "destino",
       "tempo_voo_min", "distancia_milhas"]],
    "clima": nyc.weather.rename(
        columns={"origin": "origem", "year": "ano", "month": "mes", "day": "dia", "hour": "hora",
                 "temp": "temperatura_f", "humid": "umidade", "wind_speed": "vento_mph",
                 "precip": "chuva_polegadas", "visib": "visibilidade_milhas"}
    )[["origem", "ano", "mes", "dia", "hora", "temperatura_f", "umidade", "vento_mph",
       "chuva_polegadas", "visibilidade_milhas"]],
}

for nome, df in tabelas.items():
    df.to_csv(f"{SAIDA}/{nome}.csv.gz", index=False, compression="gzip")
    print(f"{nome}: {len(df)} linhas")
