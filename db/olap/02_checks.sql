-- Costanera Digital: Controles de la base analitica (schema dw)

-- =====================================================================
-- Parte 1: Conteos de las dimensiones (la diferencia tiene que dar 0)
-- =====================================================================

SELECT tabla, origen, dw, origen - dw AS diferencia
FROM (
    SELECT 'clientes / dim_cliente' AS tabla,
           (SELECT COUNT(*) FROM public.clientes) AS origen,
           (SELECT COUNT(*) FROM dw.dim_cliente) AS dw
    UNION ALL
    SELECT 'productos / dim_producto',
           (SELECT COUNT(*) FROM public.productos),
           (SELECT COUNT(*) FROM dw.dim_producto)
    UNION ALL
    SELECT 'canales_venta / dim_canal',
           (SELECT COUNT(*) FROM public.canales_venta),
           (SELECT COUNT(*) FROM dw.dim_canal)
    UNION ALL
    SELECT 'medios_pago / dim_medio_pago',
           (SELECT COUNT(*) FROM public.medios_pago),
           (SELECT COUNT(*) FROM dw.dim_medio_pago)
    UNION ALL
    SELECT 'transportistas / dim_transportista',
           (SELECT COUNT(*) FROM public.transportistas),
           (SELECT COUNT(*) FROM dw.dim_transportista)
    UNION ALL
    -- dim_fecha se genera: espero 730 dias (2025 y 2026)
    SELECT 'dim_fecha (dias de 2025 y 2026)', 730, (SELECT COUNT(*) FROM dw.dim_fecha)
) c;

-- =====================================================================
-- Parte 2: Totales (la diferencia tiene que dar 0 o unos pocos centavos)
-- =====================================================================

-- En la venta neta puede haber centavos de diferencia por redondear cada linea.
SELECT concepto, origen, dw, ROUND(origen - dw, 2) AS diferencia
FROM (
    SELECT 'venta neta total' AS concepto,
           (SELECT ROUND(SUM(cantidad * precio_unitario * (1 - descuento)), 2) FROM public.detalle_pedidos) AS origen,
           (SELECT ROUND(SUM(venta_neta), 2) FROM dw.fact_ventas) AS dw
    UNION ALL
    SELECT 'costo de envio total',
           (SELECT SUM(costo_envio) FROM public.pedidos),
           (SELECT SUM(costo_envio) FROM dw.fact_pedidos)
    UNION ALL
    SELECT 'unidades vendidas',
           (SELECT SUM(cantidad) FROM public.detalle_pedidos),
           (SELECT SUM(unidades) FROM dw.fact_pedidos)
) t;

-- =====================================================================
-- Parte 3: Claves vacias (tienen que dar 0)
-- =====================================================================

SELECT 'fact_ventas con alguna clave vacia' AS control, COUNT(*) AS filas
FROM dw.fact_ventas
WHERE pedido_id IS NULL OR fecha IS NULL OR cliente_id IS NULL OR producto_id IS NULL
   OR canal_id IS NULL OR medio_pago_id IS NULL OR transportista_id IS NULL
UNION ALL
SELECT 'fact_pedidos con alguna clave vacia', COUNT(*)
FROM dw.fact_pedidos
WHERE pedido_id IS NULL OR fecha IS NULL OR cliente_id IS NULL
   OR canal_id IS NULL OR medio_pago_id IS NULL OR transportista_id IS NULL;

-- =====================================================================
-- Parte 4: Comparacion con el analisis (pueden diferir unos centavos por el redondeo)
-- =====================================================================

-- Ventas por categoria (sin cancelados): igual a la consulta 14 del analisis
SELECT p.categoria, ROUND(SUM(f.venta_neta), 2) AS venta_neta
FROM dw.fact_ventas f
JOIN dw.dim_producto p ON p.producto_id = f.producto_id
WHERE f.estado <> 'cancelado'
GROUP BY p.categoria
ORDER BY venta_neta DESC;

-- Ventas por zona (sin cancelados): igual a la consulta 15 del analisis
SELECT c.zona, ROUND(SUM(f.venta_neta), 2) AS venta_neta
FROM dw.fact_ventas f
JOIN dw.dim_cliente c ON c.cliente_id = f.cliente_id
WHERE f.estado <> 'cancelado'
GROUP BY c.zona
ORDER BY venta_neta DESC;
