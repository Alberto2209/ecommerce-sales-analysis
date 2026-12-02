-- =====================================================
-- 02. Tabla sellers (vendedores)
-- Fuente: olist_sellers_dataset.csv
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS sellers;

CREATE TABLE sellers (
  seller_id VARCHAR(32) NOT NULL,             -- código del vendedor
  seller_zip_code_prefix VARCHAR(5) NOT NULL, -- texto, para conservar ceros iniciales
  seller_city VARCHAR(100) NOT NULL,
  seller_state CHAR(2) NOT NULL               -- siglas del estado, ej. SP
);

-- -----------------------------------------------------
-- PASO MANUAL: importar el CSV
-- Table Data Import Wizard > Use existing table >
-- data/raw/olist_sellers_dataset.csv
-- -----------------------------------------------------

-- Comprobación 1: filas totales frente a vendedores distintos
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT seller_id) AS vendedores_distintos
FROM sellers;

-- Comprobación 2: celdas vacías
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS vacias
FROM sellers
WHERE seller_id = '' OR seller_zip_code_prefix = ''
   OR seller_city = '' OR seller_state = '';

-- Comprobación 3: ceros iniciales conservados en el código postal
SELECT seller_zip_code_prefix FROM sellers
WHERE seller_zip_code_prefix LIKE '0%' LIMIT 30;

-- Sin repetidos ni vacíos en seller_id: se declara la clave primaria
ALTER TABLE sellers
  ADD PRIMARY KEY (seller_id);

