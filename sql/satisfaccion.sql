-- =====================================================
-- 13. Satisfacción
-- delivered con fecha de entrega, 2017-01 a 2018-08
-- Nota de un pedido = media de sus reseñas (hay pedidos con varias)
-- Pedidos sin reseña: excluidos
-- =====================================================

USE ecommerce_sales;

-- 4.0 Control: ¿cuántos pedidos tienen reseña?
SELECT COUNT(DISTINCT o.order_id) AS pedidos,         -- debe dar 96203
       COUNT(DISTINCT r.order_id) AS con_resena       -- los que tienen al menos una reseña
FROM orders o
LEFT JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- 4.1 Nota media y % de pedidos con nota baja (2 o menos)
WITH nota_pedido AS (                                 -- una fila por pedido
  SELECT o.order_id,
         AVG(r.review_score) AS nota,                 -- media de sus reseñas
         MAX(DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)) AS tarde
  FROM orders o
  JOIN order_reviews r ON r.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY o.order_id
)
SELECT COUNT(*) AS pedidos,
       ROUND(AVG(nota), 2) AS nota_media,
       ROUND(100 * AVG(nota <= 2), 1) AS pct_nota_baja   -- AVG de un 0/1 = proporción
FROM nota_pedido;

-- 4.2 Nota media según llegue a tiempo o tarde
WITH nota_pedido AS (
  SELECT o.order_id,
         AVG(r.review_score) AS nota,
         MAX(DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)) AS tarde
  FROM orders o
  JOIN order_reviews r ON r.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY o.order_id
)
SELECT CASE WHEN tarde = 1 THEN 'tarde' ELSE 'a_tiempo' END AS entrega,
       COUNT(*) AS pedidos,
       ROUND(AVG(nota), 2) AS nota_media
FROM nota_pedido
GROUP BY entrega;

-- 4.3 Nota media y % de pedidos tarde, por mes
WITH nota_pedido AS (
  SELECT o.order_id,
         DATE_FORMAT(MIN(o.order_purchase_timestamp), '%Y-%m') AS mes,
         AVG(r.review_score) AS nota,
         MAX(DATE(o.order_delivered_customer_date) > DATE(o.order_estimated_delivery_date)) AS tarde
  FROM orders o
  JOIN order_reviews r ON r.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY o.order_id
)
SELECT mes,
       COUNT(*) AS pedidos,
       ROUND(AVG(nota), 2) AS nota_media,
       ROUND(100 * AVG(tarde), 1) AS pct_tarde
FROM nota_pedido
GROUP BY mes
ORDER BY mes;
ORDER BY mes;