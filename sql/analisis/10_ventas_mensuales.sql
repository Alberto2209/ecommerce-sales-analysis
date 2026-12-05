-- =====================================================
-- 10. Ventas mensuales
-- Pregunta: ¿cómo evolucionan los pedidos y los ingresos mes a mes?
-- Base de datos: ecommerce_sales (MySQL 8)
-- Reglas del análisis: ver docs/decisiones.md
-- =====================================================

USE ecommerce_sales;

-- 1.1 Pedidos por estado
-- Objetivo: saber qué estados existen y cuáles pueden contarse como venta.
-- Resultado: delivered 96478 (97 % de 99441), shipped 1107, canceled 625,
--            unavailable 609, invoiced 314, processing 301, created 5, approved 2.
-- Decisión: solo los pedidos delivered cuentan como venta.
SELECT order_status,
       COUNT(*) AS pedidos
FROM orders
GROUP BY order_status
ORDER BY pedidos DESC;

-- 1.2 Pedidos entregados por mes
-- Objetivo: ver la evolución del volumen de pedidos.
-- Resultado: 23 meses (2016-09 a 2018-08) que suman 96478 pedidos.
--            Crecimiento fuerte en 2017 (750 en enero, pico de 7289 en noviembre)
--            y estabilización en 6000-7000 al mes en 2018.
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS mes,
       COUNT(*) AS pedidos
FROM orders
WHERE order_status = 'delivered'
GROUP BY mes
ORDER BY mes;

-- 1.3 Meses de los extremos de la serie, con todos los estados
-- Objetivo: comprobar si los meses con pocos pedidos son actividad real o datos incompletos.
-- Resultado: 2016-09 a 2016-12 casi sin actividad (4, 324, 0 y 1 pedidos en total).
--            2018-09 y 2018-10 tienen 16 y 4 pedidos, ninguno entregado.
-- Decisión: se analiza de 2017-01 a 2018-08. La causa de la poca actividad
--           en los extremos no se puede determinar con estos datos.
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS mes,
       order_status,
       COUNT(*) AS pedidos
FROM orders
WHERE order_purchase_timestamp < '2017-01-01'
   OR order_purchase_timestamp >= '2018-08-01'
GROUP BY mes, order_status
ORDER BY mes, pedidos DESC;

-- 1.4 Ingresos y ticket medio por mes (2017-01 a 2018-08, solo delivered)
-- Objetivo: medir cuánto dinero entra cada mes y cuánto gasta de media cada pedido.
-- Definiciones: ingresos = suma de price (sin envío);
--               ticket medio = ingresos / pedidos distintos.
-- Nota: un pedido con varios productos ocupa varias filas en order_items,
--       por eso los pedidos se cuentan con COUNT(DISTINCT order_id).
-- Resultado: ingresos de 111.798 (ene 2017) a 987.765 (nov 2017, máximo).
--            El ticket medio se mueve entre 124 y 149 sin tendencia clara:
--            el crecimiento viene del volumen de pedidos, no del gasto por pedido.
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
