# Análisis previo a la desnormalización: de la base transaccional al modelo estrella

> **Objetivo:** explorar la base transaccional de Costanera Digital con consultas, ver qué tan costoso resulta responder preguntas de negocio sobre ella y, a partir de eso, definir las tablas de hechos y las dimensiones del modelo estrella de la base analítica (schema `dw`).

>**Referencias:** el diagrama entidad-relación (DER) de la base transaccional (OLTP) está en [`diagramas/der-oltp.png`](diagramas/der-oltp.png) y el del modelo estrella (OLAP) que resulta de este análisis, en [`diagramas/der-olap.png`](diagramas/der-olap.png).

> 💡 **Nota:** este análisis se redactó antes de definir el alcance y las consultas del dashboard, y se conserva como registro del razonamiento que dio origen al modelo estrella. El estado final del proyecto está en [`alcance-mvp.md`](alcance-mvp.md) (qué incluye el MVP) y en [`maquetado.md`](maquetado.md) (las 4 solapas del dashboard, sus filtros y sus reglas de cálculo). Las consultas finales del dashboard están en [`../metabase/questions/`](../metabase/questions/).

> ![DER de la base transaccional (OLTP) de Costanera Digital](diagramas/der-oltp.png "DER de la base transaccional (OLTP)")

---

## 1. Explorar la base transaccional con consultas

La base tiene las siguientes tablas:

|      Tabla       | Contenido                                                                                                               |
|------------------|-------------------------------------------------------------------------------------------------------------------------|
| `clientes`       | Clientes                                                                                                                |
| `provincias`     | Las 24 jurisdicciones de Argentina (23 provincias y CABA), con su zona logística y costo de envío                       |
| `productos`      | Productos (costo, precio de lista y stock)                                                                              |
| `categorias`     | Categorías de los productos                                                                                             |
| `proveedores`    | Proveedores de cada producto                                                                                            |
| `pedidos`        | Pedidos (cliente, canal, medio de pago, transportista, empleado que lo atendió, fechas, estado, cuotas, costo de envío) |
| `detalle_pedidos`| Líneas de cada pedido (producto, cantidad, precio, costo y descuento)                                                   |
| `canales_venta`  | Canales de venta                                                                                                        |
| `medios_pago`    | Medios de pago y si permiten cuotas                                                                                     |
| `transportistas` | Empresas de transporte                                                                                                  |
| `empleados`      | Equipo de la empresa, con su cargo y su jefe (otra fila de la misma tabla)                                              |


> 💡 **Nota:** Todos los valores monetarios de la base de datos están expresados en pesos argentinos (ARS).

**1. Listar clientes**
```sql
SELECT * 
FROM clientes;
```

**2. Nombre y precio de lista de los productos**
```sql
SELECT nombre, precio_lista 
FROM productos;
```

**3. Productos con precio mayor a $1.000.000**
```sql
SELECT nombre, precio_lista
FROM productos
WHERE precio_lista > 1000000
ORDER BY precio_lista DESC;
```

**4. Cantidad total de pedidos**
```sql
SELECT COUNT(*) AS total_pedidos 
FROM pedidos;
```

**5. Productos con poco stock (menos de 20 unidades)**
```sql
SELECT nombre, stock 
FROM productos WHERE stock < 20 ORDER BY stock;
```

**6. ¿A qué categoría pertenece cada producto?**
```sql
SELECT p.nombre AS producto, c.nombre AS categoria
FROM productos p
JOIN categorias c ON c.id = p.categoria_id;
```

**7. ¿Qué proveedor tiene cada producto?**

```sql
SELECT p.nombre, pv.nombre AS proveedor
FROM productos p
JOIN proveedores pv ON pv.id = p.proveedor_id;
```

**8. Productos caros (precio de lista superior a $1.000.000) y su proveedor**

```sql
SELECT p.nombre AS producto, pv.nombre AS proveedor, p.precio_lista
FROM productos p
JOIN proveedores pv ON pv.id = p.proveedor_id
WHERE p.precio_lista > 1000000;
```

**9. Productos caros (precio de lista superior a $1.000.000) y su categoría**

```sql
SELECT p.nombre AS producto, ca.nombre AS categoria, p.precio_lista
FROM productos p
JOIN categorias ca ON ca.id = p.categoria_id
WHERE p.precio_lista > 1000000;
```

