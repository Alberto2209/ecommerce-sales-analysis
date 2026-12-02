-- =====================================================
-- 09. Tabla geolocation (coordenadas por código postal)
-- Fuente: olist_geolocation_dataset.csv
-- Sin clave primaria: un mismo zip_code_prefix aparece en muchas filas
-- =====================================================

USE ecommerce_sales;

-- BLOQUE 1: crear la tabla
DROP TABLE IF EXISTS geolocation;

CREATE TABLE geolocation (
  geolocation_zip_code_prefix VARCHAR(5) NOT NULL,  -- texto, para conservar ceros iniciales
  geolocation_lat DOUBLE NOT NULL,                  -- latitud
  geolocation_lng DOUBLE NOT NULL,                  -- longitud
  geolocation_city VARCHAR(100) NOT NULL,
  geolocation_state CHAR(2) NOT NULL
);

-- BLOQUE 2: cargar el CSV (es grande, puede tardar un minuto o dos)
-- CHARACTER SET utf8mb4: para que las tildes de los nombres de ciudad se lean bien
LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- BLOQUE 3: avisos (ejecútalo justo después del bloque 2)
SHOW WARNINGS;

-- BLOQUE 4: comprobaciones
-- Comprobación 1: filas totales y códigos postales distintos

SELECT COUNT(*) AS filas,
       COUNT(DISTINCT geolocation_zip_code_prefix) AS prefijos_distintos
FROM geolocation;

-- Comprobación 2: estados con longitud rara (debe dar 0)

SELECT COUNT(*) AS estados_raros
FROM geolocation
WHERE LENGTH(geolocation_state) <> 2;

-- Comprobación 3: códigos postales de customers que no existen en geolocation

SELECT COUNT(DISTINCT c.customer_zip_code_prefix) AS prefijos_sin_geolocalizar
FROM customers c
LEFT JOIN geolocation g ON g.geolocation_zip_code_prefix = c.customer_zip_code_prefix
WHERE g.geolocation_zip_code_prefix IS NULL;