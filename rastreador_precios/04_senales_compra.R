# 04_senales_compra.R — ¿Compro hoy o espero?
source("00_datos.R")

minimo_dias_para_senal <- 4   # Minimo de dias para considerar comparación
# Paso 1: por componente, comparar el precio de hoy contra su historia
senales <- mejor_diario |>
  group_by(componente) |>
  summarise(
    actual   = mejor_precio[fecha == max(fecha)],     # Mejor precio de hoy
    promedio = round(mean(mejor_precio)),              # Promedio histórico
    minimo   = min(mejor_precio),                     # Mínimo histórico
    dias_registrados = n_distinct(fecha),
    .groups  = "drop"
  ) |>
  mutate(
    vs_promedio = round((actual - promedio) / promedio * 100, 1),
    vs_minimo   = round((actual - minimo) / minimo * 100, 1),
    senal = case_when(
      dias_registrados < minimo_dias_para_senal ~ "Sin Historial Suficiente", # Menos de 4 registros se descarta  
      vs_promedio <= -5 ~ "Comprar",        # 5% o más debajo del promedio
      vs_minimo <=    2 ~ "Buen Momento",   # A 2% o menos del mínimo histórico
      vs_promedio  >  0 ~ "Esperar",        # Arriba del promedio
      TRUE              ~ "Neutral"
    )
  )

print(senales)