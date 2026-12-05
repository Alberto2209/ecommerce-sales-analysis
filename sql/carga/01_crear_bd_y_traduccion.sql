-- =====================================================
-- 01. Base de datos y tabla de traducción de categorías
-- Fuente: product_category_name_translation.csv
-- Una fila = una categoría de producto con su traducción al inglés
-- Clave: product_category_name
--
-- INSTRUCCIONES PARA LA CARGA (scripts 01 a 09)
-- 1. Descargar el dataset de Olist desde Kaggle y colocar los CSV en data/raw/
--    (los CSV no están en el repositorio).
-- 2. Ejecutar los scripts en orden numérico: algunas comprobaciones
--    consultan tablas cargadas en scripts anteriores.
-- 3. La carga usa LOAD DATA LOCAL INFILE, que requiere:
--      - OPT_LOCAL_INFILE=1 en la conexión de MySQL Workbench
--        (Edit Connection > Advanced > Others)
--      - SET GLOBAL local_infile = 1;  (con un usuario con permisos)
-- 4. En cada script, sustituir RUTA_DEL_PROYECTO por la ruta absoluta
--    del proyecto, con "/" y no "\" (ejemplo: C:/Users/usuario/proyecto).
--
-- Por qué no se usa el asistente de importación de Workbench:
-- en la tabla customers cargó 25104 filas de las 99441 que tiene el CSV.
-- Verificación aplicada a todas las tablas: comparar COUNT(*) en MySQL
-- con (Import-Csv archivo).Count en PowerShell.
-- =====================================================

CREATE DATABASE IF NOT EXISTS ecommerce_sales
  CHARACTER SET utf8mb4            -- admite tildes, ñ y texto en portugués
  COLLATE utf8mb4_0900_ai_ci;      -- compara ignorando mayúsculas y acentos

USE ecommerce_sales;

-- Se borra la tabla para poder repetir el script desde cero
-- (esto elimina también los datos cargados).
DROP TABLE IF EXISTS product_category_translation;

CREATE TABLE product_category_translation (
  product_category_name VARCHAR(100) NOT NULL,          -- categoría en portugués
  product_category_name_english VARCHAR(100) NOT NULL   -- categoría en inglés
);

LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/product_category_name_translation.csv'
INTO TABLE product_category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Comprobación 1: filas totales frente a categorías distintas
-- Resultado: 71 filas y 71 distintas, sin repetidos.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT product_category_name) AS categorias_distintas
FROM product_category_translation;

-- Comprobación 2: celdas vacías
-- Resultado: 0.
SELECT COUNT(*) AS vacias
FROM product_category_translation
WHERE product_category_name = '' OR product_category_name_english = '';

-- Comprobación 3: retornos de carro (\r) colados al final de la línea
-- Resultado esperado: 0.
SELECT COUNT(*) AS con_retorno_carro
FROM product_category_translation
WHERE product_category_name_english LIKE CONCAT('%', CHAR(13), '%');

-- Sin repetidos ni vacíos: se declara la clave primaria.
ALTER TABLE product_category_translation
  ADD PRIMARY KEY (product_category_name);
