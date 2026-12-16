-- Costanera Digital: esquema transaccional (OLTP)
-- Bloque 1: tablas de catalogo (no dependen de otras tablas, salvo empleados que se apunta a si misma)

CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE proveedores (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    ciudad VARCHAR(80)
);

CREATE TABLE provincias (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL UNIQUE,
    zona VARCHAR(20) NOT NULL
        CHECK (zona IN ('NEA', 'NOA', 'Cuyo', 'Centro', 'Patagonia', 'AMBA')),
    costo_envio_base NUMERIC(10,2) NOT NULL CHECK (costo_envio_base >= 0)
);

CREATE TABLE canales_venta (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE medios_pago (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL UNIQUE,
    permite_cuotas BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE transportistas (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL UNIQUE
);

-- empleados: jefe_id apunta a otro empleado de la misma tabla (el jefe de cada uno)
CREATE TABLE empleados (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    cargo VARCHAR(40) NOT NULL
        CHECK (cargo IN ('Gerente general', 'Gerente comercial', 'Coordinador de logística',
                         'Ejecutivo de ventas', 'Atención al cliente')),
    ciudad VARCHAR(80) NOT NULL,
    fecha_ingreso DATE NOT NULL,
    jefe_id INT REFERENCES empleados(id)
);

-- Bloque 2: productos y clientes (dependen de las tablas de catalogo)

CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    categoria_id INT NOT NULL REFERENCES categorias(id),
    proveedor_id INT NOT NULL REFERENCES proveedores(id),
    costo NUMERIC(12,2) NOT NULL CHECK (costo > 0),
    precio_lista NUMERIC(12,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    CONSTRAINT chk_precio_mayor_costo CHECK (precio_lista > costo)
);

CREATE TABLE clientes (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    tipo VARCHAR(10) NOT NULL CHECK (tipo IN ('persona', 'empresa')),
    email VARCHAR(120) NOT NULL UNIQUE,
    provincia_id INT NOT NULL REFERENCES provincias(id),
    ciudad VARCHAR(80) NOT NULL,
    fecha_alta DATE NOT NULL
);

-- Bloque 3: pedidos y detalle_pedidos

CREATE TABLE pedidos (
    id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL REFERENCES clientes(id),
    canal_id INT NOT NULL REFERENCES canales_venta(id),
    medio_pago_id INT NOT NULL REFERENCES medios_pago(id),
    transportista_id INT NOT NULL REFERENCES transportistas(id),
    empleado_id INT REFERENCES empleados(id),
    fecha_pedido DATE NOT NULL,
    fecha_pago DATE,
    fecha_envio DATE,
    fecha_entrega DATE,
    estado VARCHAR(15) NOT NULL
        CHECK (estado IN ('pendiente', 'pagado', 'enviado', 'entregado', 'cancelado')),
    cuotas INT NOT NULL DEFAULT 1 CHECK (cuotas BETWEEN 1 AND 12),
    costo_envio NUMERIC(10,2) NOT NULL CHECK (costo_envio >= 0),
    CONSTRAINT chk_pago_despues_pedido CHECK (fecha_pago >= fecha_pedido),
    CONSTRAINT chk_envio_despues_pago CHECK (fecha_envio >= fecha_pago),
    CONSTRAINT chk_entrega_despues_envio CHECK (fecha_entrega >= fecha_envio),
    CONSTRAINT chk_estado_fechas CHECK (
        (estado = 'pendiente' AND fecha_pago IS NULL AND fecha_envio IS NULL AND fecha_entrega IS NULL)
        OR (estado = 'pagado' AND fecha_pago IS NOT NULL AND fecha_envio IS NULL AND fecha_entrega IS NULL)
        OR (estado = 'enviado' AND fecha_pago IS NOT NULL AND fecha_envio IS NOT NULL AND fecha_entrega IS NULL)
        OR (estado = 'entregado' AND fecha_pago IS NOT NULL AND fecha_envio IS NOT NULL AND fecha_entrega IS NOT NULL)
        OR (estado = 'cancelado' AND fecha_envio IS NULL AND fecha_entrega IS NULL)
    )
);

-- relacion N:N entre pedidos y productos
CREATE TABLE detalle_pedidos (
    pedido_id INT NOT NULL REFERENCES pedidos(id) ON DELETE CASCADE,
    producto_id INT NOT NULL REFERENCES productos(id),
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario NUMERIC(12,2) NOT NULL CHECK (precio_unitario > 0),
    costo_unitario NUMERIC(12,2) NOT NULL CHECK (costo_unitario > 0),
    descuento NUMERIC(3,2) NOT NULL DEFAULT 0 CHECK (descuento BETWEEN 0 AND 0.30),
    PRIMARY KEY (pedido_id, producto_id),
    CONSTRAINT chk_venta_mayor_costo CHECK (precio_unitario > costo_unitario)
);