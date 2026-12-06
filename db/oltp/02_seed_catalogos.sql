-- Costanera Digital: datos de catalogo (todo inventado)
-- Orden: primero las tablas que no dependen de otras, productos al final

INSERT INTO categorias (nombre) VALUES
    ('Notebooks y PC'),
    ('Monitores'),
    ('Impresión'),
    ('Periféricos'),
    ('Almacenamiento'),
    ('Redes y conectividad'),
    ('Mobiliario de oficina'),
    ('Accesorios');

INSERT INTO proveedores (nombre, ciudad) VALUES
    ('TecnoMayorista SA', 'Buenos Aires'),
    ('Distribuidora Andes', 'Mendoza'),
    ('Sur Informática', 'Bahía Blanca'),
    ('ImportTec', 'Buenos Aires'),
    ('Litoral Componentes', 'Rosario'),
    ('Redes del Plata', 'Buenos Aires'),
    ('OfiPlus', 'Córdoba'),
    ('NEA Insumos', 'Resistencia');

INSERT INTO provincias (nombre, zona, costo_envio_base) VALUES
    ('Corrientes', 'NEA', 3500),
    ('Chaco', 'NEA', 4500),
    ('Misiones', 'NEA', 4800),
    ('Formosa', 'NEA', 5200),
    ('CABA', 'AMBA', 7200),
    ('Buenos Aires', 'Centro', 7800),
    ('Santa Fe', 'Centro', 6500),
    ('Entre Ríos', 'Centro', 6200),
    ('Córdoba', 'Centro', 7500),
    ('La Pampa', 'Centro', 9000),
    ('Santiago del Estero', 'NOA', 6800),
    ('Tucumán', 'NOA', 8200),
    ('Salta', 'NOA', 9000),
    ('Jujuy', 'NOA', 9500),
    ('Catamarca', 'NOA', 8800),
    ('La Rioja', 'NOA', 9200),
    ('Mendoza', 'Cuyo', 9800),
    ('San Juan', 'Cuyo', 10000),
    ('San Luis', 'Cuyo', 9500),
    ('Neuquén', 'Patagonia', 11500),
    ('Río Negro', 'Patagonia', 11000),
    ('Chubut', 'Patagonia', 12500),
    ('Santa Cruz', 'Patagonia', 13500),
    ('Tierra del Fuego', 'Patagonia', 14500);

INSERT INTO canales_venta (nombre) VALUES
    ('Sitio web'),
    ('App móvil'),
    ('WhatsApp'),
    ('Marketplace');

INSERT INTO medios_pago (nombre, permite_cuotas) VALUES
    ('Tarjeta de crédito', TRUE),
    ('Tarjeta de débito', FALSE),
    ('Transferencia bancaria', FALSE),
    ('Billetera virtual', FALSE),
    ('Efectivo en punto de pago', FALSE);

INSERT INTO transportistas (nombre) VALUES
    ('Litoral Express'),
    ('TransPampa'),
    ('Andina Cargas'),
    ('Envíos del Norte');

-- empleados: primero el gerente general (sin jefe) y despues los que dependen de el.
INSERT INTO empleados (nombre, cargo, ciudad, fecha_ingreso, jefe_id) VALUES
    ('Marcela Benítez', 'Gerente general', 'Corrientes', DATE '2022-03-01', NULL);

INSERT INTO empleados (nombre, cargo, ciudad, fecha_ingreso, jefe_id)
SELECT v.nombre, v.cargo, v.ciudad, v.fecha_ingreso, j.id
FROM (VALUES
    ('Gustavo Ríos', 'Gerente comercial', 'Corrientes', DATE '2022-06-15', 'Marcela Benítez'),
    ('Silvana Acosta', 'Coordinador de logística', 'Resistencia', DATE '2023-02-01', 'Marcela Benítez')
) AS v(nombre, cargo, ciudad, fecha_ingreso, jefe)
JOIN empleados j ON j.nombre = v.jefe;

