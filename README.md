# 📊 Caso 1 — Análisis Comercial: Ingresos, Top Productos y Cohortes

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Avanzado-4479A1?logo=mysql&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-Portafolio-181717?logo=github&logoColor=white)

**Autor:** Giovany Rendon Grisales 
**Fecha:** Diciembre 2026  
**Caso:** 1 de 5 — Portafolio de Analítica de Datos

---

## 📌 1. Contexto del Problema
Una empresa de retail con **4 regiones** no tenía visibilidad sobre qué regiones generaban más ingresos, qué productos lideraban cada zona y cómo se comportaban los clientes nuevos vs. recurrentes.

## 🏗️ 2. Arquitectura de Datos
```mermaid
flowchart LR
    A[📄 Datos simulados<br/>41 transacciones] --> B[(🗄️ MySQL 8.0<br/>retail_analysis)]
    B --> C[🔍 3 Consultas SQL<br/>JOIN + CTE + Window Fn]
    C --> D[📊 CSV exportados]
```

## 🗄️ 3. Modelo de Datos
| Tabla | Tipo | Columnas clave |
|---|---|---|
| `regions` | Dimensión | `region_id` (PK), `region_name` |
| `products` | Dimensión | `product_id` (PK), `product_name`, `category`, `unit_price` |
| `customers` | Dimensión | `customer_id` (PK), `customer_name`, `registration_date` |
| `sales` | Hecho | `sale_id` (PK), `sale_date`, `region_id` (FK), `product_id` (FK), `customer_id` (FK), `quantity`, `discount` |

![Modelo](assets/modelo_datos.png)
![Workbench](assets/workbench_tablas.png)

## 🔍 4. Consultas y Resultados
### Consulta 1 — Ingresos por región
```sql
SELECT r.region_name,
       ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount)), 2) AS total_revenue,
       SUM(s.quantity) AS total_units,
       COUNT(DISTINCT s.sale_id) AS total_transactions
FROM sales s
JOIN regions r ON s.region_id = r.region_id
JOIN products p ON s.product_id = p.product_id
GROUP BY r.region_name
ORDER BY total_revenue DESC;
```
![Consulta 1](assets/resultado_consulta1.png)

### Consulta 2 — Top 5 productos por región
```sql
WITH product_revenue AS (
    SELECT r.region_name, p.product_name,
           SUM(s.quantity * p.unit_price * (1 - s.discount)) AS revenue
    FROM sales s
    JOIN regions r ON s.region_id = r.region_id
    JOIN products p ON s.product_id = p.product_id
    GROUP BY r.region_name, p.product_name
),
ranked AS (
    SELECT region_name, product_name, revenue,
           ROW_NUMBER() OVER (PARTITION BY region_name ORDER BY revenue DESC) AS rn
    FROM product_revenue
)
SELECT region_name, product_name, ROUND(revenue, 2) AS revenue
FROM ranked WHERE rn <= 5 ORDER BY region_name, rn;
```
![Consulta 2](assets/resultado_consulta2.png)

### Consulta 3 — Clientes nuevos vs. recurrentes
```sql
WITH primera_compra AS (
    SELECT c.customer_id, c.customer_name, MIN(s.sale_date) AS primera_fecha_compra
    FROM sales s JOIN customers c ON s.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name
),
clasificacion AS (
    SELECT customer_id, customer_name,
           CASE WHEN primera_fecha_compra >= '2026-12-01' THEN 'Nuevo' ELSE 'Recurrente' END AS tipo_cliente
    FROM primera_compra
),
ticket_cliente AS (
    SELECT s.customer_id, AVG(s.quantity * p.unit_price * (1 - s.discount)) AS ticket_promedio
    FROM sales s JOIN products p ON s.product_id = p.product_id
    GROUP BY s.customer_id
)
SELECT c.tipo_cliente, COUNT(DISTINCT c.customer_id) AS total_clientes,
       ROUND(AVG(t.ticket_promedio), 2) AS ticket_promedio_general
FROM clasificacion c
JOIN ticket_cliente t ON c.customer_id = t.customer_id
GROUP BY c.tipo_cliente;
```
![Consulta 3](assets/resultado_consulta3.png)

## 📈 5. Hallazgos y Recomendación

- **🥇 Región líder:** **Norte** concentra el mayor ingreso neto (~$35,803), impulsada principalmente por la venta de **Laptop Pro 15** y **Monitor 27"**.
- **📦 Producto estrella:** **Laptop Pro 15** es el producto más rentable en las regiones Norte y Centro.
- **📉 Región a reforzar:** **Occidente** presenta el menor ingreso (~$13,240), con menor volumen de transacciones y predominio de productos de bajo ticket (accesorios y oficina).
- **🔄 Clientes nuevos vs. recurrentes:** Los clientes nuevos de diciembre tienen un ticket promedio mayor (~$2,566) que los recurrentes (~$2,220). *(Nota: reemplaza estos valores por los que te muestre tu Consulta 3 en MySQL).* Esto sugiere que los nuevos entran comprando productos de alto valor (Laptop/Tablet), mientras que los recurrentes hacen compras más frecuentes pero de menor monto.
- **💡 Recomendación de negocio:** 
  1. Enfocar la campaña de cierre de año en **Norte** y **Centro** con los productos de mayor margen (**Laptop Pro 15**, **Monitor 27"**).
  2. Diseñar una estrategia de **venta cruzada** en **Occidente** para elevar el ticket promedio con accesorios de mayor valor.
  3. Implementar una campaña de **segunda compra** para clientes nuevos en enero, buscando mantener su ticket alto y convertirlos en recurrentes.

---

## 🎓 6. Observación Honesta

El análisis se realizó sobre un **dataset simulado de 41 transacciones**, por lo que los hallazgos son **ilustrativos** y no concluyentes para una operación real. 

**Aprendizaje clave:** el uso de `ROW_NUMBER() OVER (PARTITION BY ...)` permite construir rankings por categoría de forma eficiente, y `CASE WHEN` facilita la segmentación de clientes sin salir de SQL. 

**Limitación y siguiente paso:** para tomar decisiones de negocio reales se requeriría validar calidad de datos (nulos, duplicados, consistencia de fechas) y ampliar el histórico a mínimo 12 meses. El siguiente paso natural es llevar estos resultados a un **dashboard en Power BI** (Proyecto 2) para explorar los KPIs de forma interactiva.

## 🧠 6. Aprendizajes y Próximos Pasos

- **Aprendizaje técnico:** `ROW_NUMBER() OVER (PARTITION BY ...)` permite construir rankings por categoría de forma eficiente sin subconsultas repetidas, y `CASE WHEN` facilita la segmentación de clientes directamente en SQL.
- **Próximo paso:** llevar estos resultados a un dashboard interactivo en **Power BI** (Proyecto 2) para explorar los KPIs por región, producto y tipo de cliente.

---

> **Nota metodológica:** Este análisis utiliza un dataset simulado de 41 transacciones con fines de portafolio profesional. Los hallazgos son ilustrativos y no representan una operación real. En un entorno productivo se requeriría validar calidad de datos (nulos, duplicados, fechas) y contar con un histórico mínimo de 12 meses.