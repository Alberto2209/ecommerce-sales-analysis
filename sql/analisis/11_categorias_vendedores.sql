-- =====================================================
-- 11. Categorías y vendedores que más ingresan
-- Pregunta: ¿qué categorías y qué vendedores generan más ingresos?
-- Reglas: delivered, 2017-01 a 2018-08, ingresos = suma de price (sin envío)
-- Reglas completas: docs/decisiones.md
-- =====================================================

USE ecommerce_sales;

-- 2.0 Control: ingresos totales del periodo
-- Resultado: 13.181.027,13. Coincide con la suma de los 20 meses de la consulta 1.4.
SELECT ROUND(SUM(oi.price), 2) AS ingresos_totales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- 2.1 Top 10 categorías por ingresos
-- Objetivo: ver cuánto se concentran los ingresos en pocas categorías.
-- Resultado: las 10 primeras suman el 62,5 % de los ingresos.
--            health_beauty (9,3 %), watches_gifts (8,8 %) y bed_bath_table (7,8 %) lideran.
-- Notas: - Se usa el nombre en inglés; si no hay traducción, el original;
--          si no hay categoría, 'sin_categoria'.
--        - LEFT JOIN con la traducción para no perder productos sin traducir.
--        - pct_ingresos se calcula sobre el total de todas las categorías,
--          no solo sobre las 10 que se muestran.
--        - La columna pedidos no se puede sumar entre categorías: un pedido con
--          productos de varias categorías cuenta en cada una.
SELECT COALESCE(t.product_category_name_english,
                p.product_category_name,
                'sin_categoria') AS categoria,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(oi.price), 2) AS ingresos,
       ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 1) AS pct_ingresos
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_category_translation t
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY categoria
ORDER BY ingresos DESC
LIMIT 10;

-- 2.2 Top 10 vendedores por ingresos
-- Objetivo: identificar a los vendedores que más facturan.
SELECT oi.seller_id,
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(oi.price), 2) AS ingresos
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY oi.seller_id
ORDER BY ingresos DESC
LIMIT 10;

-- 2.3 Concentración de ingresos en los 10 mayores vendedores
-- Objetivo: medir si el negocio depende de pocos vendedores.
-- Resultado: 2945 vendedores con ventas; los 10 mayores generan el 13,3 %.
--            Ingresos poco concentrados en vendedores.
WITH por_vendedor AS (
  SELECT oi.seller_id, SUM(oi.price) AS ingresos
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY oi.seller_id
),
ranking AS (
  SELECT ingresos,
         ROW_NUMBER() OVER (ORDER BY ingresos DESC) AS posicion
  FROM por_vendedor
)
SELECT COUNT(*) AS vendedores_con_ventas,
       ROUND(100 * SUM(CASE WHEN posicion <= 10 THEN ingresos END)
                 / SUM(ingresos), 1) AS pct_ingresos_top10
FROM ranking;