**10. Pedidos con su cliente, canal y medio de pago**
```sql
SELECT p.id AS pedido, c.nombre AS cliente, ca.nombre AS canal, m.nombre AS medio_pago
FROM pedidos p
JOIN clientes c ON c.id = p.cliente_id
JOIN canales_venta ca ON ca.id = p.canal_id
JOIN medios_pago m ON m.id = p.medio_pago_id;
```

**11. ¿Qué compran los clientes del NEA?**
```sql
SELECT c.nombre AS cliente, pr.nombre AS provincia, prod.nombre AS producto, d.cantidad
FROM pedidos p
JOIN clientes c ON c.id = p.cliente_id
JOIN provincias pr ON pr.id = c.provincia_id
JOIN detalle_pedidos d ON d.pedido_id = p.id
JOIN productos prod ON prod.id = d.producto_id
WHERE pr.zona = 'NEA';
```

**12. ¿Qué clientes todavía no compraron?** (LEFT JOIN)
```sql
SELECT c.nombre
FROM clientes c
LEFT JOIN pedidos p ON p.cliente_id = c.id
WHERE p.id IS NULL;
```

**13. ¿Quién es el jefe de cada empleado?** (la tabla se une consigo misma)
```sql
SELECT e.nombre AS empleado, e.cargo, j.nombre AS jefe
FROM empleados e
LEFT JOIN empleados j ON j.id = e.jefe_id
ORDER BY j.nombre, e.nombre;
```

**14. ¿Cuánto se vendió por categoría?**
```sql
SELECT ca.nombre AS categoria,
       ROUND(SUM(d.cantidad * d.precio_unitario * (1 - d.descuento)), 2) AS venta_neta
FROM detalle_pedidos d
JOIN pedidos p ON p.id = d.pedido_id
JOIN productos pr ON pr.id = d.producto_id
JOIN categorias ca ON ca.id = pr.categoria_id
WHERE p.estado <> 'cancelado'
GROUP BY ca.nombre
ORDER BY venta_neta DESC;
```

**15. ¿Cuánto se vendió por zona?**
```sql
SELECT pr.zona,
       ROUND(SUM(d.cantidad * d.precio_unitario * (1 - d.descuento)), 2) AS venta_neta
FROM detalle_pedidos d
JOIN pedidos p ON p.id = d.pedido_id
JOIN clientes c ON c.id = p.cliente_id
JOIN provincias pr ON pr.id = c.provincia_id
WHERE p.estado <> 'cancelado'
GROUP BY pr.zona
ORDER BY venta_neta DESC;
```
**16. ¿Quiénes son los 10 clientes que más compran?**
```sql
SELECT c.nombre AS cliente,
       ROUND(SUM(d.cantidad * d.precio_unitario * (1 - d.descuento)), 2) AS venta_neta
FROM detalle_pedidos d
JOIN pedidos p ON p.id = d.pedido_id
JOIN clientes c ON c.id = p.cliente_id
WHERE p.estado <> 'cancelado'
GROUP BY c.id, c.nombre
ORDER BY venta_neta DESC
LIMIT 10;
```
💡 Se agrupa por `c.id` además del nombre porque dos clientes distintos podrían llamarse igual y, si se agrupara solo por nombre, sus compras se sumarían juntas.

**17. ¿Qué provincias venden más?**
```sql
SELECT pr.nombre AS provincia,
       pr.zona,
       ROUND(SUM(d.cantidad * d.precio_unitario * (1 - d.descuento)), 2) AS venta_neta
FROM detalle_pedidos d
JOIN pedidos p ON p.id = d.pedido_id
JOIN clientes c ON c.id = p.cliente_id
JOIN provincias pr ON pr.id = c.provincia_id
WHERE p.estado <> 'cancelado'
GROUP BY pr.id, pr.nombre, pr.zona
ORDER BY venta_neta DESC
LIMIT 10;
```