INSERT INTO empleados (nombre, cargo, ciudad, fecha_ingreso, jefe_id)
SELECT v.nombre, v.cargo, v.ciudad, v.fecha_ingreso, j.id
FROM (VALUES
    ('Ramiro Duarte', 'Ejecutivo de ventas', 'Corrientes', DATE '2023-05-10', 'Gustavo Ríos'),
    ('Carolina Medina', 'Ejecutivo de ventas', 'Resistencia', DATE '2023-09-04', 'Gustavo Ríos'),
    ('Federico Sosa', 'Ejecutivo de ventas', 'Posadas', DATE '2024-03-18', 'Gustavo Ríos'),
    ('Julieta Villalba', 'Ejecutivo de ventas', 'Corrientes', DATE '2024-08-26', 'Gustavo Ríos'),
    ('Matías Giménez', 'Ejecutivo de ventas', 'Formosa', DATE '2025-04-07', 'Gustavo Ríos'),
    ('Daniela Peralta', 'Ejecutivo de ventas', 'Posadas', DATE '2026-02-16', 'Gustavo Ríos'),
    ('Lucas Herrera', 'Atención al cliente', 'Corrientes', DATE '2024-01-15', 'Gustavo Ríos'),
    ('Agustina Torres', 'Atención al cliente', 'Resistencia', DATE '2025-01-20', 'Gustavo Ríos'),
    ('Nicolás Flores', 'Atención al cliente', 'Corrientes', DATE '2025-10-06', 'Gustavo Ríos')
) AS v(nombre, cargo, ciudad, fecha_ingreso, jefe)
JOIN empleados j ON j.nombre = v.jefe;

-- Productos: datos ficticios creados para el proyecto, con marcas y precios de referencia
-- en pesos (diciembre 2026) calibrados según valores publicados en tiendas argentinas.
-- Cargo el precio de lista y un margen por producto; el costo se calcula como
-- precio / margen (redondeado a centenas). El margen es siempre mayor a 1 para que
-- el precio quede por encima del costo.
-- Uso los nombres de categoría y proveedor para resolver sus IDs mediante JOIN.

