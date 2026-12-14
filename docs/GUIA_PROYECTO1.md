# 📕 Guía Técnica — Proyecto 1: Análisis Comercial en SQL
### MySQL 8.0 + Modelado Relacional + CTEs + Window Functions

**Autor:** [Tu nombre]  
**Fecha:** Diciembre 2026  
**Versión:** 1.0  
**Repositorio:** `01-sql-retail-analysis`

---

## 📌 1. Objetivo de la Guía

Esta guía explica paso a paso cómo construir el Proyecto 1 del portafolio: un análisis comercial en MySQL que responde tres preguntas de negocio:
1. ¿Qué regiones generan más ingresos?
2. ¿Cuáles son los 5 productos más rentables en cada región?
3. ¿Cómo se comportan los clientes nuevos vs. los recurrentes en ticket promedio?

Al finalizar, debes ser capaz de replicar el proyecto sin ayuda y explicar cada línea de SQL en una entrevista técnica.

---

## ⚙️ 2. Requisitos Previos

- MySQL Workbench instalado y conectado a un servidor local **MySQL 8.0+**.
- Verificar versión:
```sql
SELECT VERSION();
```
> Si devuelve `5.7.x`, `ROW_NUMBER()` no funcionará. Actualiza a 8.0+ o usa variables de sesión.

---

## 🗄️ 3. Diseño del Modelo de Datos (Esquema Estrella)

La base `retail_analysis` tiene **4 tablas**: 3 dimensiones y 1 tabla de hechos.

### 3.1 Tabla `regions` (Dimensión)
| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `region_id` | INT | PK | Identificador único de región |
| `region_name` | VARCHAR(50) | NOT NULL | Nombre (Norte, Sur, Centro, Occidente) |

### 3.2 Tabla `products` (Dimensión)
| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `product_id` | INT | PK | Identificador único del producto |
| `product_name` | VARCHAR(100) | NOT NULL | Nombre del producto |
| `category` | VARCHAR(50) | NOT NULL | Categoría (Tecnología, Accesorios, Oficina, Muebles) |
| `unit_price` | DECIMAL(10,2) | NOT NULL | Precio unitario en moneda |

**¿Por qué `DECIMAL(10,2)` y no `FLOAT`?** Porque `FLOAT` tiene errores de precisión binaria. Para dinero siempre se usa `DECIMAL`.

### 3.3 Tabla `customers` (Dimensión)
| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `customer_id` | INT | PK | Identificador único del cliente |
| `customer_name` | VARCHAR(100) | NOT NULL | Nombre completo |
| `registration_date` | DATE | NOT NULL | Fecha de registro |

### 3.4 Tabla `sales` (Hecho)
| Columna | Tipo | Restricción | Descripción |
|---|---|---|---|
| `sale_id` | INT | PK, AUTO_INCREMENT | Identificador de la venta |
| `sale_date` | DATE | NOT NULL | Fecha de la transacción |
| `region_id` | INT | FK → regions | Región donde ocurrió |
| `product_id` | INT | FK → products | Producto vendido |
| `customer_id` | INT | FK → customers | Cliente que compró |
| `quantity` | INT | NOT NULL | Unidades vendidas |
| `discount` | DECIMAL(5,2) | DEFAULT 0 | Descuento aplicado (0 a 1) |

**¿Por qué `AUTO_INCREMENT` en `sale_id`?** Porque cada venta genera un ID automático; no lo insertamos manualmente. Sin `AUTO_INCREMENT`, MySQL lanza el **Error 1364: Field 'sale_id' doesn't have a default value**.

---

## 🔗 4. Relaciones entre Tablas

```
regions (1) ─────< (N) sales (N) >───── (1) products
                         │
                         │ (N)
                         ▼
                    (1) customers
```

- `sales.region_id → regions.region_id`: **N:1**. Una región tiene muchas ventas; una venta pertenece a una región.
- `sales.product_id → products.product_id`: **N:1**. Un producto se vende muchas veces; una venta es de un producto.
- `sales.customer_id → customers.customer_id`: **N:1**. Un cliente hace muchas compras; una venta es de un cliente.

**¿Por qué es un Modelo Estrella?** Porque la tabla de hechos (`sales`) está al centro y las dimensiones (`regions`, `products`, `customers`) alrededor. Facilita agregaciones rápidas y es el estándar en BI (Power BI, Tableau).

---

## 🔍 5. Explicación de las Consultas SQL

### Consulta 1 — Ingresos por región

```sql
SELECT 
    r.region_name,
    ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount)), 2) AS total_revenue,
    SUM(s.quantity) AS total_units,
    COUNT(DISTINCT s.sale_id) AS total_transactions
FROM sales s
JOIN regions r ON s.region_id = r.region_id
JOIN products p ON s.product_id = p.product_id
GROUP BY r.region_name
ORDER BY total_revenue DESC;
```

| Cláusula / Función | Qué hace | Por qué se usa |
|---|---|---|
| `SELECT` | Define columnas de salida | — |
| `r.region_name` | Nombre de la región | Agrupar por nombre legible |
| `ROUND(SUM(...), 2)` | Suma ingresos netos y redondea | Formato dinero (2 decimales) |
| `quantity * unit_price * (1 - discount)` | Fórmula de ingreso neto | Descuento se resta como porcentaje |
| `SUM(s.quantity)` | Total de unidades | KPI de volumen |
| `COUNT(DISTINCT s.sale_id)` | Transacciones únicas | Evita contar duplicados por JOIN |
| `JOIN regions r` | Cruza con región | Traer `region_name` |
| `JOIN products p` | Cruza con producto | Traer `unit_price` |
| `GROUP BY r.region_name` | Agrupa por región | Permite `SUM`/`COUNT` por grupo |
| `ORDER BY total_revenue DESC` | Ordena de mayor a menor | Ranking de regiones |

