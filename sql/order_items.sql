-- =====================================================
-- 05. Tabla order_items (productos de cada pedido)
-- Fuente: olist_order_items_dataset.csv
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS order_items;

CREATE TABLE order_items (
  order_id VARCHAR(32) NOT NULL,          -- apunta a orders
  order_item_id INT NOT NULL,             -- nº de línea dentro del pedido (1, 2, 3...)
  product_id VARCHAR(32) NOT NULL,        -- apunta a products
  seller_id VARCHAR(32) NOT NULL,         -- apunta a sellers
  shipping_limit_date DATETIME NOT NULL,
  price DECIMAL(10,2) NOT NULL,           -- DECIMAL y no FLOAT: dinero exacto
  freight_value DECIMAL(10,2) NOT NULL    -- coste de envío
);

TRUNCATE TABLE order_items;

LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SHOW WARNINGS;

-- Comprobación 1: ¿order_id solo sirve como clave?
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT order_id) AS pedidos_distintos,
       COUNT(DISTINCT order_id, order_item_id) AS combinaciones_distintas
FROM order_items;

-- Comprobación 2: líneas cuyo pedido no existe en orders (debe dar 0)
SELECT COUNT(*) AS huerfanos_pedido
FROM order_items oi
LEFT JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL;

-- Comprobación 3: líneas cuyo vendedor no existe en sellers (debe dar 0)
SELECT COUNT(*) AS huerfanos_vendedor
FROM order_items oi
LEFT JOIN sellers s ON s.seller_id = oi.seller_id
WHERE s.seller_id IS NULL;

-- (order_id, order_item_id) no se repite: clave primaria compuesta
ALTER TABLE order_items
  ADD PRIMARY KEY (order_id, order_item_id);
  
  -- Pedidos que no tienen ninguna línea en order_items, por estado
SELECT o.order_status, COUNT(*) AS pedidos_sin_lineas
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY pedidos_sin_lineas DESC;