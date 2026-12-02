-- =====================================================
-- 07. Tabla order_payments (pagos de cada pedido)
-- Fuente: olist_order_payments_dataset.csv
-- =====================================================

USE ecommerce_sales;

-- BLOQUE 1: crear la tabla
DROP TABLE IF EXISTS order_payments;

CREATE TABLE order_payments (
  order_id VARCHAR(32) NOT NULL,          -- apunta a orders
  payment_sequential INT NOT NULL,        -- nº de pago dentro del pedido (1, 2, 3...)
  payment_type VARCHAR(20) NOT NULL,      -- tarjeta, boleto, etc.
  payment_installments INT NOT NULL,      -- nº de cuotas
  payment_value DECIMAL(10,2) NOT NULL    -- importe del pago
);

-- BLOQUE 2: cargar el CSV
LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- BLOQUE 3: avisos (ejecútalo justo después del bloque 2)
SHOW WARNINGS;

-- BLOQUE 4: comprobaciones
-- Comprobación 1: ¿order_id solo es clave, o hace falta la pareja?

SELECT COUNT(*) AS filas,
       COUNT(DISTINCT order_id) AS pedidos_distintos,
       COUNT(DISTINCT order_id, payment_sequential) AS combinaciones_distintas
FROM order_payments;

-- Comprobación 2: pagos cuyo pedido no existe en orders (debe dar 0)

SELECT COUNT(*) AS huerfanos_pedido
FROM order_payments p
LEFT JOIN orders o ON o.order_id = p.order_id
WHERE o.order_id IS NULL;

-- Comprobación 3: tipos de pago y cuántos hay de cada uno

SELECT payment_type, COUNT(*) AS pagos
FROM order_payments
GROUP BY payment_type
ORDER BY pagos DESC;

-- Comprobación 4: pagos con importe 0 o negativo

SELECT COUNT(*) AS pagos_cero
FROM order_payments
WHERE payment_value <= 0;

-- (order_id, payment_sequential) no se repite: clave primaria compuesta
ALTER TABLE order_payments
  ADD PRIMARY KEY (order_id, payment_sequential);
  
  SELECT o.order_id, o.order_status
FROM orders o
LEFT JOIN order_payments p ON p.order_id = o.order_id
WHERE p.order_id IS NULL;


SELECT payment_type, COUNT(*) AS pagos
FROM order_payments
WHERE payment_value <= 0
GROUP BY payment_type;

SELECT payment_type, COUNT(*) AS pagos_adicionales
FROM order_payments
WHERE payment_sequential > 1
GROUP BY payment_type
ORDER BY pagos_adicionales DESC;