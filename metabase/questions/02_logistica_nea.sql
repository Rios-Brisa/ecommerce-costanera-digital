-- Costanera Digital: consultas del dashboard, solapa 2: Logística y NEA.
-- Todas consultan el schema dw (modelo estrella) y usan Field Filters de Metabase.
-- Reglas de cálculo y filtros: docs/maquetado.md.

-- Tarjeta 22: Ventas NEA. Visualización: Número.
-- Pregunta: ¿Cuál es la venta neta total acumulada en la zona NEA? Solo cuenta ventas no canceladas.
-- No se filtra por Zona: compara siempre NEA contra el total de zonas.
-- Filtros: año, categoría y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT ROUND(COALESCE(SUM(f.venta_neta), 0), 0) AS ventas_nea
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
WHERE f.estado <> 'cancelado'
  AND c.zona = 'NEA'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{canal}}]];

-- Tarjeta 23: Porcentaje de ventas NEA. Visualización: Número (Porcentaje).
-- Pregunta: ¿Qué porcentaje de las ventas netas totales representa la zona NEA? Solo cuenta ventas no canceladas.
-- No se filtra por Zona: compara siempre NEA contra el total de zonas.
-- Filtros: año, categoría y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(
           SUM(CASE WHEN c.zona = 'NEA' THEN f.venta_neta ELSE 0 END)
           / NULLIF(SUM(f.venta_neta), 0),
       0) AS pct_ventas_nea
FROM dw.fact_ventas f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{categoria}}]]
  [[AND {{canal}}]];

-- Tarjeta 24: Costo de envío promedio. Visualización: Número (Moneda).
-- Pregunta: ¿Cuál es el costo de envío promedio por pedido? Solo cuenta pedidos no cancelados.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez).
-- Filtros: año, categoría y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT ROUND(COALESCE(AVG(f.costo_envio), 0), 0) AS costo_envio_promedio
FROM dw.fact_pedidos f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  [[AND {{anio}}]]
  [[AND {{canal}}]]
  [[AND EXISTS (
      SELECT 1 FROM dw.fact_ventas v2
      JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
      WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]];

-- Tarjeta 25: Días de entrega promedio. Visualización: Número.
-- Pregunta: ¿Cuántos días tarda en promedio la entrega de un pedido? Solo cuenta pedidos ya entregados.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez).
-- Filtros: año, categoría y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT ROUND(COALESCE(AVG(f.dias_hasta_entrega), 0), 1) AS dias_entrega_promedio
FROM dw.fact_pedidos f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado <> 'cancelado'
  AND f.dias_hasta_entrega IS NOT NULL
  [[AND {{anio}}]]
  [[AND {{canal}}]]
  [[AND EXISTS (
      SELECT 1 FROM dw.fact_ventas v2
      JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
      WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]];

-- Tarjeta 12: Ventas por zona (solapa Logística y NEA). Visualización: Barras horizontales.
-- Pregunta: ¿Cuánto pesa el NEA frente al resto de las zonas? Las zonas sin ventas aparecen con 0.
-- Filtros: año, categoría y canal. Zona no se conecta: la tarjeta ya compara todas las zonas.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT z.zona AS "Zona",
       ROUND(COALESCE(SUM(v.venta_neta), 0), 0) AS venta_neta
FROM (SELECT DISTINCT zona FROM dw.dim_cliente) z
LEFT JOIN (
    SELECT c.zona, f.venta_neta
    FROM dw.fact_ventas f
    JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
    JOIN dw.dim_producto p ON p.producto_id = f.producto_id
    JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
    JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
    WHERE f.estado <> 'cancelado'
      [[AND {{anio}}]]
      [[AND {{categoria}}]]
      [[AND {{canal}}]]
) v ON v.zona = z.zona
GROUP BY z.zona
ORDER BY venta_neta DESC;

-- Tarjeta 14: Costo y días de entrega por zona. Visualización: Combinado (columnas + línea).
-- Pregunta: ¿Cuánto cuesta y cuánto tarda en promedio un envío a cada zona?
-- Las zonas sin pedidos aparecen con costo 0 y pedidos 0. Los días quedan vacíos (NULL) si la zona no tiene entregas registradas.
-- Costo: promedio de todos los pedidos no cancelados. Días: promedio solo de los pedidos ya entregados.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez).
-- Filtros: año, categoría y canal. Zona no se conecta: la tarjeta ya compara todas las zonas.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT z.zona AS "Zona",
       ROUND(COALESCE(AVG(v.costo_envio), 0), 0) AS costo_envio_promedio,
       ROUND(AVG(v.dias_hasta_entrega), 1)       AS dias_entrega_promedio,
       COUNT(v.pedido_id)                        AS pedidos
