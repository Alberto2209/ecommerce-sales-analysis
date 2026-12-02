-- =====================================================
-- 08. Tabla order_reviews (reseñas de los pedidos)
-- Fuente: olist_order_reviews_dataset.csv
-- Nota: los comentarios pueden contener saltos de línea y comillas
-- =====================================================

USE ecommerce_sales;

-- BLOQUE 1: crear la tabla
DROP TABLE IF EXISTS order_reviews;

CREATE TABLE order_reviews (
  review_id VARCHAR(32) NOT NULL,
  order_id VARCHAR(32) NOT NULL,             -- apunta a orders
  review_score TINYINT NOT NULL,             -- nota de 1 a 5
  review_comment_title VARCHAR(255) NULL,    -- casi siempre vacío
  review_comment_message TEXT NULL,          -- comentario, a menudo vacío
  review_creation_date DATETIME NOT NULL,
  review_answer_timestamp DATETIME NOT NULL
);

-- BLOQUE 2: cargar el CSV
-- ESCAPED BY '' : las barras \ dentro de los comentarios se guardan tal cual
-- NULLIF: un comentario vacío se guarda como NULL
LOAD DATA LOCAL INFILE 'C:/Users/alber/OneDrive/Escritorio/ecommerce-sales-analysis/data/raw/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @titulo, @mensaje,
 review_creation_date, review_answer_timestamp)
SET review_comment_title = NULLIF(@titulo, ''),
    review_comment_message = NULLIF(@mensaje, '');

-- BLOQUE 3: avisos (ejecútalo justo después del bloque 2)
SHOW WARNINGS;

-- BLOQUE 4: comprobaciones
-- Comprobación 1: filas, reseñas distintas y combinaciones

SELECT COUNT(*) AS filas,
       COUNT(DISTINCT review_id) AS reseñas_distintas,
       COUNT(DISTINCT review_id, order_id) AS combinaciones_distintas
FROM order_reviews;

-- Comprobación 2: notas fuera de 1 a 5 (debe dar 0)

SELECT COUNT(*) AS notas_raras
FROM order_reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- Comprobación 3: reseñas de pedidos que no existen en orders (debe dar 0)
-- Resultado obtenido: (rellenar)
SELECT COUNT(*) AS huerfanos_pedido
FROM order_reviews r
LEFT JOIN orders o ON o.order_id = r.order_id
WHERE o.order_id IS NULL;

-- (review_id, order_id) no se repite: clave primaria compuesta
ALTER TABLE order_reviews
  ADD PRIMARY KEY (review_id, order_id);
  
  
  -- A) ¿Cuántos review_id aparecen en más de una fila?
SELECT COUNT(*) AS review_ids_repetidos
FROM (
  SELECT review_id
  FROM order_reviews
  GROUP BY review_id
  HAVING COUNT(*) > 1
) t;

-- B) ¿Cuántos pedidos tienen más de una reseña? (es la pregunta 8)
SELECT COUNT(*) AS pedidos_con_varias_resenas
FROM (
  SELECT order_id
  FROM order_reviews
  GROUP BY order_id
  HAVING COUNT(*) > 1
) t;