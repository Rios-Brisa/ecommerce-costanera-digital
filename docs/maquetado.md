# Maquetado del dashboard

Dashboard "Tablero Comercial y Logístico · E-commerce" de Costanera Digital en Metabase, organizado en cuatro solapas temáticas. Todas las tarjetas consultan el schema `dw` (el modelo estrella) y no la base transaccional. Las queries están en `metabase/questions/`, un archivo por solapa.

Cada solapa termina con una tarjeta de texto, "Notas de lectura y uso de filtros", que explica qué filtros aplican y cuáles no. La primera solapa suma además un encabezado con el nombre del negocio. La numeración de las tarjetas conserva la del primer diseño: los números 15, 16 y 19 quedaron sin uso y la tabla dinámica de logística no tiene número porque se armó con el editor visual de Metabase.

## Solapa 1: Resumen Ejecutivo

| N.º | Tarjeta | Pregunta de negocio | Visualización | Query |
|---|---|---|---|---|
| 1 | Ventas netas | ¿Cuánto se vendió en total? | Número | `01_resumen_ejecutivo.sql` |
| 2 | Pedidos | ¿Cuántos pedidos se hicieron? | Número | `01_resumen_ejecutivo.sql` |
| 3 | Ticket promedio | ¿Cuánto gasta en promedio cada pedido? | Número | `01_resumen_ejecutivo.sql` |
| 4 | Margen bruto | ¿Qué porcentaje de la venta es ganancia bruta? | Número (porcentaje) | `01_resumen_ejecutivo.sql` |
| 5 | Clientes recurrentes | ¿Qué porcentaje de los clientes con compras hizo más de un pedido? | Número (porcentaje) | `01_resumen_ejecutivo.sql` |
| 6 | Ventas y margen mensual | ¿Cómo evolucionan las ventas y el margen mes a mes? | Área (dos series: `venta_neta` y `margen`) | `01_resumen_ejecutivo.sql` |
| 13 | Ventas por canal | ¿Por qué canal se vende más? | Anillo | `01_resumen_ejecutivo.sql` |
| 8 | Top 10 clientes | ¿Quiénes son los clientes que más compran? | Barras horizontales | `01_resumen_ejecutivo.sql` |
| 10 | Ranking de provincias | ¿Qué provincias venden más? | Barras horizontales | `01_resumen_ejecutivo.sql` |

## Solapa 2: Logística y NEA

| N.º | Tarjeta | Pregunta de negocio | Visualización | Query |
|---|---|---|---|---|
| 22 | Ventas NEA | ¿Cuánto se vendió en la zona NEA? | Número | `02_logistica_nea.sql` |
| 23 | Porcentaje de ventas NEA | ¿Qué porcentaje de las ventas representa el NEA? | Número (porcentaje) | `02_logistica_nea.sql` |
| 24 | Costo de envío promedio | ¿Cuánto cuesta enviar un pedido en promedio? | Número (moneda) | `02_logistica_nea.sql` |
| 25 | Tiempo de entrega promedio | ¿Cuántos días tarda en promedio la entrega de un pedido? | Número | `02_logistica_nea.sql` |
| 12 | Ventas por zona | ¿Cuánto pesa el NEA frente al resto de las zonas? | Barras horizontales | `02_logistica_nea.sql` |
| 14 | Costo y días de entrega por zona | ¿Cuánto cuesta y cuánto tarda en promedio un envío a cada zona? | Combinado (columnas: costo; línea: días) | `02_logistica_nea.sql` |
| - | Detalle logístico por zona y transportista | ¿Cuántos pedidos, qué costo de envío y cuántos días de entrega tiene cada transportista en cada zona? | Tabla dinámica | `02_logistica_nea.sql` (generada con el editor visual) |

## Solapa 3: Productos y Categorías

