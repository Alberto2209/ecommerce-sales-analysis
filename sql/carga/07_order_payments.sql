-- =====================================================
-- 07. Tabla order_payments (pagos de cada pedido)
-- Fuente: olist_order_payments_dataset.csv (103886 registros)
-- Una fila = un pago de un pedido (un pedido puede tener varios)
-- Clave compuesta: (order_id, payment_sequential)
-- =====================================================

USE ecommerce_sales;

DROP TABLE IF EXISTS order_payments;

CREATE TABLE order_payments (
  order_id VARCHAR(32) NOT NULL,          -- apunta a orders
  payment_sequential INT NOT NULL,        -- nº de pago dentro del pedido (1, 2, 3...)
  payment_type VARCHAR(20) NOT NULL,      -- credit_card, boleto, voucher, debit_card, not_defined
  payment_installments INT NOT NULL,      -- nº de cuotas
  payment_value DECIMAL(10,2) NOT NULL    -- importe del pago
);

LOAD DATA LOCAL INFILE 'RUTA_DEL_PROYECTO/data/raw/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- Comprobación 1: ¿es única la pareja (order_id, payment_sequential)?
-- Resultado: 103886 filas, 99440 pedidos distintos, 103886 combinaciones distintas.
--            order_id se repite, la pareja no. Coincide con (Import-Csv archivo).Count.
SELECT COUNT(*) AS filas,
       COUNT(DISTINCT order_id) AS pedidos_distintos,
       COUNT(DISTINCT order_id, payment_sequential) AS combinaciones_distintas
FROM order_payments;

-- Comprobación 2: pagos cuyo pedido no existe en orders
-- Resultado: 0.
SELECT COUNT(*) AS huerfanos_pedido
FROM order_payments p
LEFT JOIN orders o ON o.order_id = p.order_id
WHERE o.order_id IS NULL;

-- Comprobación 3: tipos de pago
-- Resultado: credit_card 76795, boleto 19784, voucher 5775,
--            debit_card 1529, not_defined 3.
SELECT payment_type, COUNT(*) AS pagos
FROM order_payments
GROUP BY payment_type
ORDER BY pagos DESC;

-- Comprobación 4: pagos con importe 0 o negativo
-- Resultado: 9.
SELECT COUNT(*) AS pagos_cero
FROM order_payments
WHERE payment_value <= 0;

-- La pareja no se repite: se declara la clave primaria compuesta.
ALTER TABLE order_payments
  ADD PRIMARY KEY (order_id, payment_sequential);

-- Control de calidad A: pedidos sin ningún pago
-- Resultado: 1 pedido (bfbd0f9bdef84302105ad712db648a6c), en estado delivered.
--            Rareza sin explicar.
SELECT o.order_id, o.order_status
FROM orders o
LEFT JOIN order_payments p ON p.order_id = o.order_id
WHERE p.order_id IS NULL;

-- Control de calidad B: pagos de importe 0, por tipo
-- Resultado: 3 not_defined (todos los de ese tipo) y 6 voucher.
--            Los 6 voucher con importe 0 son una rareza sin explicar.
SELECT payment_type, COUNT(*) AS pagos
FROM order_payments
WHERE payment_value <= 0
GROUP BY payment_type;

-- Control de calidad C: pagos adicionales (segundo, tercero...), por tipo
-- Resultado: voucher 4154, credit_card 319, debit_card 52, boleto 1.
--            Los pagos adicionales son sobre todo vouchers: es coherente con que
--            un pedido se pague con varios métodos a la vez (interpretación, no
--            demostrada con estos datos).
-- Consecuencia: para conocer lo que pagó un pedido hay que sumar todos sus pagos.
SELECT payment_type, COUNT(*) AS pagos_adicionales
FROM order_payments
WHERE payment_sequential > 1
GROUP BY payment_type
ORDER BY pagos_adicionales DESC;
