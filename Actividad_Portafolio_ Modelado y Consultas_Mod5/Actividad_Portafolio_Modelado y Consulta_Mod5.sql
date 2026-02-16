 --Actividad Modelado ER y Normalización: Consultas Administrativas (paAdmin4) - PostgreSQL
 
 
 --1. Crear las tablas del diagrama ER en lenguaje --DDL --DML
 
 DROP TABLE IF EXISTS usuarios;
 DROP TABLE IF EXISTS producto;      
 DROP TABLE IF EXISTS inventario;
 DROP TABLE IF EXISTS ordenes;
 DROP TABLE IF EXISTS orden_items;
 
 -- Tabla usuarios --
 CREATE TABLE usuarios ( 
 id_usuario SERIAL PRIMARY KEY,
 nombre VARCHAR(100) NOT NULL, 
 e_mail VARCHAR(100) UNIQUE NOT NULL,
 creado_en TIMESTAMP DEFAULT NOW()
 ); 
 
 INSERT INTO usuarios (nombre, e_mail) VALUES
 ('Juan Pérez', 'juan.perez@example.com'),
 ('María Gómez', 'maria.gomez@example.com'),
 ('Carlos Rodríguez', 'carlos.rodriguez@example.com');   
 ('Ana Martínez', 'ana.martinez@example.com');
 ('Luis Fernández', 'luis.fernandez@example.com');
 
 
 -- Tabla 2: productos -- 
 CREATE TABLE producto ( 
 id_producto SERIAL PRIMARY KEY,
 nombre VARCHAR(255) NOT NULL,
 precio NUMERIC(10,2) NOT NULL,
 activo BOOLEAN DEFAULT TRUE
 );
 
 INSERT INTO producto (nombre, precio) VALUES
 ('MacBook Air de 15 pulgadas', 999.90),
 ('iPad Air', 699.90),
 ('iPhone 17 Pro', 899.90),
 ('Watch Ultra 3', 399.90),
 ('AirPods Max', 299.90),
 ('AirPods Pro 3', 159.90),
 ('iMac Chip M4', 1599.90),
 ('Mac Pro', 1299.90),
 ('Mac mini', 599.90),
 ('MacBook Pro', 699.90);
 
 -- Tabla 3: inventario --
 CREATE TABLE inventario ( 
 id_producto SERIAL PRIMARY KEY,
 stock INTEGER CHECK (stock >= 0), 
 FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
 ON DELETE CASCADE
 );
 
 INSERT INTO inventario (id_producto, stock) VALUES
 (1, 10),
 (2, 15),
 (3, 10),
 (4, 15),
 (5, 10),
 (6, 8),
 (7, 15),
 (8, 20),
 (9, 25),
 (10, 20);
 
 
 -- Tabla 4: ordenes --
 CREATE TABLE ordenes (  
 id_orden SERIAL PRIMARY KEY,
 id_usuario INTEGER NOT NULL,
 fecha TIMESTAMP DEFAULT NOW(),
 total NUMERIC(10,2) NOT NULL,
 FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
 ON DELETE CASCADE
 );
 
 INSERT INTO ordenes (id_usuario, total) VALUES
 (1, 1999.80),
 (2, 899.90),
 (3, 1599.90),
 (4, 1299.90),
 (5, 699.90);
 
 -- Tabla 5: orden_items --
 CREATE TABLE orden_items (
 id_item SERIAL PRIMARY KEY,
 id_orden INTEGER NOT NULL,
 id_producto INTEGER NOT NULL,
 cantidad INTEGER NOT NULL CHECK (cantidad > 0),
 precio_unitario NUMERIC(10,2) NOT NULL,
 FOREIGN KEY (id_orden) REFERENCES ordenes(id_orden) ON DELETE CASCADE,
 FOREIGN KEY (id_producto) REFERENCES producto(id_producto) ON DELETE CASCADE
 );

 INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
 (1, 1, 2, 999.90),
 (1, 3, 1, 899.90),
 (2, 4, 1, 399.90),
 (3, 7, 1, 1599.90),
 (4, 8, 1, 1299.90),
 (5, 10, 1, 699.90);
 
 
 --CONSULTAS--
 --1.	Oferta verano: actualizar precio –20% para todos los productos
 UPDATE producto SET precio = ROUND(precio * 0.80, 2);
 
 --2.    Stock crítico (≤ 5 unidades)
 SELECT p.id_producto, p.nombre, i.stock
 FROM inventario i
 JOIN productos p USING (id_producto)
 WHERE i.stock <= 5;
 
 --3.	Simular compra (al menos 3 productos): calcular subtotal, agregar IVA y mostrar total Usa el IVA que indique el docente (por defecto, 19%).
 
 SELECT 
     o.id_orden,
     u.nombre AS cliente,
     SUM(oi.cantidad * oi.precio_unitario) AS subtotal,
     ROUND(SUM(oi.cantidad * oi.precio_unitario) * 0.19, 2) AS iva,
     ROUND(SUM(oi.cantidad * oi.precio_unitario) * 1.19, 2) AS total
 FROM ordenes o
 JOIN usuarios u ON o.id_usuario = u.id_usuario
 JOIN orden_items oi ON o.id_orden = oi.id_orden
 GROUP BY o.id_orden, u.nombre;

