# =====================================================================
# 00_datos.R — Base del proyecto: paquetes, datos y cálculos compartidos
# =====================================================================
# Lo usan todos los módulos con source("00_datos.R").
# Aquí va todo lo que más de un módulo necesita, para no repetir código:
#   - precios:      los registros del CSV, tal cual
#   - mejor_diario: el mejor precio de cada pieza en cada fecha
#                   (lo usan 03_costo_pc.R y 04_senales_compra.R)
#
# Primera vez: install.packages(c("readr", "dplyr", "ggplot2", "scales"))
#
# Datos:
#   datos/precios.csv          ← tus precios REALES (no se suben a GitHub)
#   datos/precios_ejemplo.csv  ← datos ficticios; se usan si no existe el real
# Formato de ambos:
#   fecha,componente,tienda,precio
#   2026-12-08,CPU Ryzen 7 9800X3D,Cyberpuerta,8700
# =====================================================================

library(readr)    # leer CSV
library(dplyr)    # transformar datos (filtrar, agrupar, resumir)
library(ggplot2)  # gráficas
library(scales)   # formato de pesos en los ejes

# ---------------------------------------------------------------------
# 1. Leer los datos
# ---------------------------------------------------------------------
# col_types le dice a R el tipo de cada columna: fecha (D), texto (c),
# texto (c) y número (d). Así no tiene que adivinar.

# Si existen tus datos reales se usan; si no (por ejemplo, al clonar el
# repositorio), se usan los de ejemplo.
archivo_precios <- if (file.exists("datos/precios.csv")) {
  "datos/precios.csv"
} else {
  "datos/precios_ejemplo.csv"
}
message("Usando datos de: ", archivo_precios)

precios <- read_csv(archivo_precios, col_types = "Dccd")

# ---------------------------------------------------------------------
# 2. Datos derivados que usan varios módulos
# ---------------------------------------------------------------------
# El mejor precio (la tienda más barata) de cada pieza en cada fecha.
# Lo usan 03_costo_pc.R y 04_senales_compra.R

mejor_diario <- precios |>
  group_by(componente, fecha) |>
  summarise(mejor_precio = min(precio), .groups = "drop")