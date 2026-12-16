-- Costanera Digital: consultas del dashboard, solapa 3: Productos y Categorías.
-- Todas consultan el schema dw (modelo estrella) y usan Field Filters de Metabase.
-- Reglas de cálculo y filtros: docs/maquetado.md.

-- Tarjeta 17: Categoría líder. Visualización: Número (texto).
-- Pregunta: ¿Qué categoría vende más? Si los filtros no dejan ventas, muestra "Sin ventas".
-- No se filtra por Categoría: la tarjeta ya compara todas las categorías.
-- Filtros: año, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE((
    SELECT p.categoria
    FROM dw.fact_ventas f
    JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
    JOIN dw.dim_producto p ON p.producto_id = f.producto_id
    JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
    JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
    WHERE f.estado <> 'cancelado'
      [[AND {{anio}}]]
      [[AND {{zona}}]]
      [[AND {{canal}}]]
    GROUP BY p.categoria
    ORDER BY SUM(f.venta_neta) DESC, p.categoria
    LIMIT 1
), 'Sin ventas') AS categoria_lider;

-- Tarjeta 18: Precio Promedio por Unidad. Visualización: Número (Moneda).
-- Pregunta: ¿Cuál es el valor promedio de venta neta por unidad vendida? Solo cuenta ventas no canceladas.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(ROUND(SUM(f.venta_neta) / NULLIF(SUM(f.cantidad), 0), 0), 0) AS precio_promedio_unidad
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

-- Tarjeta 26: SKU Vendidos. Visualización: Número.
-- Pregunta: ¿Cuántos productos distintos (SKU) tuvieron ventas? Solo cuenta ventas no canceladas.
-- Nota: cuenta productos distintos con al menos una venta, no unidades vendidas (eso lo muestra la tarjeta 27).
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(COUNT(DISTINCT f.producto_id), 0) AS "SKU Vendidos"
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

-- Tarjeta 27: Unidades vendidas. Visualización: Número.
-- Pregunta: ¿Cuántas unidades se vendieron? Solo cuenta ventas no canceladas.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(SUM(f.cantidad), 0) AS "Unidades Vendidas"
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

-- Tarjeta 09: Top 10 productos. Visualización: Barras horizontales.
-- Pregunta: ¿Qué productos venden más? Solo cuenta ventas no canceladas.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT CASE
         WHEN LENGTH(p.producto) <= 28 THEN p.producto
         ELSE SUBSTRING(p.producto FROM '^.{1,28}(?=\s|$)') || '...'
       END AS "Producto",
       ROUND(COALESCE(SUM(f.venta_neta), 0), 0) AS venta_neta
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
GROUP BY p.producto_id, p.producto
ORDER BY venta_neta DESC, p.producto
LIMIT 10;

-- Tarjeta 11: Ventas por Categoría. Visualización: Barras horizontales.
-- Pregunta: ¿Qué parte de la venta aporta cada categoría? Las categorías sin ventas aparecen con 0.
-- No se filtra por Categoría: la tarjeta ya compara todas las categorías.
-- Filtros: año, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT p.categoria AS "Categoría",
       ROUND(COALESCE(SUM(v.venta_neta), 0), 0) AS venta_neta
FROM dw.dim_producto p
LEFT JOIN (
    SELECT f.producto_id, f.venta_neta
    FROM dw.fact_ventas f
    JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
    JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
    JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
    WHERE f.estado <> 'cancelado'
      [[AND {{anio}}]]
      [[AND {{zona}}]]
      [[AND {{canal}}]]
) v ON v.producto_id = p.producto_id
GROUP BY p.categoria
ORDER BY venta_neta DESC;

-- Tarjeta 21: Rentabilidad vs. Venta por Producto. Visualización: Dispersión (Burbujas).
-- Pregunta: ¿Cómo se posicionan los productos según su venta neta y su porcentaje de margen? Solo cuenta ventas no canceladas.
-- Ejes: X = venta_neta, Y = rentabilidad_pct, Tamaño de burbuja = unidades.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT p.producto AS "Producto",
       p.categoria AS "Categoria",
       ROUND(COALESCE(SUM(f.venta_neta), 0), 0) AS venta_neta,
       ROUND(COALESCE(SUM(f.margen) * 100.0 / NULLIF(SUM(f.venta_neta), 0), 0), 1) AS rentabilidad_pct,
       COALESCE(SUM(f.cantidad), 0) AS "Unidades"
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
GROUP BY p.producto_id, p.producto, p.categoria
HAVING SUM(f.venta_neta) > 0
ORDER BY venta_neta DESC;
