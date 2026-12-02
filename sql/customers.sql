-- =====================================================
-- 03. Tabla customers (clientes)
-- Fuente: olist_customers_dataset.csv (99441 registros según Import-Csv)
-- Nota: el Table Data Import Wizard solo cargó 25104 filas,
-- así que esta tabla se carga con LOAD DATA.
-- =====================================================

USE ecommerce_sales;

-- BLOQUE 1: crear la tabla
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  customer_id VARCHAR(32) NOT NULL,          -- código del cliente en cada pedido
  customer_unique_id VARCHAR(32) NOT NULL,   -- código de la persona
  customer_zip_code_prefix VARCHAR(5) NOT NULL,
  customer_city VARCHAR(100) NOT NULL,
  customer_state CHAR(2) NOT NULL
);

-- BLOQUE 2: cargar el CSV completo
-- OPTIONALLY ENCLOSED BY '"' : algunos valores vienen entre comillas
-- IGNORE 1 LINES             : salta la cabecera
LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- BLOQUE 3: comprobaciones
-- Comprobación 1: filas totales frente a valores distintos
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT customer_id) AS ids_distintos,
       COUNT(DISTINCT customer_unique_id) AS personas_distintas
FROM customers;

-- Comprobación 2: celdas vacías
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS vacias
FROM customers
WHERE customer_id = '' OR customer_unique_id = ''
   OR customer_zip_code_prefix = '' OR customer_city = '' OR customer_state = '';

-- Comprobación 3: saltos de línea de Windows colados en la última columna
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS estados_raros
FROM customers
WHERE LENGTH(customer_state) <> 2;

-- Sin repetidos ni vacíos en customer_id: se declara la clave primaria.
-- customer_unique_id NO es clave: identifica a la persona y se repite entre pedidos.
ALTER TABLE customers
  ADD PRIMARY KEY (customer_id);