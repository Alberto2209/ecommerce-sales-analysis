-- =====================================================
-- 06. Tabla products (productos)
-- Fuente: olist_products_dataset.csv
-- Nota: "lenght" está mal escrito en el origen, se respeta
-- =====================================================

USE ecommerce_sales;

-- BLOQUE 1: crear la tabla
DROP TABLE IF EXISTS products;

CREATE TABLE products (
  product_id VARCHAR(32) NOT NULL,
  product_category_name VARCHAR(100) NULL,    -- puede venir vacía
  product_name_lenght INT NULL,               -- puede venir vacía
  product_description_lenght INT NULL,
  product_photos_qty INT NULL,
  product_weight_g INT NULL,
  product_length_cm INT NULL,
  product_height_cm INT NULL,
  product_width_cm INT NULL
);

-- BLOQUE 2: cargar el CSV
-- Las columnas con @ se leen como texto temporal.
-- NULLIF(@x, '') guarda NULL si la celda viene vacía.
LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @categoria, @nombre_len, @desc_len, @fotos, @peso, @largo, @alto, @ancho)
SET product_category_name = NULLIF(@categoria, ''),
    product_name_lenght = NULLIF(@nombre_len, ''),
    product_description_lenght = NULLIF(@desc_len, ''),
    product_photos_qty = NULLIF(@fotos, ''),
    product_weight_g = NULLIF(@peso, ''),
    product_length_cm = NULLIF(@largo, ''),
    product_height_cm = NULLIF(@alto, ''),
    product_width_cm = NULLIF(@ancho, '');

-- BLOQUE 3: ver si hubo avisos (ejecútalo justo después del bloque 2)
SHOW WARNINGS;

-- BLOQUE 4: comprobaciones
-- Comprobación 1: filas y productos distintos
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT product_id) AS productos_distintos
FROM products;

-- Comprobación 2: celdas vacías (NULL)
-- Resultado obtenido: (rellenar)
SELECT SUM(product_category_name IS NULL) AS sin_categoria,
       SUM(product_weight_g IS NULL) AS sin_peso,
       SUM(product_photos_qty IS NULL) AS sin_fotos
FROM products;

-- Comprobación 3: categorías de products que no están en la traducción
-- Resultado obtenido: (rellenar)
SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN product_category_translation t
       ON t.product_category_name = p.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Comprobación 4: líneas de order_items sin producto en products
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS huerfanos_producto
FROM order_items oi
LEFT JOIN products p ON p.product_id = oi.product_id
WHERE p.product_id IS NULL;


-- Sin repetidos en product_id: se declara la clave primaria
ALTER TABLE products
  ADD PRIMARY KEY (product_id);

-- ¿Los 610 sin categoría son los mismos que los 610 sin fotos?
SELECT COUNT(*) AS sin_categoria_y_sin_fotos
FROM products
WHERE product_category_name IS NULL
  AND product_photos_qty IS NULL;
  
  
  -- Categorías de products que faltan en el CSV de traducción.
-- Añadidas manualmente. La traducción del segundo nombre es propia, no del dataset.
INSERT INTO product_category_translation
  (product_category_name, product_category_name_english)
VALUES
  ('pc_gamer', 'pc_gamer'),
  ('portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_food_preparers');