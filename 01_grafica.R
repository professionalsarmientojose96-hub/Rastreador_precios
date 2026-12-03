# 01_grafica.R — ¿Cómo se han movido los precios?
# source de R equivalente a include de C
source("00_datos.R")

# Primer vistazo: estructura y primeras filas
glimpse(precios)

# ---------------------------------------------------------------------
# 1. Resumen por componente
# ---------------------------------------------------------------------
# Lo mismo que harías en SQL con GROUP BY:
#   SELECT componente, MIN(precio), AVG(precio)... GROUP BY componente

resumen <- precios |>
  group_by(componente) |>
  summarise(
    minimo    = min(precio),
    promedio  = round(mean(precio)),
    maximo    = max(precio),
    # el precio más barato de la fecha más reciente
    actual    = min(precio[fecha == max(fecha)]),
    .groups   = "drop"
  ) |>
  mutate(
    # qué tan lejos está el precio de hoy del promedio, en %
    vs_promedio = round((actual - promedio) / promedio * 100, 1)
  ) |>
  arrange(desc(actual))

print(resumen)

# ---------------------------------------------------------------------
# 2. Gráfica: evolución del precio por componente y tienda
# ---------------------------------------------------------------------
grafica <- ggplot(precios, aes(x = fecha, y = precio, color = tienda)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 1.8) +
  # un panel por componente, cada uno con su propia escala de precios
  facet_wrap(~ componente, scales = "free_y", ncol = 2) +
  scale_y_continuous(labels = dollar_format(prefix = "$", big.mark = ",")) +
  scale_x_date(date_labels = "%d %b", date_breaks = "2 weeks") +
  labs(
    title    = "Precio de los componentes de la PC",
    subtitle = if (archivo_precios == "datos/precios_ejemplo.csv") {
      "Datos de ejemplo: reemplázalos con tus registros"
    } else {
      "Precios registrados"
    },
    x        = NULL,
    y        = "Precio (MXN)",
    color    = "Tienda"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

print(grafica)

# Guardar la gráfica como imagen (para verla en el celular, por ejemplo)
ggsave("salidas/evolucion_precios.png", grafica,
       width = 10, height = 7, dpi = 150, bg = "white")

cat("Gráfica guardada en salidas/evolucion_precios.png\n")