INSERT INTO productos (nombre, categoria_id, proveedor_id, costo, precio_lista, stock)
SELECT v.nombre, c.id, p.id, ROUND(v.precio / v.margen, -2), v.precio, v.stock
FROM (VALUES
    -- Notebooks y PC
    ('Notebook Lenovo V15 G4 Ryzen 3 7320U 8GB 256GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1290000, 1.18, 18),
    ('Notebook Lenovo V15 G4 Ryzen 3 7320U 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1560000, 1.18, 21),
    ('Notebook Lenovo V15 G4 Ryzen 5 7520U 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1720000, 1.18, 18),
    ('Notebook HP 15-fd0331la Core 3 8GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1410000, 1.19, 18),
    ('Notebook HP 15-fc0372la Ryzen 7 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1780000, 1.19, 20),
    ('Notebook Lenovo IdeaPad Slim 3 15.3" Core i5 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1555000, 1.20, 22),
    ('Notebook Lenovo IdeaPad Slim 3 15.3" Core i7 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1815000, 1.20, 10),
    ('Notebook Acer Aspire Go 15 Ryzen 7 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1690000, 1.20, 9),
    ('Notebook ASUS Vivobook 15 Core i5 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1650000, 1.20, 20),
    ('Notebook Dell Inspiron 15 Core i5 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1780000, 1.19, 19),
    ('Notebook HP 15-fd2351la Core Ultra 5 8GB 512GB táctil', 'Notebooks y PC', 'TecnoMayorista SA', 1750000, 1.20, 9),
    ('Notebook Lenovo IdeaPad 5 2 en 1 14" Ryzen 7 16GB 1TB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 2500000, 1.18, 7),
    ('Notebook Gamer Lenovo LOQ 15 Core i5 16GB 512GB RTX 3050', 'Notebooks y PC', 'TecnoMayorista SA', 2616000, 1.18, 18),
    ('Notebook Gamer ASUS TUF F15 Core i5 16GB 512GB RTX 2050', 'Notebooks y PC', 'TecnoMayorista SA', 2750000, 1.18, 13),
    ('Notebook Gamer Lenovo LOQ 15 Core i5 16GB 1TB RTX 5050', 'Notebooks y PC', 'TecnoMayorista SA', 3350000, 1.17, 8),
    ('Notebook Gamer Lenovo Legion 5 15.6" Core i5 8GB 512GB', 'Notebooks y PC', 'TecnoMayorista SA', 4000000, 1.17, 6),
    ('PC Lenovo ThinkCentre Neo 50s Core i5 8GB 256GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1350000, 1.22, 21),
    ('PC HP ProDesk 400 G9 SFF Core i5 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 1880000, 1.21, 5),
    ('PC Dell OptiPlex Micro Core i5 16GB 512GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 2100000, 1.21, 16),
    ('PC armada Ryzen 5 5600G 16GB 500GB SSD', 'Notebooks y PC', 'TecnoMayorista SA', 980000, 1.25, 18),
    ('All in One Lenovo IdeaCentre 3 24" Ryzen 5 8GB 512GB', 'Notebooks y PC', 'TecnoMayorista SA', 1750000, 1.20, 9),
    ('All in One HP 24 Core i5 16GB 512GB', 'Notebooks y PC', 'TecnoMayorista SA', 2300000, 1.19, 4),
    ('Mini PC Beelink Mini S12 N95 16GB 500GB', 'Notebooks y PC', 'TecnoMayorista SA', 420000, 1.25, 45),
    ('Mini PC Lenovo ThinkCentre M70q Core i5 16GB 512GB', 'Notebooks y PC', 'TecnoMayorista SA', 1950000, 1.20, 6),
    -- Monitores
    ('Monitor AOC 22" Full HD 22B2H', 'Monitores', 'Distribuidora Andes', 160000, 1.25, 15),
    ('Monitor Philips 22" Full HD 221V8', 'Monitores', 'Distribuidora Andes', 170000, 1.25, 14),
    ('Monitor ASUS VA24EHF 24" Full HD IPS 100Hz', 'Monitores', 'Distribuidora Andes', 215000, 1.24, 24),
    ('Monitor Samsung Essential S3 24" Full HD IPS 100Hz', 'Monitores', 'Distribuidora Andes', 225000, 1.24, 27),
    ('Monitor LG UltraGear 24GS60F 24" Full HD 180Hz', 'Monitores', 'Distribuidora Andes', 260000, 1.24, 50),
    ('Monitor Samsung 27" Full HD IPS 100Hz', 'Monitores', 'Distribuidora Andes', 285000, 1.24, 13),
    ('Monitor LG 27MS550 27" Full HD IPS', 'Monitores', 'Distribuidora Andes', 290000, 1.24, 41),
    ('Monitor LG UltraGear 27GS60F 27" Full HD 180Hz', 'Monitores', 'Distribuidora Andes', 310000, 1.24, 32),
    ('Monitor LG 29WQ500 29" Ultrawide Full HD', 'Monitores', 'Distribuidora Andes', 360000, 1.23, 40),
    ('Monitor Samsung 27" WQHD IPS 75Hz', 'Monitores', 'Distribuidora Andes', 395000, 1.23, 49),
    ('Monitor Samsung Odyssey G3 27" Full HD 165Hz', 'Monitores', 'Distribuidora Andes', 420000, 1.23, 24),
    ('Monitor LG 27UP550 27" 4K IPS', 'Monitores', 'Distribuidora Andes', 560000, 1.22, 20),
    ('Monitor Samsung ViewFinity S7 32" 4K', 'Monitores', 'Distribuidora Andes', 640000, 1.22, 11),
    ('Monitor LG 34WP60C 34" Ultrawide QHD curvo', 'Monitores', 'Distribuidora Andes', 640000, 1.22, 13),
    -- Impresión
    ('Impresora Epson EcoTank L3210 multifunción', 'Impresión', 'Sur Informática', 430000, 1.25, 43),
    ('Impresora Epson EcoTank L3250 multifunción WiFi', 'Impresión', 'Sur Informática', 518000, 1.25, 4),
    ('Impresora Epson EcoTank L5290 multifunción WiFi con alimentador', 'Impresión', 'Sur Informática', 720000, 1.24, 6),
    ('Impresora Epson EcoTank L6270 multifunción dúplex', 'Impresión', 'Sur Informática', 880000, 1.24, 18),
    ('Impresora Epson EcoTank M1120 monocromática', 'Impresión', 'Sur Informática', 430000, 1.25, 29),
    ('Impresora Epson EcoTank M2120 multifunción monocromática', 'Impresión', 'Sur Informática', 560000, 1.25, 17),
    ('Impresora HP Smart Tank 580 multifunción WiFi', 'Impresión', 'Sur Informática', 560000, 1.25, 21),
    ('Impresora Canon PIXMA G3110 multifunción', 'Impresión', 'Sur Informática', 410000, 1.26, 17),
    ('Impresora HP LaserJet M111w monocromática WiFi', 'Impresión', 'Sur Informática', 330000, 1.26, 28),
    ('Impresora Brother HL-L2370DN láser monocromática', 'Impresión', 'Sur Informática', 420000, 1.26, 32),
    ('Impresora HP LaserJet Pro MFP M234dw', 'Impresión', 'Sur Informática', 680000, 1.25, 11),
    ('Impresora Brother DCP-L2550DW multifunción láser', 'Impresión', 'Sur Informática', 620000, 1.25, 20),
    ('Impresora Brother HL-L3270CDW láser color WiFi', 'Impresión', 'Sur Informática', 780000, 1.25, 13),
    ('Scanner portátil Epson WorkForce ES-50', 'Impresión', 'Sur Informática', 330000, 1.27, 13),
    ('Impresora térmica de etiquetas Zebra ZD220', 'Impresión', 'Sur Informática', 480000, 1.28, 16),
    ('Impresora de tickets térmica 80mm Xprinter XP-N160II', 'Impresión', 'Sur Informática', 190000, 1.32, 48),
    ('Tóner HP 105A negro original', 'Impresión', 'Sur Informática', 95000, 1.35, 43),
    ('Tóner Brother TN-2370 negro original', 'Impresión', 'Sur Informática', 98000, 1.35, 81),
    ('Botella de tinta Epson 544 negro', 'Impresión', 'Sur Informática', 24000, 1.50, 93),
    ('Pack de tintas Epson 544 x4 colores', 'Impresión', 'Sur Informática', 78000, 1.45, 67),
    ('Resma de papel Autor A4 75g 500 hojas', 'Impresión', 'Sur Informática', 9800, 1.40, 248),
    ('Caja de papel Autor A4 x10 resmas', 'Impresión', 'Sur Informática', 92000, 1.30, 38),
    -- Periféricos
    ('Mouse Logitech M170 inalámbrico', 'Periféricos', 'ImportTec', 19500, 1.30, 82),
    ('Mouse Logitech M185 inalámbrico', 'Periféricos', 'ImportTec', 22000, 1.30, 188),
    ('Mouse Logitech M650 inalámbrico', 'Periféricos', 'ImportTec', 62000, 1.30, 30),
    ('Mouse Logitech MX Master 3S', 'Periféricos', 'ImportTec', 235000, 1.25, 25),
    ('Mouse Logitech Lift vertical ergonómico', 'Periféricos', 'ImportTec', 130000, 1.28, 56),
    ('Mouse Logitech G203 gamer', 'Periféricos', 'ImportTec', 38000, 1.32, 198),
    ('Mouse Logitech G502 Hero gamer', 'Periféricos', 'ImportTec', 82000, 1.30, 36),
    ('Teclado Logitech K120 USB', 'Periféricos', 'ImportTec', 21000, 1.32, 140),
    ('Teclado Logitech K380 Bluetooth', 'Periféricos', 'ImportTec', 68000, 1.30, 78),
    ('Combo teclado y mouse Logitech MK270 inalámbrico', 'Periféricos', 'ImportTec', 52000, 1.30, 80),
    ('Teclado Logitech MX Keys', 'Periféricos', 'ImportTec', 190000, 1.26, 38),
    ('Teclado mecánico Redragon Kumara K552', 'Periféricos', 'ImportTec', 62000, 1.35, 39),
    ('Teclado mecánico Redragon Fizz K617 60%', 'Periféricos', 'ImportTec', 58000, 1.35, 55),
    ('Auriculares Logitech H111 estéreo', 'Periféricos', 'ImportTec', 28000, 1.35, 179),
    ('Auriculares Logitech H390 USB', 'Periféricos', 'ImportTec', 80000, 1.30, 64),
    ('Auriculares HyperX Cloud Stinger', 'Periféricos', 'ImportTec', 98000, 1.30, 73),
    ('Webcam Logitech C270 HD', 'Periféricos', 'ImportTec', 62000, 1.30, 41),
    ('Webcam Logitech C920 HD Pro', 'Periféricos', 'ImportTec', 135000, 1.27, 69),
    ('Webcam Logitech Brio 4K', 'Periféricos', 'ImportTec', 360000, 1.25, 33),
    ('Parlantes Genius SP-HF180 USB', 'Periféricos', 'ImportTec', 26000, 1.38, 81),
    ('Parlantes Logitech Z313 2.1', 'Periféricos', 'ImportTec', 85000, 1.30, 82),
    ('Micrófono USB Fifine K669B', 'Periféricos', 'ImportTec', 52000, 1.38, 45),
    ('Pad mouse Redragon P016 XL', 'Periféricos', 'ImportTec', 14500, 1.55, 97),
    -- Almacenamiento
    ('SSD Kingston A400 480GB SATA', 'Almacenamiento', 'Litoral Componentes', 95000, 1.22, 61),
    ('SSD Kingston A400 960GB SATA', 'Almacenamiento', 'Litoral Componentes', 170000, 1.22, 18),
    ('SSD Kingston NV3 500GB NVMe', 'Almacenamiento', 'Litoral Componentes', 211000, 1.20, 12),
    ('SSD Kingston NV3 1TB NVMe', 'Almacenamiento', 'Litoral Componentes', 339000, 1.20, 15),
    ('SSD Kingston NV3 2TB NVMe', 'Almacenamiento', 'Litoral Componentes', 640000, 1.19, 18),
    ('SSD WD Blue SN580 1TB NVMe', 'Almacenamiento', 'Litoral Componentes', 360000, 1.20, 43),
    ('Disco rígido Seagate Barracuda 1TB 7200rpm', 'Almacenamiento', 'Litoral Componentes', 95000, 1.25, 52),
    ('Disco rígido WD Blue 2TB 7200rpm', 'Almacenamiento', 'Litoral Componentes', 140000, 1.24, 54),
    ('Disco externo Seagate Expansion 1TB', 'Almacenamiento', 'Litoral Componentes', 135000, 1.25, 87),
    ('Disco externo WD Elements 2TB', 'Almacenamiento', 'Litoral Componentes', 185000, 1.24, 44),
    ('Disco externo Seagate One Touch 4TB', 'Almacenamiento', 'Litoral Componentes', 310000, 1.22, 24),
    ('SSD externo Samsung T7 500GB', 'Almacenamiento', 'Litoral Componentes', 260000, 1.22, 20),
    ('SSD externo SanDisk Extreme Portable 1TB', 'Almacenamiento', 'Litoral Componentes', 420000, 1.20, 38),
    ('Pendrive Kingston DataTraveler Exodia 32GB', 'Almacenamiento', 'Litoral Componentes', 8500, 1.50, 314),
    ('Pendrive SanDisk Ultra Flair 64GB', 'Almacenamiento', 'Litoral Componentes', 14500, 1.45, 129),
    ('Pendrive Kingston DataTraveler 128GB', 'Almacenamiento', 'Litoral Componentes', 22000, 1.42, 94),
    ('Pendrive SanDisk Ultra Dual Drive USB-C 256GB', 'Almacenamiento', 'Litoral Componentes', 48000, 1.35, 80),
    ('Tarjeta microSD SanDisk Ultra 64GB', 'Almacenamiento', 'Litoral Componentes', 14000, 1.45, 133),
    ('Tarjeta microSD SanDisk Ultra 128GB', 'Almacenamiento', 'Litoral Componentes', 22000, 1.42, 107),
    ('Tarjeta microSD Kingston Canvas Select 256GB', 'Almacenamiento', 'Litoral Componentes', 40000, 1.38, 30),
    ('Lector de tarjetas Ugreen USB 3.0', 'Almacenamiento', 'Litoral Componentes', 14000, 1.55, 114),
    ('Gabinete Ugreen 2.5" USB 3.0 para disco', 'Almacenamiento', 'Litoral Componentes', 22000, 1.50, 190),
    -- Redes y conectividad
    ('Router TP-Link TL-WR840N 300Mbps', 'Redes y conectividad', 'Redes del Plata', 24000, 1.38, 182),
    ('Router TP-Link Archer C6 AC1200', 'Redes y conectividad', 'Redes del Plata', 62000, 1.34, 68),
    ('Router TP-Link Archer AX23 WiFi 6 AX1800', 'Redes y conectividad', 'Redes del Plata', 98000, 1.32, 32),
    ('Router TP-Link Archer AX55 WiFi 6 AX3000', 'Redes y conectividad', 'Redes del Plata', 165000, 1.30, 25),
    ('Sistema mesh TP-Link Deco M4 pack x2', 'Redes y conectividad', 'Redes del Plata', 190000, 1.28, 23),
    ('Switch TP-Link TL-SG105 5 puertos Gigabit', 'Redes y conectividad', 'Redes del Plata', 28000, 1.38, 130),
    ('Switch TP-Link TL-SG108 8 puertos Gigabit', 'Redes y conectividad', 'Redes del Plata', 42000, 1.36, 42),
    ('Switch TP-Link TL-SG116 16 puertos Gigabit', 'Redes y conectividad', 'Redes del Plata', 98000, 1.32, 35),
    ('Switch PoE TP-Link TL-SG1008P 8 puertos', 'Redes y conectividad', 'Redes del Plata', 140000, 1.30, 48),
    ('Access Point Ubiquiti UniFi U6 Lite', 'Redes y conectividad', 'Redes del Plata', 190000, 1.28, 25),
    ('Access Point TP-Link EAP225 de interior', 'Redes y conectividad', 'Redes del Plata', 125000, 1.30, 86),
    ('Repetidor TP-Link RE200 AC750', 'Redes y conectividad', 'Redes del Plata', 32000, 1.38, 113),
    ('Kit powerline TP-Link TL-PA4010 x2', 'Redes y conectividad', 'Redes del Plata', 62000, 1.34, 31),
    ('Patchcord Cat6 2m', 'Redes y conectividad', 'Redes del Plata', 5500, 1.80, 347),
    ('Patchcord Cat6 10m', 'Redes y conectividad', 'Redes del Plata', 12000, 1.70, 158),
    ('Bobina de cable UTP Cat6 305m', 'Redes y conectividad', 'Redes del Plata', 230000, 1.28, 33),
    ('Adaptador USB WiFi TP-Link Archer T2U AC600', 'Redes y conectividad', 'Redes del Plata', 21600, 1.40, 186),
    ('Adaptador USB a Ethernet TP-Link UE306 Gigabit', 'Redes y conectividad', 'Redes del Plata', 28000, 1.40, 117),
    ('Rack mural 9U 19"', 'Redes y conectividad', 'Redes del Plata', 210000, 1.32, 36),
    ('Patchera 24 puertos Cat6', 'Redes y conectividad', 'Redes del Plata', 62000, 1.40, 39),
    ('Kit de crimpeado de red', 'Redes y conectividad', 'Redes del Plata', 32000, 1.50, 89),
    -- Mobiliario de oficina
    ('Silla operativa básica', 'Mobiliario de oficina', 'OfiPlus', 120000, 1.38, 41),
    ('Silla ergonómica de oficina', 'Mobiliario de oficina', 'OfiPlus', 260000, 1.36, 25),
    ('Silla ergonómica malla respaldo alto', 'Mobiliario de oficina', 'OfiPlus', 380000, 1.34, 49),
    ('Silla gamer', 'Mobiliario de oficina', 'OfiPlus', 290000, 1.35, 27),
    ('Silla gamer reclinable', 'Mobiliario de oficina', 'OfiPlus', 410000, 1.33, 12),
    ('Silla de visita pack x2', 'Mobiliario de oficina', 'OfiPlus', 150000, 1.38, 50),
    ('Escritorio melamina 120cm', 'Mobiliario de oficina', 'OfiPlus', 140000, 1.40, 77),
    ('Escritorio melamina 140cm', 'Mobiliario de oficina', 'OfiPlus', 175000, 1.40, 35),
    ('Escritorio melamina en L', 'Mobiliario de oficina', 'OfiPlus', 260000, 1.38, 41),
    ('Escritorio regulable en altura eléctrico', 'Mobiliario de oficina', 'OfiPlus', 650000, 1.30, 8),
    ('Escritorio gamer', 'Mobiliario de oficina', 'OfiPlus', 330000, 1.36, 49),
    ('Mesa de reunión 180x90', 'Mobiliario de oficina', 'OfiPlus', 380000, 1.35, 42),
    ('Biblioteca modular 5 estantes', 'Mobiliario de oficina', 'OfiPlus', 130000, 1.40, 47),
    ('Estantería metálica 4 estantes', 'Mobiliario de oficina', 'OfiPlus', 95000, 1.40, 79),
    ('Cajonera con ruedas', 'Mobiliario de oficina', 'OfiPlus', 110000, 1.40, 53),
    ('Archivero metálico 4 cajones', 'Mobiliario de oficina', 'OfiPlus', 240000, 1.35, 21),
    ('Perchero de pie', 'Mobiliario de oficina', 'OfiPlus', 48000, 1.50, 69),
    ('Lámpara LED de escritorio', 'Mobiliario de oficina', 'OfiPlus', 28000, 1.55, 196),
    ('Lámpara LED con carga inalámbrica', 'Mobiliario de oficina', 'OfiPlus', 52000, 1.50, 59),
    ('Apoyapiés ergonómico', 'Mobiliario de oficina', 'OfiPlus', 38000, 1.55, 184),
    ('Alfombra para silla', 'Mobiliario de oficina', 'OfiPlus', 45000, 1.50, 61),
    -- Accesorios
    ('Soporte para monitor simple North Bayou NB F80', 'Accesorios', 'NEA Insumos', 38000, 1.50, 172),
    ('Soporte para monitor doble brazo North Bayou NB F160', 'Accesorios', 'NEA Insumos', 72000, 1.45, 54),
    ('Soporte para notebook de aluminio', 'Accesorios', 'NEA Insumos', 26000, 1.55, 100),
    ('Soporte para notebook plegable regulable', 'Accesorios', 'NEA Insumos', 32000, 1.55, 174),
    ('Mochila para notebook Targus 15.6"', 'Accesorios', 'NEA Insumos', 58000, 1.45, 100),
    ('Funda de neoprene para notebook 14"', 'Accesorios', 'NEA Insumos', 22000, 1.60, 105),
    ('Maletín ejecutivo para notebook 15.6"', 'Accesorios', 'NEA Insumos', 82000, 1.45, 79),
    ('Cable HDMI 2.0 2m', 'Accesorios', 'NEA Insumos', 7500, 1.80, 375),
    ('Cable HDMI 2.0 5m', 'Accesorios', 'NEA Insumos', 14000, 1.70, 141),
    ('Cable DisplayPort 1.4 2m', 'Accesorios', 'NEA Insumos', 13000, 1.70, 157),
    ('Cable USB-C a USB-C 1m', 'Accesorios', 'NEA Insumos', 10000, 1.75, 170),
    ('Cable USB-C 100W 2m', 'Accesorios', 'NEA Insumos', 16000, 1.65, 133),
    ('Hub USB-C 7 en 1 Ugreen', 'Accesorios', 'NEA Insumos', 52000, 1.50, 36),
    ('Hub USB 3.0 4 puertos', 'Accesorios', 'NEA Insumos', 21000, 1.60, 93),
    ('Cargador universal para notebook 90W', 'Accesorios', 'NEA Insumos', 45000, 1.50, 43),
    ('Cargador USB-C GaN 65W', 'Accesorios', 'NEA Insumos', 58000, 1.45, 34),
    ('Cargador de pared USB 20W', 'Accesorios', 'NEA Insumos', 17000, 1.65, 145),
    ('Estabilizador de tensión Forza 1000VA', 'Accesorios', 'NEA Insumos', 78000, 1.38, 62),
    ('Estabilizador de tensión Forza 2000VA', 'Accesorios', 'NEA Insumos', 120000, 1.35, 60),
    ('UPS APC Back-UPS 650VA', 'Accesorios', 'NEA Insumos', 150000, 1.36, 37),
    ('UPS APC Back-UPS 1000VA', 'Accesorios', 'NEA Insumos', 240000, 1.33, 28),
    ('Zapatilla con protección 6 tomas', 'Accesorios', 'NEA Insumos', 20000, 1.55, 133),
    ('Zapatilla 8 tomas con USB', 'Accesorios', 'NEA Insumos', 34000, 1.55, 185),
    ('Adaptador HDMI a VGA', 'Accesorios', 'NEA Insumos', 14000, 1.65, 195),
    ('Kit de limpieza para pantallas', 'Accesorios', 'NEA Insumos', 10000, 1.75, 302)
) AS v(nombre, categoria, proveedor, precio, margen, stock)
JOIN categorias c ON c.nombre = v.categoria
JOIN proveedores p ON p.nombre = v.proveedor;
