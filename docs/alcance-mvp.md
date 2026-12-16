# Alcance del MVP: Costanera Digital

> **Objetivo:** construir una solución de análisis de datos a partir de la base transaccional de Costanera Digital. El proyecto parte de un modelo OLTP en PostgreSQL, analiza la información para definir un modelo estrella y prepara los datos para responder preguntas de negocio mediante consultas y un dashboard en Metabase.

> **Referencias:** el análisis previo a la desnormalización está documentado en [`analisis-denormalizacion.md`](analisis-denormalizacion.md). Los diagramas entidad-relación de los modelos OLTP y OLAP están en [`diagramas/der-oltp.png`](diagramas/der-oltp.png) y [`diagramas/der-olap.png`](diagramas/der-olap.png). El detalle de las tarjetas, los filtros y las reglas de cálculo del dashboard está en [`maquetado.md`](maquetado.md) y sus consultas, en [`../metabase/questions/`](../metabase/questions/).

---

## 1. Qué se quiere resolver

Costanera Digital es un e-commerce ficticio de tecnología y equipamiento de oficina, con foco en el NEA (Corrientes, Chaco, Misiones y Formosa) y envíos a todo el país. La información de clientes, productos, pedidos y ventas se encuentra organizada inicialmente en una base de datos transaccional (OLTP).

El objetivo es transformar esos datos en información que permita analizar el rendimiento comercial: cuánto se vende, qué productos y categorías tienen mayor participación, quiénes son los clientes que más compran, cómo se distribuyen las ventas por zona y qué resultados se obtienen según el canal, el medio de pago o el transportista.

Para responder esas preguntas desde la base OLTP hay que relacionar varias tablas y repetir cálculos en las consultas. Por eso se propone construir una base analítica (OLAP) con un modelo estrella, donde las métricas se calculan al preparar los datos y luego se pueden consultar según distintas dimensiones.

## 2. Qué incluye el MVP

El MVP contempla el recorrido desde la base transaccional hasta la visualización de indicadores comerciales.

### 2.1. Base transaccional (OLTP)

- Crear el esquema relacional en PostgreSQL.
- Definir las tablas, claves primarias, claves foráneas y restricciones.
- Incorporar datos de catálogo y datos transaccionales de prueba (sintéticos, generados para el proyecto).
- Mantener los scripts SQL para crear las tablas y cargar los datos.

La base incluye información de clientes, provincias, productos, categorías, proveedores, pedidos, detalle de pedidos, canales de venta, medios de pago, transportistas y empleados.

Tiene una relación N:N entre pedidos y productos, resuelta con la tabla `detalle_pedidos`, y alrededor de 1.500 pedidos con unas 3.800 líneas de detalle.

### 2.2. Exploración y análisis

- Consultar las tablas para conocer la estructura y el contenido de la base.
- Relacionar la información de clientes, productos y pedidos mediante consultas SQL.
- Calcular ventas netas y márgenes, y analizar los resultados por categoría, cliente, provincia y zona.
- Identificar las preguntas de negocio que deberá responder el modelo analítico.
- Revisar el nivel de detalle de cada dato antes de definir las tablas de hechos.

Un punto importante es que el costo de envío corresponde al pedido completo y no a cada producto. Por eso no debe sumarse desde el detalle de pedidos como si fuera un valor de cada línea: se repetiría una vez por cada producto incluido en el pedido.

### 2.3. Data Warehouse (OLAP)

- Definir la granularidad de las tablas de hechos y las dimensiones.
- Construir un modelo dimensional tipo estrella en el schema `dw`.
- Crear `fact_ventas`, con una fila por línea de pedido.
- Crear `fact_pedidos`, con una fila por pedido.
- Crear las dimensiones `dim_cliente`, `dim_producto`, `dim_fecha`, `dim_canal`, `dim_medio_pago` y `dim_transportista`.
- Crear la vista `vw_dim_fecha_filtro`, con las mismas columnas que `dim_fecha` y el año como texto, para que los filtros de Metabase no lo muestren con separador de miles ("2,025"). El modelo físico (`dim_fecha`) queda intacto.
- Calcular las métricas de venta neta, costo total y margen en la tabla de hechos correspondiente.
- Ejecutar controles para comparar cantidades y totales entre la base OLTP y el Data Warehouse.

Se utilizan dos tablas de hechos porque no todos los datos tienen el mismo nivel de detalle. La cantidad, el precio y el margen corresponden a cada línea de pedido; en cambio, el costo de envío, las cuotas y los días hasta la entrega corresponden al pedido.

### 2.4. Consultas analíticas y dashboard

- Preparar consultas SQL sobre el modelo `dw`.
- Responder las preguntas de negocio definidas durante el análisis.
- Conectar Metabase con la base analítica.
- Crear visualizaciones para comparar ventas, márgenes y comportamiento de los pedidos.
- Organizar los indicadores en un dashboard interactivo.

El dashboard tiene 4 solapas (Resumen Ejecutivo, Logística y NEA, Productos y Categorías, y Operaciones y Pagos), 30 tarjetas con consulta (29 escritas en SQL y una tabla dinámica armada con el editor visual de Metabase) y filtros por año, canal de venta, categoría y zona. Todas las consultas usan la misma fórmula de venta neta y consultan solamente el schema `dw`, nunca la base transaccional. Las consultas están en `metabase/questions/`, un archivo por solapa.

