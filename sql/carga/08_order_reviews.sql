-- =====================================================
-- 08. Tabla order_reviews (reseñas de los pedidos)
-- Fuente: olist_order_reviews_dataset.csv (99224 registros)
-- Una fila = una reseña asociada a un pedido
-- Clave compuesta: (review_id, order_id)
-- Nota: los comentarios pueden contener comas, comillas y saltos de línea,
-- por eso se compara siempre con (Import-Csv archivo).Count y no con el
-- número de líneas del archivo.
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS order_reviews;

CREATE TABLE order_reviews (
  review_id VARCHAR(32) NOT NULL,
  order_id VARCHAR(32) NOT NULL,             -- apunta a orders
  review_score TINYINT NOT NULL,             -- nota de 1 a 5
  review_comment_title VARCHAR(255) NULL,    -- casi siempre vacío
  review_comment_message TEXT NULL,          -- a menudo vacío
  review_creation_date DATETIME NOT NULL,
  review_answer_timestamp DATETIME NOT NULL
);

-- ESCAPED BY '' : las barras \ dentro de los comentarios se guardan tal cual.
-- NULLIF(@x, '') : un título o comentario vacío se guarda como NULL.
LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @titulo, @mensaje,
 review_creation_date, review_answer_timestamp)
SET review_comment_title = NULLIF(@titulo, ''),
    review_comment_message = NULLIF(@mensaje, '');

-- Comprobación 1: ¿qué identifica una reseña?
-- Resultado: 99224 filas, 98410 review_id distintos, 99224 combinaciones
--            (review_id, order_id) distintas. review_id solo se repite; la pareja no.
--            Coincide con (Import-Csv archivo).Count.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT review_id) AS resenas_distintas,
       COUNT(DISTINCT review_id, order_id) AS combinaciones_distintas
FROM order_reviews;

-- Comprobación 2: notas fuera del rango 1 a 5
-- Resultado: 0.
SELECT COUNT(*) AS notas_raras
FROM order_reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- Comprobación 3: reseñas de pedidos que no existen en orders
-- Resultado: 0.
SELECT COUNT(*) AS huerfanos_pedido
FROM order_reviews r
LEFT JOIN orders o ON o.order_id = r.order_id
WHERE o.order_id IS NULL;

-- La pareja no se repite: se declara la clave primaria compuesta.
ALTER TABLE order_reviews
  ADD PRIMARY KEY (review_id, order_id);

-- Control de calidad A: review_id que aparecen en más de una fila
-- Resultado: 789.
SELECT COUNT(*) AS review_ids_repetidos
FROM (
  SELECT review_id
  FROM order_reviews
  GROUP BY review_id
  HAVING COUNT(*) > 1
) t;

-- Control de calidad B: pedidos con más de una reseña
-- Resultado: 547.
-- Consecuencia: al calcular la nota media hay que decidir si se mide por
-- reseña o por pedido; si no, esos pedidos pesan más que el resto.
SELECT COUNT(*) AS pedidos_con_varias_resenas
FROM (
  SELECT order_id
  FROM order_reviews
  GROUP BY order_id
  HAVING COUNT(*) > 1
) t;