| N.º | Tarjeta | Pregunta de negocio | Visualización | Query |
|---|---|---|---|---|
| 18 | Precio promedio por unidad | ¿Cuál es la venta neta promedio por unidad vendida? | Número (moneda) | `03_productos_categorias.sql` |
| 27 | Unidades vendidas totales | ¿Cuántas unidades se vendieron? | Número | `03_productos_categorias.sql` |
| 26 | Productos distintos vendidos | ¿Cuántos productos distintos (SKU) tuvieron ventas? | Número | `03_productos_categorias.sql` |
| 17 | Categoría líder en ventas | ¿Qué categoría vende más? | Número (muestra el nombre) | `03_productos_categorias.sql` |
| 9 | Top 10 productos | ¿Qué productos venden más? | Barras horizontales | `03_productos_categorias.sql` |
| 11 | Ventas por categoría | ¿Qué parte de la venta aporta cada categoría? | Barras horizontales | `03_productos_categorias.sql` |
| 21 | Rentabilidad vs. venta por producto | ¿Cómo se posicionan los productos según su venta neta y su porcentaje de margen? | Dispersión de burbujas (X: venta neta; Y: margen %; tamaño: unidades) | `03_productos_categorias.sql` |

## Solapa 4: Operaciones y Pagos

| N.º | Tarjeta | Pregunta de negocio | Visualización | Query |
|---|---|---|---|---|
| 30 | Ventas canceladas | ¿Cuánto dinero en venta neta representan los pedidos cancelados? | Número (moneda) | `04_operaciones_pagos.sql` |
| 29 | Pedidos en cuotas | ¿Qué porcentaje de los pedidos se paga en cuotas? | Número (porcentaje) | `04_operaciones_pagos.sql` |
| 31 | Tasa de entrega | ¿Qué porcentaje de los pedidos llegó a estado entregado? | Número (porcentaje) | `04_operaciones_pagos.sql` |
| 28 | Medio de pago principal | ¿Qué medio de pago concentra más pedidos? | Número (muestra el nombre) | `04_operaciones_pagos.sql` |
| 7 | Pedidos y ticket por mes | ¿Cómo evolucionan los pedidos y el valor promedio de cada pedido mes a mes? | Combinado (columnas: pedidos; línea: ticket promedio) | `04_operaciones_pagos.sql` |
| 20 | Ventas por medio de pago | ¿Cómo se distribuye la venta neta según el medio de pago? | Anillo | `04_operaciones_pagos.sql` |
| 33 | Detalle por medio de pago | ¿Cuántos pedidos, qué ticket y cuántas cuotas tiene cada medio de pago? | Tabla con colores condicionales | `04_operaciones_pagos.sql` |

## Filtros comunes

Se agregan al dashboard y actualizan las tarjetas a la vez. El año se toma de `vw_dim_fecha_filtro`, que lo expone como texto para que Metabase no lo muestre con separador de miles ("2,025"). Cada filtro es un Field Filter de Metabase: en las queries aparece como variable (`{{anio}}`, `{{categoria}}`, `{{zona}}`, `{{canal}}`) asociada a un campo del schema `dw`, dentro de un bloque opcional `[[AND ...]]`.

| Filtro | Variable en las queries | Campo | Tarjetas donde aplica |
|---|---|---|---|
| Año | `anio` | `vw_dim_fecha_filtro.anio` (año como texto) | todas |
| Canal de venta | `canal` | `dim_canal.canal` | todas menos 13 |
| Categoría | `categoria` | `dim_producto.categoria` | todas menos 11, 17 y la tabla dinámica de logística |
| Zona | `zona` | `dim_cliente.zona` | todas las de las solapas 1, 3 y 4; ninguna de la solapa 2 |

No se conecta un filtro a la tarjeta que agrupa por ese mismo campo, porque el gráfico quedaría con una sola barra o valor: canal en la 13, categoría en la 11 y la 17, y zona en toda la solapa 2, donde además los indicadores del NEA son fijos para la región. La tabla dinámica de logística responde solo a año y canal, porque desglosa por zona y transportista.

