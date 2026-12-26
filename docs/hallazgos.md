# Hallazgos

**Periodo:** enero de 2017–agosto de 2018. **Alcance:** solo pedidos `delivered`. **Ingresos:** suma de `order_items.price`, excluido el envío.
Reglas completas en docs/decisiones.md.

## Página Overview

La página resumen reúne las cifras globales del periodo: ingresos, pedidos, ticket medio, porcentaje de entregas tardías y valoración media. Los gráficos mensuales permiten comparar volumen de pedidos, ingresos, ticket medio y puntualidad en una sola vista.

## 1. Evolución de ventas
- Los pedidos pasan de 750 (ene 2017) a 7069 (ene 2018): el crecimiento viene del volumen.
- El ticket medio se mantiene entre 124 y 149, sin tendencia clara.
- Pico en noviembre de 2017: 7289 pedidos y 987.765 de ingresos. Causa sin determinar.
- En 2018 se estabiliza en 6000-7000 pedidos al mes. Los ingresos bajan desde junio de 2018. Causa sin determinar.
- Consulta: sql/10_ventas_mensuales.sql

## Página Sales

Sales recoge ingresos y pedidos por mes, las categorías que concentran más ingresos y los vendedores con mayor facturación dentro del periodo.

## 2. Categorías y vendedores
- Ingresos totales del periodo: 13.181.027,13.
- Las 10 categorías con más ingresos suman el 62,5 % (suma de los porcentajes de la consulta).
- Primeras: health_beauty (9,3 %), watches_gifts (8,8 %), bed_bath_table (7,8 %).
- 2945 vendedores con ventas. Los 10 mayores generan el 13,3 %: ingresos poco concentrados en vendedores.
- Consulta: sql/11_categorias_vendedores.sql

## Página Delivery

Delivery separa pedidos entregados a tiempo y tarde, muestra el porcentaje de retrasos por mes y compara los días reales de entrega con el plazo estimado.

## 3. Entregas
- 96203 pedidos con fecha de entrega. 6531 llegan tarde (6,8 %).
- Tiempo medio hasta la entrega: 12,5 días. Plazo prometido medio: 24,3 días.
- Meses con más retrasos: nov 2017 (12,4 %), feb 2018 (14,1 %) y mar 2018 (19,0 %). Causa sin determinar.
- Consulta: sql/12_entregas.sql

## Página Satisfaction

Satisfaction analiza la distribución de reseñas y la valoración media general, puntual y tardía. Se trabaja a nivel de pedido para evitar que varios comentarios de una misma compra pesen más que un pedido con una sola reseña.

## 4. Satisfacción
- 95560 de 96203 pedidos (99,3 %) tienen reseña.
- Nota media 4,16. El 12,8 % de los pedidos tiene nota 2 o menos.
- Pedidos a tiempo: nota media 4,29 (89182 pedidos). Pedidos tarde: 2,27 (6378 pedidos).
- Los meses con más retrasos (nov 2017, feb y mar 2018) tienen las notas más bajas (3,99, 3,88 y 3,81), frente a 4,2-4,3 en meses con pocos retrasos.
- Es una asociación, no una prueba de causa: los datos no demuestran que el retraso sea el motivo.
- Consulta: sql/13_satisfaccion.sql

## Limitaciones
- Los 775 pedidos sin líneas de producto no entran en los ingresos.
- Solo se cuentan pedidos entregados; los cancelados con líneas de producto quedan fuera.
- Causas de los picos y de los meses con más retrasos: sin determinar con estos datos.