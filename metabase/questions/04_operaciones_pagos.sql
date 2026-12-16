-- Costanera Digital: consultas del dashboard, solapa 4: Operaciones y Pagos.
-- Todas consultan el schema dw (modelo estrella) y usan Field Filters de Metabase.
-- Reglas de cálculo y filtros: docs/maquetado.md.

-- Tarjeta 28: Medio de Pago Principal. Visualización: Número (muestra el nombre).
-- Pregunta: ¿Qué medio de pago concentra más pedidos? Solo cuenta pedidos no cancelados. Si los filtros no dejan pedidos, muestra "Sin pedidos".
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez).
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE((
    SELECT REPLACE(REPLACE(INITCAP(mp.medio_pago), ' De ', ' de '), ' En ', ' en ')
    FROM dw.fact_pedidos f
    JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
    JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
    JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
    JOIN dw.dim_medio_pago mp ON mp.medio_pago_id = f.medio_pago_id
    WHERE f.estado <> 'cancelado'
    [[AND {{anio}}]]
    [[AND {{zona}}]]
    [[AND {{canal}}]]
    [[AND EXISTS (
        SELECT 1 FROM dw.fact_ventas v2
        JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
        WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]]
    GROUP BY mp.medio_pago
    ORDER BY COUNT(*) DESC, mp.medio_pago
    LIMIT 1
), 'Sin pedidos') AS medio_pago_principal;

-- Tarjeta 29: Pedidos en Cuotas. Visualización: Número (porcentaje).
-- Pregunta: ¿Qué porcentaje de los pedidos se paga en cuotas (más de 1 cuota)? Solo cuenta pedidos no cancelados.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez).
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(ROUND(100.0 * COUNT(*) FILTER (WHERE f.cuotas > 1)
       / NULLIF(COUNT(*), 0), 1), 0) AS pedidos_en_cuotas_pct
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
      WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]];

-- Tarjeta 30: Monto Perdido por Cancelaciones. Visualización: Número (Moneda).
-- Pregunta: ¿Cuánto dinero en venta neta representan los pedidos cancelados? INCLUYE únicamente pedidos en estado cancelado.
-- Con Categoría: considera los pedidos cancelados que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez). El importe es el valor total del pedido que contiene al menos un producto de la categoría filtrada, no solo el de esa categoría.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(ROUND(SUM(f.venta_neta), 0), 0) AS monto_cancelado
FROM dw.fact_pedidos f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE f.estado = 'cancelado'
  [[AND {{anio}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]]
  [[AND EXISTS (
      SELECT 1 FROM dw.fact_ventas v2
      JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
      WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]];

-- Tarjeta 31: Tasa de Entrega. Visualización: Número (porcentaje).
-- Pregunta: ¿Qué porcentaje de los pedidos llegó a estado entregado? INCLUYE pedidos cancelados en el total, porque mide efectividad.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez).
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(ROUND(100.0 * COUNT(*) FILTER (WHERE f.estado = 'entregado')
       / NULLIF(COUNT(*), 0), 1), 0) AS tasa_entrega_pct
FROM dw.fact_pedidos f
JOIN dw.vw_dim_fecha_filtro d ON d.fecha = f.fecha
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
JOIN dw.dim_canal ca ON ca.canal_id = f.canal_id
WHERE 1 = 1
  [[AND {{anio}}]]
  [[AND {{zona}}]]
  [[AND {{canal}}]]
  [[AND EXISTS (
      SELECT 1 FROM dw.fact_ventas v2
      JOIN dw.dim_producto p ON p.producto_id = v2.producto_id
      WHERE v2.pedido_id = f.pedido_id AND {{categoria}})]];

-- Tarjeta 07: Pedidos y Ticket por Mes. Visualización: Combo (columnas = pedidos, línea = ticket promedio).
-- Pregunta: ¿Cómo evolucionan los pedidos y el valor promedio de cada pedido mes a mes? Solo cuenta pedidos no cancelados.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez). El ticket es el valor total del pedido que contiene al menos un producto de la categoría filtrada, no solo el de esa categoría.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT DATE_TRUNC('month', d.fecha)::date AS Mes,
       COUNT(*) AS Pedidos,
       ROUND(COALESCE(AVG(f.venta_neta), 0), 0) AS ticket_promedio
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
GROUP BY 1
ORDER BY 1;

-- Tarjeta 20: Ventas por Medio de Pago. Visualización: Anillo.
-- Pregunta: ¿Cómo se distribuye la venta neta total según el medio de pago? Solo cuenta pedidos no cancelados.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez). El importe es el valor total del pedido que contiene al menos un producto de la categoría filtrada, no solo el de esa categoría.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT COALESCE(mp.medio_pago, 'Sin especificar') AS medio_pago,
       ROUND(COALESCE(SUM(f.venta_neta), 0), 0) AS venta_neta
FROM dw.fact_pedidos f
LEFT JOIN dw.dim_medio_pago mp ON mp.medio_pago_id = f.medio_pago_id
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
GROUP BY 1
ORDER BY venta_neta DESC;

-- Tarjeta 33: Detalle por Medio de Pago. Visualización: Tabla (con colores condicionales).
-- Pregunta: ¿Cuántos pedidos, qué ticket y cuántas cuotas tiene cada medio de pago? Solo cuenta pedidos no cancelados. Los medios sin pedidos aparecen con 0.
-- Con Categoría: considera los pedidos que incluyen al menos un producto de esa categoría (cada pedido se cuenta una vez). El ticket es el valor total del pedido que contiene al menos un producto de la categoría filtrada, no solo el de esa categoría.
-- Filtros: año, categoría, zona y canal.
-- Variables (Field Filter): anio = Dw > Vw Dim Fecha Filtro > Anio, alias d.anio; categoria = Dw > Dim Producto > Categoria, alias p.categoria; zona = Dw > Dim Cliente > Zona, alias c.zona; canal = Dw > Dim Canal > Canal, alias ca.canal.
SELECT REPLACE(REPLACE(INITCAP(mp.medio_pago), ' De ', ' de '), ' En ', ' en ') AS medio_pago,
       COALESCE(v.pedidos, 0) AS pedidos,
       COALESCE(ROUND(100.0 * v.pedidos / NULLIF(SUM(v.pedidos) OVER (), 0), 1), 0) AS participacion_pct,
       COALESCE(ROUND(v.ticket, 0), 0) AS ticket_promedio,
       COALESCE(ROUND(v.cuotas, 1), 0) AS cuotas_promedio
FROM dw.dim_medio_pago mp
LEFT JOIN (
    SELECT f.medio_pago_id,
           COUNT(*) AS pedidos,
           AVG(f.venta_neta) AS ticket,
           AVG(f.cuotas) AS cuotas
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
    GROUP BY f.medio_pago_id
) v ON v.medio_pago_id = mp.medio_pago_id
ORDER BY pedidos DESC, mp.medio_pago;
