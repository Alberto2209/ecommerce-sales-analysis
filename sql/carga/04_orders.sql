-- =====================================================
-- 04. Tabla orders (pedidos)
-- Fuente: olist_orders_dataset.csv (99441 registros)
-- Una fila = un pedido
-- Clave: order_id
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
  order_id VARCHAR(32) NOT NULL,
  customer_id VARCHAR(32) NOT NULL,                 -- apunta a customers
  order_status VARCHAR(20) NOT NULL,
  order_purchase_timestamp DATETIME NOT NULL,
  order_approved_at DATETIME NULL,                  -- vacía si el pedido no llegó a aprobarse
  order_delivered_carrier_date DATETIME NULL,       -- vacía si no salió con el transportista
  order_delivered_customer_date DATETIME NULL,      -- vacía si no se entregó
  order_estimated_delivery_date DATETIME NOT NULL
);

-- Las fechas pueden venir vacías en el CSV, y MySQL no acepta '' en una
-- columna DATETIME. Por eso se leen en variables (@aprobado, ...) y
-- NULLIF(@x, '') las convierte en NULL cuando están vacías.
LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @aprobado, @transportista, @entregado,
 order_estimated_delivery_date)
SET order_approved_at = NULLIF(@aprobado, ''),
    order_delivered_carrier_date = NULLIF(@transportista, ''),
    order_delivered_customer_date = NULLIF(@entregado, '');

-- Comprobación 1: filas totales frente a pedidos distintos
-- Resultado: 99441 filas y 99441 distintos. Coincide con (Import-Csv archivo).Count.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT order_id) AS pedidos_distintos
FROM orders;

-- Comprobación 2: fechas vacías (deben ser NULL, no '0000-00-00')
-- Resultado: 160 sin aprobar, 1783 sin transportista, 2965 sin entregar.
SELECT SUM(order_approved_at IS NULL) AS sin_aprobar,
       SUM(order_delivered_carrier_date IS NULL) AS sin_transportista,
       SUM(order_delivered_customer_date IS NULL) AS sin_entregar
FROM orders;

-- Comprobación 3: pedidos cuyo customer_id no existe en customers
-- LEFT JOIN conserva todos los pedidos y deja NULL donde no hay cliente.
-- Resultado: 0.
SELECT COUNT(*) AS huerfanos
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- order_id no se repite: se declara la clave primaria.
ALTER TABLE orders
  ADD PRIMARY KEY (order_id);

-- Control de calidad: pedidos por estado y cuántos no tienen fecha de entrega
-- Resultado (pedidos / sin fecha de entrega):
--   delivered 96478 / 8      shipped 1107 / 1107     canceled 625 / 619
--   unavailable 609 / 609    invoiced 314 / 314      processing 301 / 301
--   created 5 / 5            approved 2 / 2
-- Rarezas sin explicar: 8 pedidos delivered sin fecha de entrega
-- y 6 pedidos canceled con fecha de entrega.
SELECT order_status,
       COUNT(*) AS pedidos,
       SUM(order_delivered_customer_date IS NULL) AS sin_fecha_entrega
FROM orders
GROUP BY order_status
ORDER BY pedidos DESC;