FROM (SELECT DISTINCT zona FROM dw.dim_cliente) z
LEFT JOIN (
    SELECT c.zona, f.pedido_id, f.costo_envio, f.dias_hasta_entrega
    FROM dw.fact_pedidos f
    JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
    JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
    JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
    WHERE f.estado <> 'cancelado'
      [[AND {{anio}}]]
      [[AND {{canal}}]]
      [[AND EXISTS (
          SELECT 1 FROM dw.fact_ventas v2
          JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
          WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]]
) v ON v.zona = z.zona
GROUP BY z.zona
ORDER BY costo_envio_promedio ASC, z.zona;

-- Nota: esta consulta fue generada con el editor visual (GUI) de Metabase, no se escribió a mano.
-- Tarjeta (sin número): Detalle Logístico por Zona y Transportista. Visualización: Tabla dinámica.
-- Pregunta: ¿Cuántos pedidos, qué costo de envío y cuántos días de entrega tiene cada transportista en cada zona? Solo cuenta pedidos no cancelados.
-- Filtros: año y canal. Categoría no se conecta porque fact_pedidos no tiene detalle a nivel producto.
SELECT
  "Dim Cliente - Cliente"."zona" AS "Dim Cliente - Cliente__zona",
  "Dim Transportista - Transportista"."transportista" AS "Dim Transportista - Transportista__transportista",
  COUNT(*) AS "count",
  AVG("dw"."fact_pedidos"."costo_envio") AS "avg",
  AVG("dw"."fact_pedidos"."dias_hasta_entrega") AS "avg_2"
FROM
  "dw"."fact_pedidos"
  LEFT JOIN (
    SELECT
      "dw"."dim_cliente"."cliente_id" AS "cliente_id",
      "dw"."dim_cliente"."cliente" AS "cliente",
      "dw"."dim_cliente"."tipo" AS "tipo",
      "dw"."dim_cliente"."ciudad" AS "ciudad",
      "dw"."dim_cliente"."provincia" AS "provincia",
      "dw"."dim_cliente"."zona" AS "zona",
      "dw"."dim_cliente"."fecha_alta" AS "fecha_alta"
    FROM
      "dw"."dim_cliente"
  ) AS "Dim Cliente - Cliente" ON "dw"."fact_pedidos"."cliente_id" = "Dim Cliente - Cliente"."cliente_id"
  LEFT JOIN (
    SELECT
      "dw"."dim_transportista"."transportista_id" AS "transportista_id",
      "dw"."dim_transportista"."transportista" AS "transportista"
    FROM
      "dw"."dim_transportista"
  ) AS "Dim Transportista - Transportista" ON "dw"."fact_pedidos"."transportista_id" = "Dim Transportista - Transportista"."transportista_id"
  LEFT JOIN (
    SELECT
      "dw"."vw_dim_fecha_filtro"."fecha" AS "fecha",
      "dw"."vw_dim_fecha_filtro"."anio" AS "anio",
      "dw"."vw_dim_fecha_filtro"."trimestre" AS "trimestre",
      "dw"."vw_dim_fecha_filtro"."mes" AS "mes",
      "dw"."vw_dim_fecha_filtro"."nombre_mes" AS "nombre_mes",
      "dw"."vw_dim_fecha_filtro"."anio_mes" AS "anio_mes",
      "dw"."vw_dim_fecha_filtro"."dia" AS "dia",
      "dw"."vw_dim_fecha_filtro"."dia_semana" AS "dia_semana",
      "dw"."vw_dim_fecha_filtro"."nombre_dia" AS "nombre_dia",
      "dw"."vw_dim_fecha_filtro"."es_fin_de_semana" AS "es_fin_de_semana"
    FROM
      "dw"."vw_dim_fecha_filtro"
  ) AS "Vw Dim Fecha Filtro - Fecha" ON "dw"."fact_pedidos"."fecha" = "Vw Dim Fecha Filtro - Fecha"."fecha"
  LEFT JOIN (
    SELECT
      "dw"."dim_canal"."canal_id" AS "canal_id",
      "dw"."dim_canal"."canal" AS "canal"
    FROM
      "dw"."dim_canal"
  ) AS "Dim Canal - Canal" ON "dw"."fact_pedidos"."canal_id" = "Dim Canal - Canal"."canal_id"
WHERE
  ("dw"."fact_pedidos"."estado" <> 'cancelado')
  OR ("dw"."fact_pedidos"."estado" IS NULL)
GROUP BY
  "Dim Cliente - Cliente"."zona",
  "Dim Transportista - Transportista"."transportista"
ORDER BY
  "Dim Cliente - Cliente"."zona" ASC,
  "Dim Transportista - Transportista"."transportista" ASC
