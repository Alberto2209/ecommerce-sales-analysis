# Calidad de datos y limitaciones

Este registro recoge anomalías observadas durante la carga y el análisis del dataset de Olist. Las cifras corresponden a las comprobaciones documentadas en el proyecto; no implican que se haya determinado la causa de cada anomalía.

## Pedidos y fechas

- Hay **8 pedidos `delivered` sin fecha de entrega al cliente** y **6 pedidos `canceled` que sí tienen fecha de entrega**. Los ocho primeros no entran en las métricas de puntualidad ni en la comparación de satisfacción, que requieren fecha de entrega. El estado y las fechas del origen se conservan; no se imputan.
- En la tabla `orders` hay **160 pedidos sin aprobación**, **1.783 sin fecha de entrega al transportista** y **2.965 sin fecha de entrega al cliente**. Son campos de fecha diferentes; un valor ausente no permite inferir por sí solo qué ocurrió.
- La tabla `order_items` no contiene líneas para **775 pedidos**: 603 `unavailable`, 164 `canceled`, 5 `created`, 2 `invoiced` y 1 `shipped`. Que algunos pedidos `invoiced` o `shipped` no tengan líneas es una rareza del origen. No generan ingresos en el análisis porque no hay líneas de producto que sumar.
- Aproximadamente **461 pedidos cancelados sí tienen líneas**. Se excluyen de los ingresos al aplicar el filtro `order_status = 'delivered'`.
- Se identificó **1 pedido `delivered` sin pago asociado** (`bfbd0f9bdef84302105ad712db648a6c`). Los pagos están fuera del alcance de las preguntas de negocio de esta versión.

## Pagos y reseñas

- Hay **9 registros de pago con importe cero**: 3 de tipo `not_defined` y 6 de tipo `voucher`.
- Los pagos con `payment_sequential > 1` son principalmente `voucher` (4.154 registros), además de 319 `credit_card`, 52 `debit_card` y 1 `boleto`. Un mismo pedido puede tener varios registros de pago; no se deben contar como pedidos distintos.
- **547 pedidos tienen más de una reseña** (551 reseñas adicionales). Además, **789 `review_id` aparecen en más de una fila**, aunque la pareja `(review_id, order_id)` no se repite; un mismo identificador de reseña puede figurar en pedidos distintos. Por eso el análisis calcula primero la media de las reseñas de cada pedido y después promedia por pedido, en vez de dar el mismo peso a cada fila de reseña.

## Productos y categorías

- **610 productos no tienen categoría** y **610 no tienen fotos**. Se comprobó con los CSV locales que son exactamente el mismo conjunto de 610 productos.
- La columna `product_name_lenght` y `product_description_lenght` aparece mal escrita en el origen. Se conserva su nombre original para no romper la correspondencia con el dataset.
- Faltaban dos categorías en el archivo de traducción y se añadieron en la tabla de traducción durante la preparación: `pc_gamer` (se dejó igual) y `portateis_cozinha_e_preparadores_de_alimentos` (traducción propia: `portable_kitchen_food_preparers`). Esta última no es una traducción proporcionada por el dataset.

## Geolocalización y relaciones

- La tabla de geolocalización tiene **1.000.163 filas**, pero no una clave única por prefijo postal: contiene múltiples coordenadas para un mismo prefijo. No debe unirse directamente a otras tablas esperando una relación uno a uno.
- **157 prefijos postales de clientes** no encontraron coincidencia de geolocalización en las comprobaciones realizadas. Se consideran una limitación de cobertura del dataset, no una razón para eliminar clientes.
- En las relaciones principales se documentaron cero huérfanos para pedidos-clientes, líneas-pedidos, líneas-vendedores, líneas-productos, pagos-pedidos y reseñas-pedidos.

## Efecto en las métricas

- Ventas significa pedidos `delivered` del periodo **2017-01 a 2018-08**. Los meses extremos con actividad escasa o incompleta se excluyen según `docs/decisiones.md`.
- Los ingresos suman `order_items.price` y excluyen el envío (`freight_value`). Se usan pedidos distintos para calcular el ticket medio.
- La puntualidad compara solo la fecha (no la hora) de entrega con la fecha estimada; solo incluye pedidos entregados con fecha de entrega informada.
- Los pedidos sin reseña no entran en la nota media. La diferencia observada entre la nota de pedidos puntuales y tardíos es una asociación descriptiva, no una prueba de causalidad.
- Las cifras de esta página se contrastaron con los CSV locales y son coherentes con los controles SQL. Si se repite la carga en un MySQL nuevo, conviene revisar también las salidas de `SHOW WARNINGS`, que no quedaron documentadas en todas las cargas.
