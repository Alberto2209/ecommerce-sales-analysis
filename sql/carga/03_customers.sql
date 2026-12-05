-- =====================================================
-- 03. Tabla customers (clientes)
-- Fuente: olist_customers_dataset.csv (99441 registros)
-- Una fila = un cliente tal como aparece en un pedido
-- Clave: customer_id
--
-- customer_id cambia en cada pedido; customer_unique_id identifica a la
-- persona y se repite entre pedidos. Contar clientes con customer_id
-- cuenta pedidos, no personas.
--
-- Nota: el asistente de importación de Workbench cargó solo 25104 filas
-- de 99441. Esta tabla se carga con LOAD DATA.
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id VARCHAR(32) NOT NULL,
  customer_unique_id VARCHAR(32) NOT NULL,
  customer_zip_code_prefix VARCHAR(5) NOT NULL,   -- texto, para conservar ceros iniciales
  customer_city VARCHAR(100) NOT NULL,
  customer_state CHAR(2) NOT NULL
);

LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Comprobación 1: filas totales frente a valores distintos
-- Resultado: 99441 filas, 99441 customer_id distintos, 96096 customer_unique_id distintos.
--            Coincide con (Import-Csv archivo).Count.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT customer_id) AS ids_distintos,
       COUNT(DISTINCT customer_unique_id) AS personas_distintas
FROM customers;

-- Comprobación 2: celdas vacías
-- Resultado: 0.
SELECT COUNT(*) AS vacias
FROM customers
WHERE customer_id = '' OR customer_unique_id = ''
   OR customer_zip_code_prefix = '' OR customer_city = '' OR customer_state = '';

-- Comprobación 3: estados con longitud distinta de 2 (p. ej. por un \r al final)
-- Resultado: 0.
SELECT COUNT(*) AS estados_raros
FROM customers
WHERE LENGTH(customer_state) <> 2;

-- customer_id no se repite ni está vacío: se declara la clave primaria.
-- customer_unique_id no puede serlo: se repite entre pedidos de la misma persona.
ALTER TABLE customers
  ADD PRIMARY KEY (customer_id);
