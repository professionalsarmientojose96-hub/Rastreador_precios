# source de R equivalente a include de C
source("00_datos.R")

# Tiendas disponibles
tiendas <- c( "Amazon MX" , "Cyberpuerta" )

# --- Tabla 1 Comparativo entre tiendas 
comparativo_tiendas <- precios |>
  filter( tienda %in% tiendas ) |>           # Filtrando Datos
  arrange( componente , tienda , fecha ) |>                                                   # Ordenando Datos
  group_by( componente , tienda ) |>                                                 # Agrupando Datos  
  mutate(
    anterior = lag(precio),
    cambio   = precio - anterior,
    pct      = round(cambio / anterior * 100, 1)
  ) |>                                                                # Calculando Datos hasta pct
  group_by( componente , fecha ) |>                                                  # Reagrupando para poder extraer la diferencia de precios entre ambos sitios
  mutate(
    precio_minimo = min(precio),
    diferencia = precio - precio_minimo,
    comparacion = case_when( 
        diferencia == 0 & sum(precio == precio_minimo) > 1 ~ "Empate (Mas Barata)",
        diferencia == 0 ~ "Mas Barata",
        TRUE ~ "Mas Cara"
    )
  ) |>                                                                # Calculando la diferencia entre tiendas
  ungroup() |>                                                        # Quitando la agrupacion  
  select(fecha , tienda , componente , precio , precio_minimo , anterior , cambio , pct , diferencia , comparacion )                # Presentando Datos Resultado para que comparativo_tiendas posteriormente lo imprima.

# Una vez obtengas datos puedes generar vistas utiles
# ------- Vista 1: cómo está cada tienda HOY -------

comparativo_hoy <- comparativo_tiendas |>
  filter(fecha == max(fecha)) |>
  select(componente, tienda, precio, cambio, pct, diferencia, comparacion)

print(comparativo_hoy)

# ------- Vista 2: qué tienda suele ser la más barata -------

veces_mas_barata <- comparativo_tiendas |>
  filter(comparacion == "Mas Barata") |>
  count(componente, tienda, name = "semanas_mas_barata")

print(veces_mas_barata)