---

### Consulta 2 — Top 5 productos por región

```sql
WITH product_revenue AS (
    SELECT 
        r.region_name,
        p.product_name,
        SUM(s.quantity * p.unit_price * (1 - s.discount)) AS revenue
    FROM sales s
    JOIN regions r ON s.region_id = r.region_id
    JOIN products p ON s.product_id = p.product_id
    GROUP BY r.region_name, p.product_name
),
ranked AS (
    SELECT 
        region_name,
        product_name,
        revenue,
        ROW_NUMBER() OVER (PARTITION BY region_name ORDER BY revenue DESC) AS rn
    FROM product_revenue
)
SELECT region_name, product_name, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rn <= 5
ORDER BY region_name, rn;
```

| Bloque | Qué hace | Por qué se usa |
|---|---|---|
| `WITH product_revenue AS (...)` | CTE: calcula ingresos por región y producto | Agrupa antes de rankear; evita subconsultas repetidas |
| `GROUP BY r.region_name, p.product_name` | Agrupa por dos dimensiones | Base del ranking |
| `ranked AS (...)` | Segunda CTE que numera | Separa cálculo de filtro |
| `ROW_NUMBER() OVER (PARTITION BY region_name ORDER BY revenue DESC)` | Numera filas dentro de cada región | Reinicia contador por región; ordena por ingreso |
| `WHERE rn <= 5` | Filtra top 5 | Se queda con los 5 primeros de cada región |
| `ORDER BY region_name, rn` | Ordena salida final | Presentación legible |

**Diferencia clave entre funciones de ventana:**
- `ROW_NUMBER()`: asigna 1, 2, 3… siempre distinto (rompe empates arbitrariamente).
- `RANK()`: empates comparten número, salta el siguiente (1, 1, 3).
- `DENSE_RANK()`: empates comparten número, no salta (1, 1, 2).

---

### Consulta 3 — Clientes nuevos vs. recurrentes

```sql
WITH primera_compra AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        MIN(s.sale_date) AS primera_fecha_compra
    FROM sales s
    JOIN customers c ON s.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name
),
clasificacion AS (
    SELECT 
        customer_id,
        customer_name,
        CASE 
            WHEN primera_fecha_compra >= '2026-12-01' THEN 'Nuevo'
            ELSE 'Recurrente'
        END AS tipo_cliente
    FROM primera_compra
),
ticket_cliente AS (
    SELECT 
        s.customer_id,
        AVG(s.quantity * p.unit_price * (1 - s.discount)) AS ticket_promedio
    FROM sales s
    JOIN products p ON s.product_id = p.product_id
    GROUP BY s.customer_id
)
SELECT 
    c.tipo_cliente,
    COUNT(DISTINCT c.customer_id) AS total_clientes,
    ROUND(AVG(t.ticket_promedio), 2) AS ticket_promedio_general
FROM clasificacion c
JOIN ticket_cliente t ON c.customer_id = t.customer_id
GROUP BY c.tipo_cliente;
```

| Bloque | Qué hace | Por qué se usa |
|---|---|---|
| `MIN(s.sale_date)` | Fecha de primera compra por cliente | Define antigüedad del cliente |
| `CASE WHEN ... >= '2026-12-01' THEN 'Nuevo' ELSE 'Recurrente'` | Clasifica según primera compra | Regla de negocio de cohorte |
| `AVG(quantity * unit_price * (1 - discount))` | Ticket promedio por cliente | Mide valor por transacción |
| `COUNT(DISTINCT c.customer_id)` | Clientes únicos por tipo | Evita contar duplicados |
| `JOIN ticket_cliente` | Cruza clasificación con ticket | Permite comparar promedios |

---

## ⚠️ 6. Errores Comunes y Soluciones

| Error | Causa | Solución |
|---|---|---|
| `Error 1364: Field 'sale_id' doesn't have a default value` | Falta `AUTO_INCREMENT` en `sale_id` | `sale_id INT AUTO_INCREMENT PRIMARY KEY` |
| `Error 1064` en `ROW_NUMBER()` | MySQL < 8.0 | Verificar `SELECT VERSION()`; actualizar o usar variables de sesión |
| `Error 1049: Unknown database` | No se creó la BD | Ejecutar `CREATE DATABASE` y `USE` |
| Resultado con más filas de lo esperado | Falta `GROUP BY` o `COUNT` sin `DISTINCT` | Revisar agrupaciones y usar `DISTINCT` |
| Ingresos negativos o raros | `discount` mal cargado (ej. 5 en vez de 0.05) | Validar formato decimal (0 a 1) |

---

## ✅ 7. Checklist Final del Proyecto

- [ ] `SELECT VERSION();` confirma 8.0+.
- [ ] Base `retail_analysis` con 4 tablas y 41 ventas.
- [ ] Consulta 1 ejecuta y muestra 4 filas ordenadas por ingreso.
- [ ] Consulta 2 ejecuta y muestra 20 filas (4 regiones × 5 productos).
- [ ] Consulta 3 ejecuta y muestra 2 filas (Nuevo / Recurrente).
- [ ] 3 CSV exportados desde Workbench.
- [ ] Diagrama EER exportado como `assets/modelo_datos.png`.
- [ ] Capturas de resultados en `assets/`.
- [ ] README visual publicado en GitHub.
- [ ] Repo público: `01-sql-retail-analysis`.

---

*Fin de la guía. Repetir el ejercicio sin mirar el código es el mejor indicador de dominio.*