**18. ¿Cuánto se ganó por categoría? (margen)**
```sql
SELECT ca.nombre AS categoria,
       ROUND(SUM(d.cantidad * d.precio_unitario * (1 - d.descuento)), 2) AS venta_neta,
       ROUND(SUM(d.cantidad * d.precio_unitario * (1 - d.descuento) - d.cantidad * d.costo_unitario), 2) AS margen,
       ROUND(100.0 * SUM(d.cantidad * d.precio_unitario * (1 - d.descuento) - d.cantidad * d.costo_unitario)
             / SUM(d.cantidad * d.precio_unitario * (1 - d.descuento)), 1) AS margen_pct
FROM detalle_pedidos d
JOIN pedidos p ON p.id = d.pedido_id
JOIN productos pr ON pr.id = d.producto_id
JOIN categorias ca ON ca.id = pr.categoria_id
WHERE p.estado <> 'cancelado'
GROUP BY ca.nombre
ORDER BY margen DESC;
```

💡 El margen se calcula con el `costo_unitario` de la línea (el costo al momento de la venta).


### El envío se cuenta una vez por pedido

El costo de envío es **por pedido**, pero un pedido tiene varias líneas. Si se suma pasando por las líneas, se cuenta varias veces:

```sql
SELECT
    (SELECT SUM(costo_envio) FROM pedidos) AS envio_real,
    (SELECT SUM(p.costo_envio)
     FROM pedidos p
     JOIN detalle_pedidos d ON d.pedido_id = p.id) AS envio_sumado_por_linea;
```

Los dos números no coinciden: el segundo es mucho más grande, porque repite el envío de cada pedido una vez por cada producto. Cada dato tiene que guardarse en una tabla que tenga su mismo nivel de detalle: el envío es del pedido y no de la línea, por eso va en `fact_pedidos` y no en `fact_ventas`.

💡 **Observación:** Para responder cada pregunta hay que unir entre 3 y 5 tablas y repetir la fórmula de la venta neta en cada consulta. Esa repetición es lo que el modelo estrella permite evitar: la fórmula se calcula una sola vez y cada pregunta necesita idealmente un solo `JOIN` contra la dimensión.

---

## 2. Qué analizar y cómo modelarlo

Antes de armar las tablas se definió el modelo respondiendo tres cosas: qué se quiere saber, qué se mide y por qué criterios se quiere separar los números.

### Preguntas de negocio

- ¿Cuánto se vende por producto, categoría y proveedor?
- ¿Quiénes son los clientes que más compran?
- ¿Cuánto se vende por provincia y por zona (NEA, NOA, Centro, etc.)?
- ¿Cuánto se vende por canal y por medio de pago? ¿Cuántas cuotas se eligen?
- ¿Cómo evolucionan las ventas por mes, trimestre y día de la semana?
- ¿Cuál es el margen por categoría y por producto?
- ¿Cuál es el ticket promedio y cuál es la tasa de cancelación?
- ¿Cuánto cuesta enviar por zona y cuántos días tarda la entrega por transportista y zona?

### Qué se mide: las tablas de hechos

El evento de negocio principal es la **venta**. Pero el envío, las cuotas y los días de entrega son datos del **pedido**, no de cada producto. Por eso se armaron dos tablas de hechos con distinta granularidad:

|Tabla de hechos| Cada fila representa                                 | Métricas                                                            |
|---------------|------------------------------------------------------|---------------------------------------------------------------------|
|`fact_ventas`  | Una línea de pedido (un producto dentro de un pedido)| cantidad, venta neta, costo total, margen                           |
|`fact_pedidos` | Un pedido                                            | costo de envío, cuotas, días hasta la entrega, unidades, venta neta |


La línea de pedido es el nivel más fino de la base: a partir de ella se puede sumar por pedido, por cliente, por mes, etc. Las fórmulas se calculan una sola vez, al construir la tabla:

- `venta_neta = cantidad × precio_unitario × (1 − descuento)`
- `costo_total = cantidad × costo_unitario`
- `margen = venta_neta − costo_total`

**`fact_ventas`** (origen: `pedidos` + `detalle_pedidos`)

| Campo                                                         | Origen                      |
|---------------------------------------------------------------|-----------------------------|
| pedido_id                                                     | detalle_pedidos.pedido_id   |
| fecha                                                         | pedidos.fecha_pedido        |
| cliente_id, canal_id, medio_pago_id, transportista_id, estado | pedidos                     |
| producto_id                                                   | detalle_pedidos.producto_id |
| cantidad, precio_unitario, costo_unitario, descuento          | detalle_pedidos             |
| venta_neta, costo_total, margen                               | calculados                  |