## Reglas de cálculo

- **Una métrica, una sola fórmula:** las ventas usan `venta_neta` de `fact_ventas` (o su suma por pedido en `fact_pedidos`), calculada una sola vez al armar el modelo. El margen sale de `margen` en `fact_ventas`.
- **Cancelados:** las ventas, los pedidos, el ticket, el margen, la logística y los medios de pago no cuentan los pedidos cancelados. Hay dos excepciones, ambas en la solapa 4: las ventas canceladas (tarjeta 30) cuentan solo los cancelados, y la tasa de entrega (tarjeta 31) los incluye en el total, porque mide efectividad sobre todos los pedidos.
- **Entregas:** los días de entrega (tarjetas 14, 25 y la tabla dinámica) se calculan solo con pedidos que ya tienen fecha de entrega. Si una zona no tiene entregas registradas, el valor queda vacío.
- **Ceros explícitos:** las zonas sin ventas (tarjetas 12 y 14), las categorías sin ventas (tarjeta 11) y los medios de pago sin pedidos (tarjeta 33) aparecen con 0 en lugar de desaparecer. Las tarjetas de nombre (17 y 28) muestran "Sin ventas" o "Sin pedidos" si los filtros no dejan datos.
- **Categoría en las tarjetas de pedidos:** el costo de envío, las cuotas y los días de entrega son del pedido y no de la línea, por eso viven en `fact_pedidos`. Al filtrar por categoría se consideran los pedidos que incluyen al menos un producto de esa categoría, y cada pedido se cuenta una sola vez, aunque tenga varias líneas.
- **Importe según la tarjeta:** con un filtro de categoría activo, el ticket promedio de la tarjeta 3 mide solo el gasto en esa categoría; el ticket por mes (7), las ventas por medio de pago (20), el detalle por medio de pago (33) y las ventas canceladas (30) usan el valor total de los pedidos que la incluyen. Sin filtro de categoría ambos criterios coinciden.
- **Rankings:** el top de clientes agrupa por `cliente_id` y muestra el número junto al nombre, porque hay nombres repetidos. Los rankings se limitan a 10 para no saturar el gráfico.

## Criterios

- **Una pregunta de negocio por tarjeta:** cada tarjeta parte de una pregunta y se elige la visualización que mejor la responde. Las solapas van de lo general a lo particular: qué se vende (resumen), dónde y cómo se entrega (logística), qué productos y categorías rinden (productos) y cómo se paga y se cumple (operaciones).
- **Número para los KPI:** los indicadores que responden "¿cuánto en total?" se muestran como un solo valor que se lee de un vistazo.
- **Combinado para dos medidas con distinta escala:** el costo y los días de entrega por zona (14) y los pedidos y el ticket por mes (7) usan columnas y línea con ejes separados, para leer ambas medidas en un solo gráfico sin que una aplaste a la otra.
- **Barras horizontales para rankings y comparaciones:** nombres largos de clientes, productos, provincias, zonas y categorías se leen mejor en horizontal, ordenados de mayor a menor.
- **Anillos solo para partes de un total con pocas categorías:** se usan en las ventas por canal (13) y en las ventas por medio de pago (20), que tienen cuatro y cinco partes.
- **Burbujas para tres variables:** la rentabilidad por producto (21) cruza venta neta, porcentaje de margen y unidades.
- **Tablas para el detalle:** la tabla dinámica de logística y el detalle por medio de pago permiten leer los valores exactos que los gráficos resumen.
- **Conectado a la base analítica:** Metabase se conecta a la base `costanera_digital` y solo ve el schema `dw`.

## Validación

Las 30 consultas se ejecutaron en Metabase sobre el schema `dw` y el dashboard se revisó solapa por solapa. El NEA aparece como zona en `dim_cliente.zona`, por lo que las tarjetas 12, 14, 22 y 23 comparan esa zona contra las demás.
