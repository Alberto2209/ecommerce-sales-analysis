-- =====================================================
-- 05. Tabla order_items (productos de cada pedido)
-- Fuente: olist_order_items_dataset.csv (112650 registros)
-- Una fila = una línea de producto dentro de un pedido
-- Clave compuesta: (order_id, order_item_id)
--
-- Un pedido con 3 productos ocupa 3 filas, con order_item_id 1, 2 y 3.
-- Por eso order_id solo no puede ser la clave.
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS order_items;

CREATE TABLE order_items (
  order_id VARCHAR(32) NOT NULL,          -- apunta a orders
  order_item_id INT NOT NULL,             -- nº de línea dentro del pedido (1, 2, 3...)
  product_id VARCHAR(32) NOT NULL,        -- apunta a products
  seller_id VARCHAR(32) NOT NULL,         -- apunta a sellers
  shipping_limit_date DATETIME NOT NULL,
  price DECIMAL(10,2) NOT NULL,           -- DECIMAL y no FLOAT: importes exactos
  freight_value DECIMAL(10,2) NOT NULL    -- coste de envío
);

LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Comprobación 1: ¿es única la pareja (order_id, order_item_id)?
-- Resultado: 112650 filas, 98666 pedidos distintos, 112650 combinaciones distintas.
--            order_id se repite, la pareja no. Coincide con (Import-Csv archivo).Count.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT order_id) AS pedidos_distintos,
       COUNT(DISTINCT order_id, order_item_id) AS combinaciones_distintas
FROM order_items;

-- Comprobación 2: líneas cuyo pedido no existe en orders
-- Resultado: 0.
SELECT COUNT(*) AS huerfanos_pedido
FROM order_items oi
LEFT JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_id IS NULL;

-- Comprobación 3: líneas cuyo vendedor no existe en sellers
-- Resultado: 0.
SELECT COUNT(*) AS huerfanos_vendedor
FROM order_items oi
LEFT JOIN sellers s ON s.seller_id = oi.seller_id
WHERE s.seller_id IS NULL;

-- La pareja no se repite: se declara la clave primaria compuesta.
ALTER TABLE order_items
  ADD PRIMARY KEY (order_id, order_item_id);

-- Control de calidad: pedidos sin ninguna línea de producto, por estado
-- Resultado: 775 pedidos (99441 en orders frente a 98666 con líneas):
--   unavailable 603, canceled 164, created 5, invoiced 2, shipped 1.
-- Los de invoiced y shipped son una rareza sin explicar.
-- Consecuencia: estos pedidos no aportan ingresos si se suman precios desde order_items.
SELECT o.order_status, COUNT(*) AS pedidos_sin_lineas
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY pedidos_sin_lineas DESC;
