-- =====================================================
-- 12. Entregas
-- Pregunta: ¿se entregan los pedidos a tiempo?
-- Reglas: delivered con fecha de entrega informada, 2017-01 a 2018-08
-- Definición: tarde = fecha de entrega al cliente posterior a la fecha estimada,
--             comparando solo el día (la fecha estimada viene a las 00:00 y
--             comparar con la hora marcaría como tardíos pedidos entregados el mismo día).
-- Reglas completas: docs/decisiones.md
-- =====================================================

USE ecommerce_sales;

-- 3.0 Control: pedidos entregados en el periodo, con y sin fecha de entrega
-- Resultado: 96211 entregados, 8 sin fecha de entrega (quedan fuera del análisis).
SELECT COUNT(*) AS entregados,
       SUM(order_delivered_customer_date IS NULL) AS sin_fecha_entrega
FROM orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- 3.1 Porcentaje de pedidos que llegan tarde
-- Resultado: 96203 pedidos, 6531 tarde (6,8 %).
SELECT COUNT(*) AS pedidos,
       SUM(DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)) AS tarde,
       ROUND(100 * SUM(DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date))
             / COUNT(*), 1) AS pct_tarde
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- 3.2 Tiempo medio de entrega frente al plazo prometido (en días)
-- Resultado: 12,5 días hasta la entrega frente a 24,3 días prometidos.
--            El plazo estimado es casi el doble del real; el motivo no se puede
--            determinar con estos datos.
SELECT ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS dias_hasta_entrega,
       ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 1) AS dias_prometidos
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- 3.3 Porcentaje de pedidos tarde por mes
-- Resultado: la mayoría de meses queda entre 1 % y 7 %. Destacan
--            nov 2017 (12,4 %), feb 2018 (14,1 %) y mar 2018 (19,0 %).
--            Causa sin determinar.
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS mes,
       COUNT(*) AS pedidos,
       ROUND(100 * SUM(DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date))
             / COUNT(*), 1) AS pct_tarde
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01'
GROUP BY mes
ORDER BY mes;