**`fact_pedidos`** (origen: `pedidos` + el total de `fact_ventas`)

| Campo                                                                           | origen                        |
|---------------------------------------------------------------------------------|-------------------------------|
| pedido_id, fecha, cliente_id, canal_id, medio_pago_id, transportista_id, estado | pedidos                       |
| cuotas, costo_envio                                                             | pedidos                       |
| dias_hasta_entrega                                                              | fecha_entrega − fecha_pedido  |
| unidades, venta_neta                                                            | suma de las líneas del pedido |

### Cómo se separaron los números: las dimensiones

Cada forma de cortar los números en las preguntas anteriores se convierte en una dimensión: el cliente, el producto, el canal, el medio de pago, el transportista y la fecha.

| Dimensión         | Fuente en la base transaccional       | Campos principales                      	       | Responde                  |
|-------------------|------------------------------------|---------------------------------------------------- |---------------------------|
|`dim_cliente`      |clientes + provincias               |cliente, tipo, ciudad, provincia, zona, fecha de alta| Quién compra y desde dónde|
|`dim_producto`     |productos + categorias + proveedores|producto, categoría, proveedor                       | Qué se vende              |
|`dim_canal`        |canales_venta                       |canal                                                | Por dónde se venden   	   |
|`dim_medio_pago`   |medios_pago                         |medio de pago, permite cuotas                        | Cómo se paga 		 	   |
|`dim_transportista`|transportistas                      |transportista                                        | Cómo se envía		 	   |
|`dim_fecha`        |generada                            |fecha, año, trimestre, mes, nombre del mes, día de la semana, fin de semana| Cuándo ocurre		 |

`dim_cliente` y `dim_producto` son las dimensiones que más desnormalizan: en la base transaccional el cliente está separado de su provincia, y el producto de su categoría y su proveedor. En el modelo estrella cada una queda en una sola tabla, y las preguntas anteriores necesitan idealmente un solo `JOIN` contra la dimensión.


### Decisiones tomadas

- **Los pedidos cancelados se mantienen** en las tablas de hechos con su `estado`, para poder calcular la tasa de cancelación global. Las ventas se calculan filtrando `estado <> 'cancelado'`.
- **`dim_fecha` cubre todos los días de 2025 y 2026**, no solo los días con pedidos. Así los días o meses sin ventas también aparecen en los gráficos.
- **Se usan los ids originales** como claves de las dimensiones.
- **Sin claves primarias ni foráneas** en el schema `dw`, la base analítica solo se consulta y los `JOIN` funcionan igual, porque Postgres une las columnas por su valor y no necesita que las claves estén definidas.
- **Nombres en español**, para ser coherentes con la base transaccional.
- **Los empleados no entran al modelo estrella.** podrían entrar si el negocio quisiera medir el desempeño de las ventas asistidas, con una `dim_empleado` que junta al empleado con su jefe (un `SELF JOIN`) y con el `empleado_id` en `fact_ventas`. Se decidió no incluirlos porque, al ser un e-commerce, la mayoría de los pedidos no tienen empleado asignado, y analizar el desempeño individual por empleado no es una prioridad para el negocio.


### Modelo resultante

El modelo estrella resultante en el esquema `dw` se organiza alrededor de dos tablas de hechos (`fact_ventas` y `fact_pedidos`) y seis dimensiones (`dim_producto`, `dim_cliente`, `dim_fecha`, `dim_canal`, `dim_medio_pago` y `dim_transportista`), sin incluir `dim_empleado` por no ser prioritaria para el análisis del e-commerce.

> 💡 **Nota:** al armar el dashboard se agregó a `dw` la vista `vw_dim_fecha_filtro`, que expone las mismas columnas que `dim_fecha`, con el año como texto para que Metabase no lo muestre con separador de miles ("2,025") en el filtro. Es la que usan las consultas para unir por fecha. No cambia las tablas de hechos ni las dimensiones de este análisis. Las decisiones sobre cancelados y sobre el nivel de detalle de cada hecho se mantienen en el dashboard final; los detalles están en [`maquetado.md`](maquetado.md).
  
> ![Modelo estrella (OLAP) de Costanera Digital](diagramas/der-olap.png "Modelo estrella (OLAP)")
