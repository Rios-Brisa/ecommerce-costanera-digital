-- Costanera Digital: base analitica (modelo estrella) en el schema dw.
-- Se arma desde la base transaccional (schema public) con CREATE TABLE ... AS SELECT,
-- segun el analisis previo (docs/analisis-denormalizacion.md).
-- Orden: tablas de hechos, dimensiones, calendario y vista para Metabase.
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

-- Control: la cantidad de filas tiene que coincidir con el origen (3872).
SELECT (SELECT COUNT(*) FROM public.detalle_pedidos) AS lineas_detalle,
       (SELECT COUNT(*) FROM dw.fact_ventas) AS lineas_fact_ventas;

-- fact_pedidos: una fila por pedido.
-- Guardo aca lo que es del pedido y no de la linea (costo de envio, cuotas, dias de entrega),
-- para no sumar el envio una vez por cada producto del pedido.
CREATE TABLE dw.fact_pedidos AS
SELECT p.id AS pedido_id,
       p.fecha_pedido AS fecha,
       p.cliente_id,
       p.canal_id,
       p.medio_pago_id,
       p.transportista_id,
       p.estado,
       p.cuotas,
       p.costo_envio,
       p.fecha_entrega - p.fecha_pedido AS dias_hasta_entrega,   -- vacio si el pedido todavia no se entrego
       v.unidades,
       v.venta_neta
FROM public.pedidos p
JOIN (SELECT pedido_id, SUM(cantidad) AS unidades, SUM(venta_neta) AS venta_neta
      FROM dw.fact_ventas
      GROUP BY pedido_id) v ON v.pedido_id = p.id;

-- Control: un registro por pedido (1500).
SELECT (SELECT COUNT(*) FROM public.pedidos) AS total_pedidos,
       (SELECT COUNT(*) FROM dw.fact_pedidos) AS filas_fact_pedidos;

-- =====================================================================
-- Dimensiones (como separar los numeros)
-- =====================================================================

-- dim_cliente: quien compra y desde donde. 
-- Junto clientes con provincias.
CREATE TABLE dw.dim_cliente AS
SELECT c.id AS cliente_id,
       c.nombre AS cliente,
       c.tipo,
       c.ciudad,
       pr.nombre AS provincia,
       pr.zona,
       c.fecha_alta
FROM public.clientes c
JOIN public.provincias pr ON pr.id = c.provincia_id;

-- dim_producto: que se vende. 
-- Junto productos con categorias y proveedores.
CREATE TABLE dw.dim_producto AS
SELECT p.id AS producto_id,
       p.nombre AS producto,
       ca.nombre AS categoria,
       pv.nombre AS proveedor
FROM public.productos p
JOIN public.categorias ca ON ca.id = p.categoria_id
JOIN public.proveedores pv ON pv.id = p.proveedor_id;

-- dim_canal: por donde se vende.
CREATE TABLE dw.dim_canal AS
SELECT id AS canal_id, nombre AS canal
FROM public.canales_venta;

-- dim_medio_pago: como se paga.
CREATE TABLE dw.dim_medio_pago AS
SELECT id AS medio_pago_id, nombre AS medio_pago, permite_cuotas
FROM public.medios_pago;

-- dim_transportista: como se envia.
CREATE TABLE dw.dim_transportista AS
SELECT id AS transportista_id, nombre AS transportista
FROM public.transportistas;

-- dim_fecha: cuando ocurre. 
-- Genero todos los dias de 2025 y 2026 (no solo los que tuvieron pedidos),
-- asi los dias o meses sin ventas tambien aparecen en los graficos.
CREATE TABLE dw.dim_fecha AS
SELECT f.fecha,
       EXTRACT(YEAR FROM f.fecha)::int AS anio,
       EXTRACT(QUARTER FROM f.fecha)::int AS trimestre,
       EXTRACT(MONTH FROM f.fecha)::int AS mes,
       (ARRAY['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto',
              'septiembre', 'octubre', 'noviembre', 'diciembre'])[EXTRACT(MONTH FROM f.fecha)::int] AS nombre_mes,
       TO_CHAR(f.fecha, 'YYYY-MM') AS anio_mes,
       EXTRACT(DAY FROM f.fecha)::int AS dia,
       EXTRACT(ISODOW FROM f.fecha)::int AS dia_semana,   -- 1 = lunes ... 7 = domingo
       (ARRAY['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'])[EXTRACT(ISODOW FROM f.fecha)::int] AS nombre_dia,
       EXTRACT(ISODOW FROM f.fecha) IN (6, 7) AS es_fin_de_semana
FROM (SELECT DATE '2025-01-01' + g AS fecha FROM generate_series(0, 729) AS g) f;

-- =====================================================================
-- Vista para Metabase (capa de consumo)
-- =====================================================================

-- vw_dim_fecha_filtro: igual a dim_fecha, pero con el anio como texto.
-- Metabase muestra el anio numerico con separador de miles ("2,025") en los filtros;
-- como texto se ve "2025". El modelo fisico (dim_fecha) queda intacto.
-- Las consultas del dashboard unen por fecha contra esta vista y el filtro Año usa su campo anio.
CREATE OR REPLACE VIEW dw.vw_dim_fecha_filtro AS
SELECT fecha,
       anio::character varying(4) AS anio,
       trimestre,
       mes,
       nombre_mes,
       anio_mes,
       dia,
       dia_semana,
       nombre_dia,
       es_fin_de_semana
FROM dw.dim_fecha;
