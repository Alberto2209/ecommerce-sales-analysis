-- =====================================================
-- 06. Tabla products (productos)
-- Fuente: olist_products_dataset.csv (32951 registros)
-- Una fila = un producto y sus características (sobre todo físicas)
-- Clave: product_id
-- Nota: "lenght" está mal escrito en el origen; se respeta para que
-- los nombres de columna coincidan con el CSV.
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS products;

CREATE TABLE products (
  product_id VARCHAR(32) NOT NULL,
  product_category_name VARCHAR(100) NULL,    -- vacía en algunos productos
  product_name_lenght INT NULL,
  product_description_lenght INT NULL,
  product_photos_qty INT NULL,
  product_weight_g INT NULL,
  product_length_cm INT NULL,
  product_height_cm INT NULL,
  product_width_cm INT NULL
);

-- Las columnas con @ se leen como texto y NULLIF(@x, '') guarda NULL
-- cuando la celda viene vacía (un INT no acepta '').
LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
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

-- Comprobación 1: filas totales frente a productos distintos
-- Resultado: 32951 filas y 32951 distintos.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT product_id) AS productos_distintos
FROM products;

-- Comprobación 2: valores vacíos (NULL)
-- Resultado: 610 sin categoría, 2 sin peso, 610 sin fotos.
SELECT SUM(product_category_name IS NULL) AS sin_categoria,
       SUM(product_weight_g IS NULL) AS sin_peso,
       SUM(product_photos_qty IS NULL) AS sin_fotos
FROM products;

-- Comprobación 3: categorías de products que no están en la traducción
-- Resultado: 2 categorías, pc_gamer y portateis_cozinha_e_preparadores_de_alimentos.
SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN product_category_translation t
       ON t.product_category_name = p.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;

-- Comprobación 4: líneas de order_items cuyo producto no existe en products
-- Resultado: 0.
SELECT COUNT(*) AS huerfanos_producto
FROM order_items oi
LEFT JOIN products p ON p.product_id = oi.product_id
WHERE p.product_id IS NULL;

-- product_id no se repite: se declara la clave primaria.
ALTER TABLE products
  ADD PRIMARY KEY (product_id);

-- Comprobación 5: ¿los productos sin categoría son los mismos que los productos sin fotos?
-- Ejecutar y anotar aquí el resultado.
SELECT COUNT(*) AS sin_categoria_y_sin_fotos
FROM products
WHERE product_category_name IS NULL
  AND product_photos_qty IS NULL;

-- Corrección manual: las dos categorías de la comprobación 3 faltan en el CSV
-- de traducción y se añaden a mano.
-- pc_gamer se deja igual. La traducción de la segunda es propia,
-- no viene del dataset.
INSERT INTO product_category_translation
  (product_category_name, product_category_name_english)
VALUES
  ('pc_gamer', 'pc_gamer'),
  ('portateis_cozinha_e_preparadores_de_alimentos', 'portable_kitchen_food_preparers');
