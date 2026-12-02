-- =====================================================
-- 01. Base de datos y tabla de traducción de categorías
-- Fuente: product_category_name_translation.csv
-- =====================================================
-- Crea la base de datos solo si no existe (así el script se puede repetir)
CREATE DATABASE IF NOT EXISTS ecommerce_sales
  CHARACTER SET utf8mb4            -- admite tildes, ñ y texto en portugués
  COLLATE utf8mb4_0900_ai_ci;      -- compara ignorando mayúsculas y acentos

USE ecommerce_sales;

-- Borra la tabla si existe para poder repetir el script desde cero.
-- Ojo: borra también los datos cargados, que habrá que importar de nuevo.
DROP TABLE IF EXISTS product_category_translation;

CREATE TABLE product_category_translation (
  product_category_name VARCHAR(100) NOT NULL,          -- categoría en portugués
  product_category_name_english VARCHAR(100) NOT NULL   -- categoría en inglés
  -- Sin PRIMARY KEY a propósito: primero comprobamos con datos si es único
);

-- -----------------------------------------------------
-- PASO MANUAL: importar el CSV
-- Table Data Import Wizard > Use existing table >
-- data/raw/product_category_name_translation.csv
-- Ejecuta lo que sigue SOLO después de importar.
-- -----------------------------------------------------

-- Comprobación 1: filas totales frente a categorías distintas
-- Resultado obtenido: 71 filas y 71 distintas, sin repetidos
SELECT
  COUNT(*) AS filas,
  COUNT(DISTINCT product_category_name) AS categorias_distintas
FROM product_category_translation;

-- Comprobación 2: celdas vacías (el asistente puede importar '' en vez de NULL)
SELECT COUNT(*) AS vacias
FROM product_category_translation
WHERE product_category_name = '' OR product_category_name_english = '';

-- Si "vacias" da 0, declaramos la clave primaria.
-- A partir de aquí MySQL impide duplicados en esta columna.
ALTER TABLE product_category_translation
  ADD PRIMARY KEY (product_category_name);

-- Vistazo final a los datos
SELECT * FROM product_category_translation LIMIT 5;