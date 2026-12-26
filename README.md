# E-commerce Sales Analysis

Análisis de ventas, entregas y satisfacción de clientes del **Brazilian E-Commerce Public Dataset by Olist**, realizado con **MySQL**, **SQL** y **Power BI** como proyecto de portfolio de Data Analyst.

## Dashboard de Power BI

### Overview
![Página Overview](images/OVERVIEW.png)

### Sales
![Página Sales](images/SALES.png)

### Delivery
![Página Delivery](images/DELIVERY.png)

### Satisfaction
![Página Satisfaction](images/SATISFACTION.png)

Archivos: [`docs/analisis-ecommerce.pbix`](docs/analisis-ecommerce.pbix) y exportación en PDF [`docs/analisis-ecommerce.pdf`](docs/analisis-ecommerce.pdf).

## Preguntas de negocio

1. ¿Cómo evolucionan los pedidos, los ingresos y el ticket medio?
2. ¿Qué categorías y vendedores generan más ingresos?
3. ¿Qué proporción de pedidos se entrega tarde?
4. ¿Cómo se relacionan los retrasos con las valoraciones de los clientes?

## Hallazgos principales

- Periodo analizado: enero de 2017–agosto de 2018; solo pedidos `delivered`.
- Ingresos (suma del precio de los productos, sin envío): **13.181.027,13**.
- Los ingresos crecen con el volumen de pedidos; el ticket medio mensual oscila entre 124 y 149, sin una tendencia clara.
- Las diez categorías principales representan el 62,5 % de los ingresos. Lideran `health_beauty`, `watches_gifts` y `bed_bath_table`.
- De 96.203 pedidos entregados con fecha de entrega, 6.531 (6,8 %) llegaron tarde.
- La valoración media por pedido es 4,16/5. Los pedidos a tiempo promedian 4,29 y los tardíos 2,27. Es una asociación; el análisis no demuestra causalidad.

El detalle, las definiciones y las limitaciones están en [`docs/hallazgos.md`](docs/hallazgos.md), [`docs/decisiones.md`](docs/decisiones.md) y [`docs/calidad_datos.md`](docs/calidad_datos.md).

## Herramientas y contenido

| Herramienta | Uso |
|---|---|
| MySQL 8 (Workbench) | Carga, validación y consultas SQL del análisis |
| Power BI Desktop | Modelo de datos, medidas DAX y dashboard interactivo |

```text
ecommerce-sales-analysis/
├── data/
│   ├── README.md
│   └── raw/                 # CSV originales, no versionados
├── docs/
│   ├── analisis-ecommerce.pbix
│   ├── analisis-ecommerce.pdf
│   ├── calidad_datos.md
│   ├── decisiones.md
│   ├── diccionario_datos.md
│   └── hallazgos.md
├── images/
│   ├── OVERVIEW.png
│   ├── SALES.png
│   ├── DELIVERY.png
│   └── SATISFACTION.png
└── sql/
    ├── carga/               # scripts 01–09
    └── analisis/           # consultas 10–13
```

## Estado del proyecto

- SQL completo: carga y validación de las nueve tablas y consultas de análisis.
- Power BI completo: dashboard interactivo con las páginas Overview, Sales, Delivery y Satisfaction.

## Datos

Los CSV no se incluyen en Git. Descarga el Brazilian E-Commerce Public Dataset by Olist desde [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) y coloca sus nueve archivos CSV en `data/raw/`. Consulta [`data/README.md`](data/README.md) para los nombres esperados, la licencia indicada por el publicador y el motivo por el que los datos se mantienen fuera del repositorio.

## Cómo reproducir el análisis SQL

1. Instala MySQL 8 y habilita `LOCAL INFILE` tanto en el servidor como en la conexión de Workbench si vas a cargar los CSV con `LOAD DATA LOCAL INFILE`.
2. Abre los scripts de `sql/carga` en orden numérico, del `01` al `09`. En las rutas de carga sustituye `RUTA_DEL_PROYECTO` por la ruta absoluta de esta carpeta; usa `/` como separador en las rutas SQL. El script `01` crea la base de datos `ecommerce_sales` y carga la traducción de categorías.
3. Ejecuta las consultas de `sql/analisis` en orden numérico, del `10` al `13`.
4. Contrasta los resultados con los valores documentados en `docs/hallazgos.md` y los comentarios de las consultas.

Los scripts de carga son una guía reproducible; en un entorno nuevo pueden requerir ajustes de permisos y configuración de `LOCAL INFILE`.

## Estructura y decisiones

- `docs/diccionario_datos.md`: tablas, columnas, granularidad y claves.
- `docs/decisiones.md`: filtros, definiciones y alcance.
- `docs/hallazgos.md`: respuestas a las preguntas de negocio.
- `docs/calidad_datos.md`: anomalías y limitaciones conocidas.
- `sql/carga/`: creación y carga de las nueve tablas.
- `sql/analisis/`: consultas de ventas, categorías y vendedores, entregas y satisfacción.

## Licencia y uso

El dataset se atribuye a Olist y Kaggle; consulta la ficha de Kaggle para sus condiciones (indicadas como CC BY-NC-SA 4.0). Este repositorio documenta el análisis y no redistribuye los CSV originales. La licencia del dataset no debe confundirse con una licencia de software para el código de este repositorio.
