-- =====================================================
-- 04. Tabla orders (pedidos)
-- Fuente: olist_orders_dataset.csv
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS orders;

CREATE TABLE orders (
  order_id VARCHAR(32) NOT NULL,
  customer_id VARCHAR(32) NOT NULL,                 -- apunta a customers
  order_status VARCHAR(20) NOT NULL,
  order_purchase_timestamp DATETIME NOT NULL,
  order_approved_at DATETIME NULL,                  -- puede venir vacía
  order_delivered_carrier_date DATETIME NULL,       -- puede venir vacía
  order_delivered_customer_date DATETIME NULL,      -- puede venir vacía
  order_estimated_delivery_date DATETIME NOT NULL
);

-- -----------------------------------------------------
LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_orders_dataset.csv'  -- qué archivo leer
INTO TABLE orders                                  -- en qué tabla meterlo
FIELDS TERMINATED BY ','                           -- las columnas se separan por comas
OPTIONALLY ENCLOSED BY '"'                         -- algunos valores vienen entre comillas
LINES TERMINATED BY '\n'                           -- cada fila acaba en salto de línea
IGNORE 1 LINES                                     -- salta la cabecera
(order_id, customer_id, order_status, order_purchase_timestamp,
 @aprobado, @transportista, @entregado,            -- estas 3 se leen como texto temporal
 order_estimated_delivery_date)
SET order_approved_at = NULLIF(@aprobado, ''),
    order_delivered_carrier_date = NULLIF(@transportista, ''),
    order_delivered_customer_date = NULLIF(@entregado, '');

-- Comprobación 1: filas en MySQL (compáralas con Import-Csv del CSV)

SELECT COUNT(*) AS filas,
       COUNT(DISTINCT order_id) AS pedidos_distintos
FROM orders;

-- Comprobación 2: fechas vacías
-- Deben aparecer como NULL, no como '0000-00-00'

SELECT SUM(order_approved_at IS NULL) AS sin_aprobar,
       SUM(order_delivered_carrier_date IS NULL) AS sin_transportista,
       SUM(order_delivered_customer_date IS NULL) AS sin_entregar
FROM orders;

-- Comprobación 3: pedidos cuyo customer_id no existe en customers
-- Debe dar 0. Es un LEFT JOIN: conserva todos los pedidos y deja NULL
-- donde no hay cliente que case.
SELECT COUNT(*) AS huerfanos
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- Sin repetidos en order_id: se declara la clave primaria
ALTER TABLE orders
  ADD PRIMARY KEY (order_id);
  
  SELECT order_status,                                         -- agrupamos por estado
       COUNT(*) AS pedidos,                                  -- pedidos de cada estado
       SUM(order_delivered_customer_date IS NULL) AS sin_fecha_entrega
FROM orders
GROUP BY order_status                                        -- una fila por estado
ORDER BY pedidos DESC;                                       -- el más frecuente primero
