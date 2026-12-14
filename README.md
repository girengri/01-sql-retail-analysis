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
- Región líder y producto estrella según Consulta 1 y 2.
- Diferencia de ticket promedio entre Nuevo y Recurrente según Consulta 3.
- **Recomendación:** enfocar campañas en la región líder y diseñar estrategia de segunda compra para elevar ticket de clientes nuevos.

## 🎓 6. Observación Honesta
Dataset simulado de 41 registros; conclusiones ilustrativas. Aprendizaje clave: `ROW_NUMBER() OVER (PARTITION BY ...)` para rankings y `CASE WHEN` para segmentación.