Algunas reglas de cálculo quedan explícitas en el dashboard y en [`maquetado.md`](maquetado.md):

- Las ventas, los pedidos y la logística no cuentan los pedidos cancelados. Las ventas canceladas y la tasa de entrega sí los consideran, porque necesitan todos los estados.
- Los datos del pedido (costo de envío, cuotas y días de entrega) se consultan en `fact_pedidos`. Al filtrar por categoría se consideran los pedidos que incluyen al menos un producto de esa categoría, y cada pedido se cuenta una sola vez.
- El filtro de zona no se aplica en la solapa de logística, y cada tarjeta que ya agrupa por un campo no se conecta al filtro de ese mismo campo.

### 2.5. Entorno de ejecución y despliegue

- Utilizar Docker Compose para definir los servicios de PostgreSQL, pgAdmin y Metabase.
- Mantener los scripts SQL del proyecto organizados en el repositorio.
- Guardar en el repositorio las consultas finales del dashboard. La disposición de las tarjetas queda en la base de aplicación de Metabase, en la instancia.
- Crear una instancia AWS EC2 y trabajar directamente sobre ella.
- Instalar las herramientas necesarias en la instancia, entre ellas Git y Docker.
- Clonar el repositorio en la instancia y levantar los servicios mediante Docker Compose.
- Ejecutar los scripts SQL del repositorio para crear y poblar la base transaccional y el Data Warehouse.
- Conectar Metabase, que corre en la instancia, a la base analítica y armar allí las consultas y las cuatro solapas del dashboard.
- Guardar en el repositorio las consultas finales y verificar el acceso a los servicios y al dashboard.

## 3. Qué queda fuera del alcance

El proyecto se concentra en el análisis de datos. Quedan fuera del MVP, y podrían trabajarse a futuro:

- Carga automática de los datos (ETL) y actualización periódica del modelo.
- Una tabla `dim_empleado` en el modelo estrella: los empleados están en la base transaccional, pero no se incluyen en el análisis (ver `analisis-denormalizacion.md`).
- Dominio propio, HTTPS e IP fija (Elastic IP): el acceso en AWS es por la IP pública de la instancia.
- Datos reales: todos los datos son sintéticos.
- Guardar los datos fuera de git (por ejemplo en AWS S3). Por practicidad, los datos transaccionales se versionan en el repositorio, en `db/oltp/03_datos_transaccionales.sql`; en un proyecto real no se haría así.

## 4. Resultado esperado

Al finalizar el MVP se espera contar con:

1. Una base OLTP en PostgreSQL con su esquema y datos de prueba.
2. Scripts SQL para crear las tablas y cargar los datos.
3. Consultas de exploración y un análisis de las necesidades de negocio.
4. Un Data Warehouse en el schema `dw`, organizado mediante un modelo estrella.
5. Controles para verificar la consistencia entre los datos de origen y los datos analíticos.
6. Consultas SQL para responder preguntas de negocio, en `metabase/questions/`.
7. Un dashboard interactivo en Metabase, con 4 solapas y filtros por año, canal, categoría y zona.
8. Una configuración Docker Compose para ejecutar los servicios.
9. El despliegue y la verificación de la solución en AWS EC2.
10. El código y la documentación organizados en un repositorio GitHub, con un README que explica cómo levantar el proyecto.
11. Un informe final con la descripción de la base, los criterios de desnormalización y de armado del dashboard, las herramientas usadas, un diagrama de la solución y los links y credenciales del dashboard.

## 5. Tecnologías utilizadas

| Tecnología | Uso en el proyecto |
|---|---|
| PostgreSQL | Base de datos transaccional y base analítica. |
| SQL | Creación de tablas, carga, transformación, controles y consultas. |
| pgAdmin | Administración y exploración de PostgreSQL. |
| Metabase | Consultas, visualizaciones y dashboard. |
| Docker | Ejecución de los servicios en contenedores. |
| Docker Compose | Definición y coordinación de los servicios. |
| Git y GitHub | Control de versiones y alojamiento del proyecto. |
| AWS EC2 | Entorno previsto para el despliegue final. |
| AWS Security Group | Apertura de los puertos de pgAdmin y Metabase en la instancia. |

## 6. Criterio de aceptación

Se considerará cumplido el MVP cuando se pueda demostrar el recorrido completo de los datos:

**OLTP → exploración y análisis → modelo estrella OLAP → consultas analíticas → dashboard en Metabase → despliegue en AWS EC2.**

Los controles deberán permitir comprobar que los datos del Data Warehouse mantienen consistencia con la base de origen. El dashboard deberá presentar información que permita analizar las ventas y los pedidos de Costanera Digital según las dimensiones definidas en el modelo. Además, el dashboard deberá poder abrirse desde internet, en la IP pública de la instancia EC2, con un usuario de solo lectura, y la entrega deberá incluir el informe con el diagrama de la solución y los links y credenciales de acceso.
