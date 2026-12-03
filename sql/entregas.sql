-- =====================================================
-- 12. Entregas
-- delivered, 2017-01 a 2018-08, con fecha de entrega informada
-- Tarde = fecha de entrega > fecha estimada (solo el día, sin la hora)
-- =====================================================

USE ecommerce_sales;

-- 3.0 Control: pedidos entregados en el periodo, con y sin fecha de entrega
-- Se espera 96211 entregados (suma de la 1.2 desde 2017-01, cuenta mía)
SELECT COUNT(*) AS entregados,
       SUM(order_delivered_customer_date IS NULL) AS sin_fecha_entrega
FROM orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- 3.1 ¿Qué porcentaje llega tarde?
SELECT COUNT(*) AS pedidos,
       SUM(DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date)) AS tarde,
       ROUND(100 * SUM(DATE(order_delivered_customer_date) > DATE(order_estimated_delivery_date))
             / COUNT(*), 1) AS pct_tarde
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- 3.2 Tiempos medios en días (DATEDIFF(a, b) = días entre b y a)
SELECT ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS dias_hasta_entrega,
       ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 1) AS dias_prometidos
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp <  '2018-09-01';

-- 3.3 % de pedidos tarde por mes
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