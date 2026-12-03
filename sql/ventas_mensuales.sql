-- =====================================================
-- 10. Ventas mensuales
-- =====================================================

USE ecommerce_sales;

-- 1.1 Pedidos por estado
SELECT order_status,            -- columna por la que agrupamos
       COUNT(*) AS pedidos      -- cuántas filas (pedidos) hay en cada grupo
FROM orders                     -- de la tabla de pedidos
GROUP BY order_status           -- una fila de resultado por cada estado distinto
ORDER BY pedidos DESC;          -- el estado con más pedidos, arriba

-- 1.2 Pedidos entregados por mes
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS mes,  -- convierte la fecha en "2017-11"
       COUNT(*) AS pedidos                                    -- cuántos pedidos hay en cada mes
FROM orders
WHERE order_status = 'delivered'                              -- solo los entregados
GROUP BY mes                                                  -- una fila por mes
ORDER BY mes;                                                 -- del más antiguo al más reciente

-- 1.3 Meses de los extremos de la serie, con todos los estados
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS mes,  -- mes de la compra
       order_status,                                           -- estado del pedido
       COUNT(*) AS pedidos
FROM orders
WHERE order_purchase_timestamp < '2017-01-01'                  -- antes de 2017...
   OR order_purchase_timestamp >= '2018-08-01'                 -- ...o desde agosto de 2018
GROUP BY mes, order_status                                     -- una fila por cada pareja mes + estado
ORDER BY mes, pedidos DESC;

-- 1.4 Ingresos y ticket medio por mes (2017-01 a 2018-08, solo delivered)
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS mes,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(oi.price), 2) AS ingresos,
       ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS ticket_medio
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY mes
ORDER BY mes;