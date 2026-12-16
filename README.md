# Costanera Digital

Solución de datos de punta a punta para un e-commerce ficticio de tecnología y equipamiento de oficina, con foco en el NEA (Corrientes, Chaco, Misiones y Formosa) y envíos a todo el país. Parte de una base transaccional (OLTP) en PostgreSQL, arma un modelo estrella (OLAP) en el schema `dw` y lo muestra en un dashboard de Metabase con cuatro solapas, desplegado en una instancia AWS EC2.

Es el Trabajo Práctico Final del Bootcamp 5.0 Data & Cloud. Este README es el informe técnico del proyecto.

> Todos los datos son sintéticos y los valores monetarios están en pesos argentinos (ARS).

## Índice

1. [Qué incluye](#qué-incluye)
2. [Base de datos transaccional](#base-de-datos-transaccional)
3. [Criterios de desnormalización](#criterios-de-desnormalización)
4. [Criterios del dashboard](#criterios-del-dashboard)
5. [Herramientas, servicios y lenguajes](#herramientas-servicios-y-lenguajes)
6. [Arquitectura](#arquitectura)
7. [Estructura del repositorio](#estructura-del-repositorio)
8. [Cómo levantarlo](#cómo-levantarlo)
9. [Despliegue en AWS EC2](#despliegue-en-aws-ec2)
10. [Buenas prácticas y límites](#buenas-prácticas-y-límites)
11. [Documentación](#documentación)

## Qué incluye

- **Base transaccional (OLTP):** 11 tablas en el schema `public`, con 1.500 pedidos y 3.872 líneas de detalle.
- **Base analítica (OLAP):** schema `dw` con dos tablas de hechos (`fact_ventas` y `fact_pedidos`), seis dimensiones y la vista `vw_dim_fecha_filtro`.
- **Dashboard en Metabase:** 4 solapas, 30 tarjetas y filtros por año, canal de venta, categoría y zona.
- **Entorno:** PostgreSQL, pgAdmin y Metabase con Docker Compose, desplegado en una instancia AWS EC2.

## Base de datos transaccional

Representa la operación de Costanera Digital: quién compra, qué productos se venden, por qué canal y medio de pago, cómo se envía cada pedido y en qué estado está. Tiene 400 clientes, 1.500 pedidos y 3.872 líneas de detalle, todos datos sintéticos generados para el proyecto.

| Tabla | Contenido |
|---|---|
| `clientes` | Clientes (persona o empresa), con su provincia y ciudad |
| `provincias` | Las 24 jurisdicciones de Argentina, con su zona logística (NEA, NOA, Cuyo, Centro, Patagonia y AMBA) y su costo de envío base |
| `productos` | Productos, con costo, precio de lista y stock |
| `categorias` | Categorías de los productos |
| `proveedores` | Proveedores de cada producto |
| `pedidos` | Pedidos: cliente, canal, medio de pago, transportista, empleado que lo atendió, fechas, estado, cuotas y costo de envío |
| `detalle_pedidos` | Líneas de cada pedido: producto, cantidad, precio, costo y descuento |
| `canales_venta` | Canales de venta |
| `medios_pago` | Medios de pago y si permiten cuotas |
| `transportistas` | Empresas de transporte |
| `empleados` | Equipo de la empresa, con su cargo y su jefe (otra fila de la misma tabla) |

**Relación N:N:** un pedido tiene muchos productos y un producto aparece en muchos pedidos. Se resuelve con `detalle_pedidos`, cuya clave primaria es `(pedido_id, producto_id)`.

**Coherencia de los datos:** el esquema fuerza las reglas del negocio con restricciones: el precio de lista y el precio de venta son mayores al costo, el descuento va de 0 % a 30 %, las cuotas van de 1 a 12, las fechas respetan el orden pedido, pago, envío y entrega, y el estado del pedido es consistente con las fechas cargadas (un pedido entregado tiene fecha de pago, envío y entrega; uno cancelado no tiene envío ni entrega).

Los diagramas entidad-relación están en [`docs/diagramas/der-oltp.png`](docs/diagramas/der-oltp.png) y [`docs/diagramas/der-olap.png`](docs/diagramas/der-olap.png).

## Criterios de desnormalización

Se definió primero qué se quiere saber (ventas por producto, categoría, cliente, provincia, zona, canal y medio de pago; evolución mensual; margen; costo y demora de envío) y a partir de eso se armó un modelo estrella en el schema `dw`, con `CREATE TABLE ... AS SELECT` desde `public`, para no mezclarlo con el modelo transaccional.

| Objeto | Tipo | Granularidad y contenido |
|---|---|---|
| `fact_ventas` | Hechos | Una fila por línea de pedido. Cantidad, precio, costo, descuento y las métricas `venta_neta`, `costo_total` y `margen` |
| `fact_pedidos` | Hechos | Una fila por pedido. Costo de envío, cuotas, días hasta la entrega, unidades y venta neta del pedido |
| `dim_cliente` | Dimensión | Una fila por cliente, con su provincia y zona (une `clientes` y `provincias`) |
| `dim_producto` | Dimensión | Una fila por producto, con su categoría y proveedor (une `productos`, `categorias` y `proveedores`) |
| `dim_canal`, `dim_medio_pago` y `dim_transportista` | Dimensiones | Una fila por canal, medio de pago y transportista |
| `dim_fecha` | Dimensión | Una fila por día de 2025 y 2026, no solo por los días con pedidos |
| `vw_dim_fecha_filtro` | Vista | Igual a `dim_fecha`, pero con el año como texto, para que Metabase no lo muestre con separador de miles ("2,025") en los filtros |

- **Cálculo único:** las fórmulas se resuelven una sola vez al construir las tablas (`venta_neta = cantidad × precio_unitario × (1 − descuento)` y `margen = venta_neta − costo_total`), y cada dato se guarda en la tabla de su mismo nivel de detalle: el costo de envío es del pedido, por eso vive en `fact_pedidos` y no se repite por cada línea.
- **Cancelados:** se mantienen en las tablas de hechos con su `estado`, para poder medir cancelaciones y efectividad de entrega. Las ventas se calculan con `estado <> 'cancelado'`.
- **Empleados fuera del modelo:** en un e-commerce la mayoría de los pedidos no tiene un empleado asignado y el desempeño individual no es una prioridad del negocio.

La exploración completa y el razonamiento están en [`docs/analisis-denormalizacion.md`](docs/analisis-denormalizacion.md). Los controles de consistencia entre el OLTP y el DW están en `db/olap/02_checks.sql`.

## Criterios del dashboard

El dashboard "Tablero Comercial y Logístico · E-commerce" tiene cuatro solapas que van de lo general a lo particular. Cada tarjeta parte de una pregunta de negocio y consulta solo el schema `dw`, nunca la base transaccional.

| Solapa | Enfoque analítico | Visualizaciones principales |
|---|---|---|
| Resumen Ejecutivo | ¿Cómo va el negocio? Ventas, pedidos, ticket, margen y clientes recurrentes | Números, área mensual, anillo por canal, barras de clientes y provincias |
| Logística y NEA | ¿Dónde y cómo se entrega? Peso del NEA, costo y días de entrega | Números, barras por zona, combinado de costo y días, tabla dinámica por transportista |
| Productos y Categorías | ¿Qué productos y categorías rinden? Volumen, categoría líder y rentabilidad | Números, barras de productos y categorías, burbujas de rentabilidad |
| Operaciones y Pagos | ¿Cómo se paga y se cumple? Cuotas, cancelaciones y entregas | Números, combinado de pedidos y ticket, anillo y tabla por medio de pago |

- **Selección de gráficos:** número para los KPI, barras horizontales para rankings, anillos solo para partes de un total con pocas categorías, combinado cuando hay dos medidas con distinta escala, burbujas para cruzar tres variables y tablas para el detalle exacto.
- **Reglas de filtrado:** los filtros de año, canal, categoría y zona actualizan las tarjetas a la vez, y una tarjeta no se conecta al filtro del campo por el que ya agrupa. Los cancelados no cuentan en ventas, pedidos ni logística, salvo en las ventas canceladas y la tasa de entrega.

El diccionario de las 30 tarjetas, con sus filtros y fórmulas, está en [`docs/maquetado.md`](docs/maquetado.md), y las consultas en [`metabase/questions/`](metabase/questions/).

## Herramientas, servicios y lenguajes

| Herramienta | Para qué se usó |
|---|---|
| PostgreSQL 16 | Base transaccional (`public`), base analítica (`dw`) y base de aplicación de Metabase |
| SQL | Esquema, carga de datos, modelo estrella, controles y consultas del dashboard |
| pgAdmin | Administrar la base y explorar los datos |
| Metabase | Consultas, gráficos, filtros y dashboard |
| Docker y Docker Compose | Levantar PostgreSQL, pgAdmin y Metabase como contenedores |
| Git y GitHub | Versionar el proyecto y clonarlo en el servidor |
| AWS EC2 (Linux) | Servidor en la nube donde corre la solución |
| AWS Security Group | Abrir los puertos de acceso a pgAdmin y Metabase |
| Markdown y Mermaid | Documentación y diagrama de arquitectura |

**Lenguajes y formatos:** SQL (dialecto de PostgreSQL), YAML (`docker-compose.yml`), Bash (instalación y ejecución de scripts en la instancia) y Markdown.

## Arquitectura

```mermaid
flowchart LR
    PC["PC de la alumna<br/>scripts SQL y documentación"] -- "git push" --> GH["GitHub<br/>repositorio"]
    GH -- "git clone" --> REPO

    subgraph AWS["AWS"]
        subgraph SG["Security Group: SSH, pgAdmin y Metabase"]
            subgraph EC2["Instancia EC2 (Linux)"]
                REPO["Repositorio clonado<br/>scripts SQL, docker-compose y .env"]
                subgraph DOCKER["Docker Compose"]
                    PG[("postgres-db<br/>OLTP public, DW dw<br/>y base metabase")]
                    PGA["pg_admin"]
                    MB["metabase-app"]
                end
            end
        end
    end

    REPO -- "psql: crea y puebla OLTP y DW" --> PG
    PGA -- "administra" --> PG
    MB -- "lee solo el schema dw" --> PG
    USER(["Usuarios"]) -- "HTTP, puerto de Metabase" --> MB
    USER -. "HTTP, puerto de pgAdmin" .-> PGA
```

## Estructura del repositorio

```
.
├── docker-compose.yml          # PostgreSQL + pgAdmin + Metabase
├── .env.sample                 # variables de entorno (copiar a .env)
├── db/
│   ├── init/                   # crea la base "metabase" la primera vez que arranca Postgres
│   ├── oltp/                   # 01_schema, 02_seed_catalogos, 03_datos_transaccionales
│   └── olap/                   # 01_dw (modelo estrella y vista) y 02_checks (controles)
├── metabase/questions/         # consultas del dashboard, un archivo por solapa
├── docs/
│   ├── alcance-mvp.md          # qué incluye el proyecto
│   ├── analisis-denormalizacion.md # exploración OLTP y criterios del DW
│   ├── maquetado.md            # tarjetas, filtros y reglas del dashboard
│   └── diagramas/              # DER del OLTP y del modelo estrella
└── scripts/
```

## Cómo levantarlo

Requisitos: Git, Docker y Docker Compose.

**1. Clonar y configurar el entorno**

```bash
git clone https://github.com/Rios-Brisa/ecommerce-costanera-digital.git
cd ecommerce-costanera-digital
cp .env.sample .env
```

Editar `.env` y cambiar **todas** las contraseñas por valores seguros. Usar solo caracteres alfanuméricos, porque PostgreSQL no siempre procesa bien los símbolos. El archivo `.env` está en `.gitignore` y nunca se sube al repositorio.

**2. Levantar los servicios**

```bash
docker compose up -d
docker compose ps
```

| Servicio | Contenedor | Puerto (variable en `.env`) |
|---|---|---|
| PostgreSQL | `costanera_postgres` | cerrado al exterior |
| pgAdmin | `costanera_pgadmin` | `PGADMIN_PORT` |
| Metabase | `costanera_metabase` | `METABASE_PORT` |

El puerto de PostgreSQL queda cerrado: se entra con pgAdmin, usando `postgres-db` como host y el usuario y la contraseña del `.env`.

**3. Crear la base transaccional y el modelo estrella**

El directorio `db/` está montado dentro del contenedor de PostgreSQL en `/db`. Los scripts se corren de a uno y en este orden. Antes de pasar al siguiente, conviene revisar que el anterior terminó sin errores.

Base transaccional (schema `public`):

```bash
docker compose exec postgres-db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /db/oltp/01_schema.sql'
```

```bash
docker compose exec postgres-db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /db/oltp/02_seed_catalogos.sql'
```

```bash
docker compose exec postgres-db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /db/oltp/03_datos_transaccionales.sql'
```

Modelo estrella (schema `dw`, incluye la vista `vw_dim_fecha_filtro`):

```bash
docker compose exec postgres-db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /db/olap/01_dw.sql'
```

Controles de consistencia entre el OLTP y el DW:

```bash
docker compose exec postgres-db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /db/olap/02_checks.sql'
```

En los controles, las diferencias tienen que dar 0 (o unos pocos centavos por redondeo).

**4. Conectar Metabase**

Abrir Metabase en el puerto configurado, crear el usuario administrador y agregar la base de datos con estos valores:

| Campo | Valor |
|---|---|
| Host | `postgres-db` |
| Puerto | `5432` |
| Base de datos | `costanera_digital` |
| Usuario y contraseña | los del `.env` |
| Schemas | solo `dw` |

Las consultas de `metabase/questions/` son las preguntas nativas del dashboard. Sus variables son Field Filters asociados a los campos de `dw` (año, canal, categoría y zona); el año se toma de `vw_dim_fecha_filtro`. La disposición de las tarjetas queda guardada en la base de aplicación de Metabase (base `metabase`), no en el repositorio.

## Despliegue en AWS EC2

El proyecto se construyó directamente en la instancia EC2:

1. Crear una instancia EC2 con Linux (Amazon Linux 2023) de 2 GB de RAM como mínimo, que es lo que necesita Metabase, con IP pública habilitada.
2. Instalar Git y Docker (con Docker Compose) en la instancia.
3. Clonar el repositorio en la instancia, crear el `.env` con contraseñas seguras y levantar los servicios con `docker compose up -d`.
4. En el Security Group, abrir los puertos de pgAdmin y Metabase (los definidos en `PGADMIN_PORT` y `METABASE_PORT`), además del 22 para SSH.
5. Desde una terminal de la instancia, ejecutar uno a uno los scripts SQL del repositorio (paso 3 de "Cómo levantarlo") para crear y poblar la base transaccional y el Data Warehouse.
6. Desde el navegador, entrar a Metabase con `http://` y la IP pública de la instancia (no hay SSL/TLS configurado), conectar la base analítica y modelar allí mismo las preguntas y las cuatro solapas del dashboard.
7. Guardar en `metabase/questions/` las consultas SQL finales y subirlas al repositorio, para que el código quede sincronizado con el dashboard.

Sin una Elastic IP, la IP pública cambia cada vez que se reinicia la instancia.

> **Seguridad:** los servicios quedan expuestos a internet, por eso las contraseñas del `.env` tienen que ser propias y seguras.

## Buenas prácticas y límites

El dashboard no se versiona como archivo: vive en la base de aplicación de Metabase, en la instancia. Por practicidad, los datos transaccionales se versionan en el repositorio (`db/oltp/03_datos_transaccionales.sql`). En un proyecto real no se haría así: Git es para código fuente y los datos se guardarían fuera, por ejemplo en AWS S3 con `pg_dump` y `pg_restore`. El alcance completo, con lo que queda fuera del proyecto, está en [`docs/alcance-mvp.md`](docs/alcance-mvp.md).

## Documentación

- [`docs/alcance-mvp.md`](docs/alcance-mvp.md): qué se quiere resolver y qué incluye el proyecto.
- [`docs/analisis-denormalizacion.md`](docs/analisis-denormalizacion.md): exploración de la base transaccional y criterios del modelo estrella.
- [`docs/maquetado.md`](docs/maquetado.md): las cuatro solapas, sus tarjetas, filtros y reglas de cálculo.
