-- =====================================================
-- 13. Satisfacción
-- Pregunta: ¿están satisfechos los clientes y se nota cuando el pedido llega tarde?
-- Reglas: delivered con fecha de entrega, 2017-01 a 2018-08
-- Definiciones: - nota de un pedido = media de sus reseñas (547 pedidos tienen varias)
--               - pedidos sin reseña: excluidos
--               - nota baja = nota del pedido igual o menor que 2
--               - tarde: misma definición que en 12_entregas.sql
-- Reglas completas: docs/decisiones.md
-- =====================================================

USE ecommerce_sales;

-- 4.0 Control: pedidos con al menos una reseña
-- Resultado: 96203 pedidos, 95560 con reseña (99,3 %).
SELECT COUNT(DISTINCT o.order_id) AS pedidos,
       COUNT(DISTINCT r.order_id) AS con_resena
FROM orders o
LEFT JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- 4.1 Nota media y porcentaje de pedidos con nota baja
-- Resultado: 95560 pedidos, nota media 4,16, 12,8 % con nota 2 o menos.
-- Nota: AVG de una condición (0/1) devuelve la proporción de filas que la cumplen.
WITH nota_pedido AS (
  SELECT o.order_id,
         AVG(r.review_score) AS nota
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
       ROUND(100 * AVG(nota <= 2), 1) AS pct_nota_baja
FROM nota_pedido;

-- 4.2 Nota media según el pedido llegue a tiempo o tarde
-- Resultado: a tiempo 4,29 (89182 pedidos); tarde 2,27 (6378 pedidos).
--            Los pedidos tardíos puntúan unos 2 puntos menos.
-- Ojo: es una asociación, no prueba que el retraso sea la causa de la nota.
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

-- 4.3 Nota media y porcentaje de pedidos tarde, por mes
-- Resultado: los meses con más retrasos tienen las notas más bajas:
--            nov 2017 (12,3 % tarde, nota 3,99), feb 2018 (14,0 %, 3,88)
--            y mar 2018 (18,7 %, 3,81), frente a 4,2-4,3 en meses con pocos retrasos.
--            La relación no es perfecta (abr 2017 y ago 2018 tienen retrasos
--            parecidos y notas distintas).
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
