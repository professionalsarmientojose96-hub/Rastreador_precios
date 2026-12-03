# source de R equivalente a include de C
source("00_datos.R")

# ¿Cuánto costaría la PC si la compro hoy, en la tienda más barata de cada pieza?
costo_pc <- mejor_diario |>                                        
  group_by(fecha) |>
  summarise(total = sum(mejor_precio))

fecha_mas_barata <- slice_min(costo_pc, total, n = 1)
fecha_mas_cara   <- slice_max(costo_pc, total, n = 1)

print(fecha_mas_barata)
print(fecha_mas_cara)

total_hoy    <- costo_pc$total[costo_pc$fecha == max(costo_pc$fecha)]   # Costo hoy
total_minimo <- min(costo_pc$total)                                     # Mínimo histórico

cat("Hoy la PC cuesta", dollar(total_hoy),
    "-", dollar(total_hoy - total_minimo), "más que en su fecha más barata\n")