-- =====================================================
-- 11. Categorías y vendedores que más ingresan
-- Mismas reglas: delivered, 2017-01 a 2018-08, ingresos = suma de price
-- =====================================================

USE ecommerce_sales;

-- 2.0 Control: ingresos totales del periodo
-- Tiene que dar 13181027.13, la suma de los 20 meses de la consulta 1.4 (suma hecha por Claude)
SELECT ROUND(SUM(oi.price), 2) AS ingresos_totales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';

-- 2.1 Top 10 categorías por ingresos
SELECT COALESCE(t.product_category_name_english,      -- nombre en inglés si existe
                p.product_category_name,              -- si no, el original en portugués
                'sin_categoria') AS categoria,        -- si tampoco, "sin_categoria"
       COUNT(DISTINCT o.order_id) AS pedidos,
       ROUND(SUM(oi.price), 2) AS ingresos,
       -- % de los ingresos totales: SUM() OVER () suma todas las filas del resultado
       ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER (), 1) AS pct_ingresos
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN product_category_translation t              -- LEFT: conserva productos sin traducción
       ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY categoria
ORDER BY ingresos DESC
LIMIT 10;                                             -- solo las 10 primeras

-- 2.2 Top 10 vendedores por ingresos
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

-- 2.3 Concentración: ¿qué % de los ingresos generan los 10 mayores vendedores?
WITH por_vendedor AS (                                -- CTE: una "tabla temporal" con nombre
  SELECT oi.seller_id, SUM(oi.price) AS ingresos      -- ingresos de cada vendedor
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp <  '2018-09-01'
  GROUP BY oi.seller_id
),
ranking AS (
  SELECT ingresos,
         ROW_NUMBER() OVER (ORDER BY ingresos DESC) AS posicion  -- 1 = el que más ingresa
  FROM por_vendedor
)
SELECT COUNT(*) AS vendedores_con_ventas,
       ROUND(100 * SUM(CASE WHEN posicion <= 10 THEN ingresos END)
                 / SUM(ingresos), 1) AS pct_ingresos_top10
FROM ranking;