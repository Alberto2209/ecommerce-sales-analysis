# Decisiones de análisis

## Periodo analizado: 2017-01 a 2018-08
- 2016-09 a 2016-12: casi sin actividad (4, 324, 0 y 1 pedidos en total). Excluido.
- 2016-11 no aparece en el dataset.
- 2018-09 y 2018-10: 16 y 4 pedidos, ninguno entregado. Excluido.
- 2018-08 se mantiene, pero puede estar algo incompleto (47 pedidos shipped y 23 invoiced).
- No se conoce el motivo de la poca actividad en esos meses (causa sin determinar).

## Qué cuenta como venta
- Solo pedidos con estado delivered: 96478 de 99441 (97 %).
- Quedan fuera canceled, unavailable, shipped, invoiced, processing, created y approved.
- Decisión revisable.

## Ingresos
- Ingresos = suma de order_items.price, sin envío (freight_value).
- Ticket medio = ingresos entre número de pedidos distintos.
- Un pedido con varios productos ocupa varias filas en order_items, por eso se cuenta con COUNT(DISTINCT order_id).

## Categorías
- Se usa el nombre en inglés de product_category_translation.
- Dos categorías no estaban en el CSV de traducción y se añadieron a mano:
  pc_gamer (se deja igual) y portateis_cozinha_e_preparadores_de_alimentos
  (traducción propia: portable_kitchen_food_preparers, no viene del dataset).
- Los productos sin categoría se agrupan como "sin_categoria".
- La columna pedidos por categoría no se puede sumar: un pedido con productos de varias categorías cuenta en cada una.

## Entregas
- Tarde = fecha de entrega al cliente posterior a la fecha estimada, comparando solo el día (sin la hora).
- Solo pedidos delivered con fecha de entrega informada (8 delivered no la tienen y quedan fuera).

## Satisfacción
- Nota de un pedido = media de sus reseñas (547 pedidos tienen más de una).
- Pedidos sin reseña, excluidos del cálculo.
- Nota baja = nota del pedido igual o menor que 2.

## Fuera de alcance
- Análisis de clientes que repiten (customer_unique_id): no se hace en esta versión.
- No se analizan pagos ni geolocalización.