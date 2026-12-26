# Datos de entrada

Este proyecto utiliza el **Brazilian E-Commerce Public Dataset by Olist**, publicado en Kaggle:

<https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce>

Descarga los archivos CSV del dataset y guárdalos directamente en `data/raw/`, conservando estos nombres:

- `olist_customers_dataset.csv`
- `olist_geolocation_dataset.csv`
- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_products_dataset.csv`
- `olist_sellers_dataset.csv`
- `product_category_name_translation.csv`

Los CSV originales se excluyen de Git mediante `.gitignore` para evitar subir datos voluminosos y mantener el repositorio ligero. Por tanto, clonar el repositorio **no descarga los datos**: cada persona debe obtenerlos de la fuente y aceptar sus condiciones de uso. La ficha de Kaggle indica la licencia **CC BY-NC-SA 4.0**; comprueba allí las condiciones vigentes antes de reutilizar o redistribuir los archivos.

La carpeta `data/raw/` debe contener los CSV antes de ejecutar los scripts de `sql/carga/`.