-- Consultas administrativas (paAdmin4) - PostgreSQL
-- 1) Resumen de clientes: última compra y total gastado
SELECT
    u.id_usuario,
    u.nombre,
    u.e_mail,
    MAX(o.fecha) AS ultima_compra,
    COALESCE(SUM(o.total), 0) AS total_gastado
FROM usuarios u
LEFT JOIN ordenes o ON u.id_usuario = o.id_usuario
GROUP BY u.id_usuario, u.nombre, u.e_mail
ORDER BY total_gastado DESC;

-- 2) Stock y estado de productos (ordenado por stock ascendente)
SELECT
    p.id_producto,
    p.nombre,
    p.precio,
    COALESCE(i.stock, 0) AS stock,
    p.activo
FROM producto p
LEFT JOIN inventario i ON p.id_producto = i.id_producto
ORDER BY COALESCE(i.stock, 0) ASC;

-- 3) Ventas por producto en un rango de fechas 

SELECT
    p.id_producto,
    p.nombre,
    SUM(oi.cantidad) AS total_vendido,
    ROUND(SUM(oi.cantidad * oi.precio_unitario), 2) AS ingresos
FROM producto p
JOIN orden_items oi ON p.id_producto = oi.id_producto
JOIN ordenes o ON oi.id_orden = o.id_orden
WHERE o.fecha BETWEEN '2026-02-01' AND '2026-02-28'
GROUP BY p.id_producto, p.nombre
ORDER BY ingresos DESC;

-- 4) Detalle de órdenes recientes: items, subtotal, IVA y total
SELECT
    o.id_orden,
    u.nombre AS cliente,
    COUNT(oi.id_item) AS items_distintos,
    SUM(oi.cantidad * oi.precio_unitario) AS subtotal,
    ROUND(SUM(oi.cantidad * oi.precio_unitario) * 0.19, 2) AS iva,
    ROUND(SUM(oi.cantidad * oi.precio_unitario) * 1.19, 2) AS total
FROM ordenes o
JOIN usuarios u ON o.id_usuario = u.id_usuario
JOIN orden_items oi ON o.id_orden = oi.id_orden
GROUP BY o.id_orden, u.nombre
ORDER BY o.fecha DESC;

-- 1) Crear la orden
INSERT INTO ordenes (id_usuario, fecha) 
VALUES (1, '2026-02-16') RETURNING id_orden;

-- 2) Insertar ítems (ejemplo): usar el id_orden devuelto arriba
INSERT INTO orden_items (id_orden, id_producto, cantidad, precio_unitario) VALUES
(1, 2, 1, 699.90),
(1, 5, 2, 299.90),
(1, 6, 1, 159.90);

-- 3) Totales
SELECT 
    o.id_orden,
    SUM(oi.cantidad * oi.precio_unitario) AS subtotal,
    ROUND(SUM(oi.cantidad * oi.precio_unitario) * 0.19, 2) AS iva,
    ROUND(SUM(oi.cantidad * oi.precio_unitario) * 1.19, 2) AS total
FROM ordenes o
JOIN orden_items oi ON o.id_orden = oi.id_orden
WHERE o.id_orden = 1    
GROUP BY o.id_orden;


-- 4) Total de ventas febrero 2026
SELECT 
    SUM(o.total) AS total_ventas_febrero  
FROM ordenes o
WHERE o.fecha BETWEEN '2026-02-01' AND '2026-02-28';    


-- 5) Comportamiento del usuario con más compras (2026), “Más compras” = mayor número de órdenes; si lo prefieres, puedes definirlo por unidades o monto.
SELECT
    u.id_usuario,
    u.nombre,
    COUNT(o.id_orden) AS total_ordenes,
    SUM(o.total) AS total_gastado
FROM usuarios u
JOIN ordenes o ON u.id_usuario = o.id_usuario
WHERE EXTRACT(YEAR FROM o.fecha) = 2026
GROUP BY u.id_usuario, u.nombre
ORDER BY total_ordenes DESC
LIMIT 1;

-- 6) desactivar productos sin stock (opcional)


-- UPDATE productos SET activo = FALSE WHERE id_producto IN (SELECT id_producto FROM inventario WHERE stock = 0);

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 