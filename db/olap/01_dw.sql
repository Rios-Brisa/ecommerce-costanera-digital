-- Costanera Digital: base analitica (modelo estrella) en el schema dw.
-- Se arma desde la base transaccional (schema public) con CREATE TABLE ... AS SELECT,
-- segun el analisis previo (docs/analisis-denormalizacion.md).
-- Orden: tablas de hechos, dimensiones y calendario.
-- Sin claves primarias ni foraneas: la base analitica solo se consulta y los JOIN
-- funcionan igual uniendo las columnas por valor.
-- Se puede volver a correr: borra el schema dw y lo crea de nuevo.

DROP SCHEMA IF EXISTS dw CASCADE;
CREATE SCHEMA dw;

-- =====================================================================
-- Tablas de hechos (que se mide)
-- =====================================================================

-- fact_ventas: una fila por linea de pedido.
-- Calculo venta_neta, costo_total y margen una sola vez, aca.
CREATE TABLE dw.fact_ventas AS
SELECT d.pedido_id,
       p.fecha_pedido AS fecha,
       p.cliente_id,
       d.producto_id,
       p.canal_id,
       p.medio_pago_id,
       p.transportista_id,
       p.estado,
       d.cantidad,
       d.precio_unitario,
       d.costo_unitario,
       d.descuento,
       (d.cantidad * d.precio_unitario * (1 - d.descuento))::numeric(14,2) AS venta_neta,
       (d.cantidad * d.costo_unitario)::numeric(14,2) AS costo_total,
       (d.cantidad * d.precio_unitario * (1 - d.descuento) - d.cantidad * d.costo_unitario)::numeric(14,2) AS margen
FROM public.detalle_pedidos d
JOIN public.pedidos p ON p.id = d.pedido_id;

-- Control: la cantidad de filas tiene que coincidir con el origen (3813).
SELECT (SELECT COUNT(*) FROM public.detalle_pedidos) AS lineas_detalle,
       (SELECT COUNT(*) FROM dw.fact_ventas) AS lineas_fact_ventas;
