# Rastreador de precios para armar una PC

Proyecto en **R** para registrar los precios de los componentes de una PC en varias tiendas de México,
compararlos y decidir, pieza por pieza, si conviene **comprar hoy o esperar**.

Nació como proyecto para aprender R con un problema real: en 2026 la memoria RAM sube y baja miles de pesos
de una semana a otra, y comprar en el momento correcto sí ahorra dinero.

![Evolución de precios por componente y tienda](docs/grafica_ejemplo.png)

> El repositorio incluye `datos/precios_ejemplo.csv` con datos **ficticios** para que el análisis corra al clonarlo.
> Tus precios reales van en `datos/precios.csv`, que no se sube a GitHub; si existe, se usa en lugar del ejemplo.

## Qué responde

| Pregunta | Módulo |
|---|---|
| ¿Cómo se han movido los precios? | `01_grafica.R` |
| ¿Qué tienda conviene y cómo cambia cada semana? | `02_comparativo_tienda.R` |
| ¿Cuánto cuesta la PC completa y cuánto me ha costado esperar? | `03_costo_pc.R` |
| ¿Compro hoy o espero? | `04_senales_compra.R` |

Ejemplo de salida del módulo de señales:

```
  componente                actual promedio minimo vs_promedio vs_minimo senal
1 CPU Ryzen 7 9800X3D         8910     8800   8690         1.2       2.5 Esperar
2 GPU RTX 5060 Ti 16GB       12640    12960  12580        -2.5       0.5 Buen Momento
3 RAM DDR5 32GB (2x16) 6000   8520     7720   6720        10.4      26.8 Esperar
4 SSD NVMe 1TB Gen4           2590     2442   2330         6.1      11.2 Esperar
```

## Requisitos

- [R](https://cran.r-project.org/) 4.x
- Paquetes: `readr`, `dplyr`, `ggplot2`, `scales`
- Un editor para R. Recomendado: [Positron](https://positron.posit.co/) (también funciona con RStudio).

```r
install.packages(c("readr", "dplyr", "ggplot2", "scales"))
```

## Uso

Clona el repositorio y abre la carpeta como proyecto (en Positron: **File → Open Folder**).

**Todo el análisis:**
```r
source("analisis_precios.R")
```
o desde la terminal, en la carpeta del proyecto:
```bash
Rscript analisis_precios.R
```

**Un solo módulo** (cada uno corre de forma independiente):
```r
source("04_senales_compra.R")
```

La gráfica se guarda en `salidas/evolucion_precios.png`.

> Si R no encuentra los datos, el directorio de trabajo no es la carpeta del proyecto.
> Revísalo con `getwd()` y abre la carpeta como proyecto.

## Estructura

```
├── analisis_precios.R        # Principal: corre todos los módulos en orden
├── 00_datos.R                # Paquetes, lectura del CSV y cálculos compartidos
├── 01_grafica.R              # Resumen por componente y gráfica de evolución
├── 02_comparativo_tienda.R   # Cambio semanal y diferencia contra la tienda más barata
├── 03_costo_pc.R             # Costo de la PC completa por fecha
├── 04_senales_compra.R       # Señal de compra por componente
├── datos/precios_ejemplo.csv # Precios ficticios (los reales van en datos/precios.csv, local)
├── docs/                     # Imágenes del README
└── salidas/                  # Gráficas generadas
```

Cada módulo empieza con `source("00_datos.R")` y depende solo de él:

```
                 analisis_precios.R
        ┌───────────┬───────┴───────┬───────────┐
   01_grafica   02_comparativo   03_costo_pc   04_senales
        └───────────┴───────┬───────┴───────────┘
                        00_datos.R
```

Los módulos no se llaman entre sí. Si dos necesitan el mismo cálculo, vive en `00_datos.R`
(por ejemplo `mejor_diario`, el mejor precio de cada pieza en cada fecha).

## Reglas de la señal de compra

Se compara el precio de hoy contra el **mejor precio de cada día** (la tienda más barata), no contra todos los
precios, porque siempre compararías en la más barata. Se evalúan en este orden:

| Señal | Condición |
|---|---|
| **Sin Historial Suficiente** | Hay menos de 4 días con precio registrado (no hay historia para comparar) |
| **Comprar** | El precio de hoy está 5% o más abajo del promedio histórico |
| **Buen Momento** | Está a 2% o menos de su mínimo histórico |
| **Esperar** | Está arriba del promedio |
| **Neutral** | Cualquier otro caso |

Los porcentajes y el mínimo de días (`minimo_dias_para_senal`) son un punto de partida; ajústalos en `04_senales_compra.R` según tus datos.

## Formato de los datos

`datos/precios.csv` (tus datos reales) y `datos/precios_ejemplo.csv` usan el mismo formato,
una fila por componente, tienda y fecha:

```csv
fecha,componente,tienda,precio
2026-12-08,CPU Ryzen 7 9800X3D,Cyberpuerta,8700
```

- `fecha` en formato `AAAA-MM-DD`.
- `componente` y `tienda` escritos siempre igual y sin acentos (si no, R los toma como valores distintos).
- `precio` en pesos, sin `$` ni comas. Idealmente con el envío incluido.

### Agregar una tienda

1. Registra sus precios en el CSV.
2. Agrégala al vector `tiendas` en `02_comparativo_tienda.R`.

La comparación funciona con cualquier número de tiendas.

## Hoja de ruta

- [x] Leer, resumir y graficar
- [x] Comparar tiendas, costo total y señales de compra
- [ ] Reporte automático con Quarto (HTML con señales y gráficas)
- [ ] Captura automática de precios (revisando antes los términos de uso de cada tienda)

## Para quien viene de SQL

| SQL | dplyr |
|---|---|
| `WHERE` | `filter()` |
| `SELECT col` | `select()` |
| `IN (...)` | `%in%` |
| `GROUP BY` + `MIN/AVG/SUM` | `group_by()` + `summarise()` |
| `ORDER BY` | `arrange()` |
| `ORDER BY ... LIMIT 1` | `slice_min()` / `slice_max()` |
| `CASE WHEN` | `case_when()` |
| `LAG() OVER (PARTITION BY ...)` | `group_by()` + `mutate(lag())` |
| `JOIN ... ON` | `inner_join(x, y, by = ...)` |
| Columna calculada | `mutate()` |

## Licencia

[MIT](LICENSE)
