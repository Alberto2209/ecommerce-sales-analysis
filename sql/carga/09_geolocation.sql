-- =====================================================
-- 09. Tabla geolocation (coordenadas por código postal)
-- Fuente: olist_geolocation_dataset.csv (1.000.163 registros, 58 MB)
-- Una fila = un punto de coordenadas asociado a un prefijo postal
-- Sin clave primaria: un mismo prefijo aparece en muchas filas.
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS geolocation;

CREATE TABLE geolocation (
  geolocation_zip_code_prefix VARCHAR(5) NOT NULL,  -- texto, para conservar ceros iniciales
  geolocation_lat DOUBLE NOT NULL,                  -- latitud
  geolocation_lng DOUBLE NOT NULL,                  -- longitud
  geolocation_city VARCHAR(100) NOT NULL,
  geolocation_state CHAR(2) NOT NULL
);

-- El archivo es grande: la carga puede tardar uno o dos minutos.
-- CHARACTER SET utf8mb4: para que las tildes de las ciudades se lean bien.
LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Comprobación 1: filas totales y prefijos postales distintos
-- Resultado: 1000163 filas y 19015 prefijos distintos.
--            El número de filas coincide con las líneas del CSV menos la cabecera:
--            (Get-Content archivo | Measure-Object).Count - 1 en PowerShell
--            (Import-Csv es demasiado lento con este tamaño).
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT geolocation_zip_code_prefix) AS prefijos_distintos
FROM geolocation;

-- Comprobación 2: estados con longitud distinta de 2
-- Resultado: 0.
SELECT COUNT(*) AS estados_raros
FROM geolocation
WHERE LENGTH(geolocation_state) <> 2;

-- Comprobación 3: prefijos postales de customers que no existen en geolocation
-- Resultado: 157. Es una limitación del dataset, no un error de carga:
--            los clientes de esos prefijos no se pueden situar en un mapa.
SELECT COUNT(DISTINCT c.customer_zip_code_prefix) AS prefijos_sin_geolocalizar
FROM customers c
LEFT JOIN geolocation g ON g.geolocation_zip_code_prefix = c.customer_zip_code_prefix
WHERE g.geolocation_zip_code_prefix IS NULL;
