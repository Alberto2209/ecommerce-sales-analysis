# Diccionario de datos

Filas = las cargadas en MySQL. Claves comprobadas con COUNT frente a COUNT DISTINCT.

| Archivo | Columnas | Una fila = un... | Clave | Filas |
|---|---|---|---|---|
| product_category_name_translation.csv | product_category_name, product_category_name_english | Una categoría de producto con su traducción al inglés | product_category_name | 71 |
| olist_products_dataset.csv | product_id, product_category_name, product_name_lenght, product_description_lenght, product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm | Un producto y sus características, sobre todo físicas. Nota: `lenght` está mal escrito en el origen | product_id | 32951 |
| olist_customers_dataset.csv | customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state | Un cliente tal como aparece en un pedido. `customer_unique_id` identifica a la persona y se repite entre pedidos | customer_id | 99441 |
| olist_sellers_dataset.csv | seller_id, seller_zip_code_prefix, seller_city, seller_state | Un vendedor | seller_id | 3095 |
| olist_orders_dataset.csv | order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at, order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date | Un pedido | order_id | 99441 |
| olist_order_items_dataset.csv | order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value | Una línea de producto dentro de un pedido | (order_id, order_item_id) | 112650 |
| olist_order_payments_dataset.csv | order_id, payment_sequential, payment_type, payment_installments, payment_value | Un pago de un pedido (un pedido puede tener varios) | (order_id, payment_sequential) | 103886 |
| olist_order_reviews_dataset.csv | review_id, order_id, review_score, review_comment_title, review_comment_message, review_creation_date, review_answer_timestamp | Una reseña asociada a un pedido | (review_id, order_id) | 99224 |
| olist_geolocation_dataset.csv | geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state | Un punto de coordenadas asociado a un código postal (un mismo código tiene muchas filas) | Ninguna (se repite el prefijo) | 1000163 |