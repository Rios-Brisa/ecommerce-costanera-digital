-- Costanera Digital: consultas del dashboard, solapa 1: Resumen Ejecutivo.
-- Todas consultan el schema dw (modelo estrella) y usan Field Filters de Metabase.
-- Reglas de cálculo y filtros: docs/maquetado.md.

-- Tarjeta 01: Ventas netas. Visualización: Número.
-- Pregunta: ¿Cuánto se vendió en total?
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(ROUND(SUM(f.venta_neta), 0), 0) AS ventas_netas
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]];

-- Tarjeta 02: Pedidos. Visualización: Número.
-- Pregunta: ¿Cuántos pedidos se hicieron?
-- Filtros: año, categoría, zona y canal.
-- Con Categoría: cuenta los pedidos que incluyen al menos un producto de esa categoría.
-- Un pedido con varias categorías se cuenta en cada una.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COUNT(DISTINCT f.pedido_id) AS pedidos
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]];

-- Tarjeta 03: Ticket promedio. Visualización: Número.
-- Pregunta: ¿Cuánto gasta en promedio cada pedido?
-- Filtros: año, categoría, zona y canal.
-- Con Categoría: el importe es el gasto exclusivo en productos de esa categoría, por pedido que la incluye (no el valor total del pedido).
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT ROUND(SUM(f.venta_neta) / NULLIF(COUNT(DISTINCT f.pedido_id), 0), 0) AS ticket_promedio
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]];

-- Tarjeta 04: Margen Bruto. Visualización: Número.
-- Pregunta: ¿Qué porcentaje de la venta es ganancia bruta?
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(ROUND((SUM(f.margen) / NULLIF(SUM(f.venta_neta), 0)) * 100, 1), 0) AS margen_bruto_pct
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]];

-- Tarjeta 05: Clientes Recurrentes (solapa Resumen Ejecutivo). Visualización: Número (Porcentaje).
-- Pregunta: ¿Qué porcentaje de los clientes con compras realizó más de un pedido? Solo cuenta pedidos no cancelados.
-- Con Categoría: considera pedidos que incluyen al menos un producto de esa categoría.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
WITH pedidos_por_cliente AS (
    SELECT f.cliente_id,
           COUNT(DISTINCT f.pedido_id) AS cantidad_pedidos
    FROM dw.fact_pedidos f
    JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
    JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
    JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
    WHERE f.estado <> 'cancelado'
      [[AND {{anio}}]]
      [[AND {{zona}}]]
      [[AND {{canal}}]]
      [[AND EXISTS (
          SELECT 1 FROM dw.fact_ventas v2
          JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
          WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]]
    GROUP BY f.cliente_id
)
SELECT COALESCE(
           ROUND(100.0 * COUNT(*) FILTER (WHERE cantidad_pedidos > 1) / NULLIF(COUNT(*), 0), 1),
       0) AS clientes_recurrentes_pct
FROM pedidos_por_cliente;

-- Tarjeta 06: Ventas y margen por mes. Visualización: Área.
-- Pregunta: ¿Cómo evolucionan las ventas y el margen mes a mes?
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT DATE_TRUNC('month', d.fecha)::date AS mes,
       ROUND(SUM(f.venta_neta), 0) AS venta_neta,
       ROUND(SUM(f.margen), 0) AS margen
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]]
GROUP BY 1
ORDER BY 1;

-- Tarjeta 08: Top 10 clientes. Visualización: Barras horizontales.
-- Pregunta: ¿Quiénes son los clientes que más compran? El nombre lleva el número de cliente porque hay nombres repetidos.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT c.cliente || ' (#' || c.cliente_id || ')' AS cliente,
       ROUND(SUM(f.venta_neta), 0) AS venta_neta
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]]
GROUP BY c.cliente_id, c.cliente
ORDER BY venta_neta DESC
LIMIT 10;

-- Tarjeta 10: Ranking de provincias. Visualización: Barras horizontales.
-- Pregunta: ¿Qué provincias venden más?
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT c.provincia, ROUND(SUM(f.venta_neta), 0) AS venta_neta
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]]
GROUP BY c.provincia
ORDER BY venta_neta DESC
LIMIT 10;

-- Tarjeta 13: Ventas por canal. Visualización: Anillo.
-- Pregunta: ¿Por qué canal se vende más?
-- Filtros: año, categoría y zona (canal no se conecta: la tarjeta ya agrupa por canal).
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT ca.canal AS "Canal", ROUND(SUM(f.venta_neta), 0) AS venta_neta
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]]
GROUP BY ca.canal
ORDER BY venta_neta DESC;
