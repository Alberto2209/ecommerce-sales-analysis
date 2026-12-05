-- =====================================================
-- 02. Tabla sellers (vendedores)
-- Fuente: olist_sellers_dataset.csv (3095 registros)
-- Una fila = un vendedor
-- Clave: seller_id
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS sellers;

CREATE TABLE sellers (
  seller_id VARCHAR(32) NOT NULL,
  seller_zip_code_prefix VARCHAR(5) NOT NULL,  -- texto: un número perdería el cero inicial (09790)
  seller_city VARCHAR(100) NOT NULL,
  seller_state CHAR(2) NOT NULL                -- siglas del estado, ej. SP
);

LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Comprobación 1: filas totales frente a vendedores distintos
-- Resultado: 3095 filas y 3095 distintos. Coincide con (Import-Csv archivo).Count.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT seller_id) AS vendedores_distintos
FROM sellers;

-- Comprobación 2: celdas vacías
-- Resultado: 0.
SELECT COUNT(*) AS vacias
FROM sellers
WHERE seller_id = '' OR seller_zip_code_prefix = ''
   OR seller_city = '' OR seller_state = '';

-- Comprobación 3: estados con longitud distinta de 2 (p. ej. por un \r al final)
-- Resultado esperado: 0.
SELECT COUNT(*) AS estados_raros
FROM sellers
WHERE LENGTH(seller_state) <> 2;

-- Comprobación 4: los códigos postales conservan el cero inicial
-- Resultado: aparecen códigos que empiezan por 0.
SELECT seller_zip_code_prefix
FROM sellers
WHERE seller_zip_code_prefix LIKE '0%'
LIMIT 5;

-- Sin repetidos ni vacíos: se declara la clave primaria.
ALTER TABLE sellers
  ADD PRIMARY KEY (seller_id);
