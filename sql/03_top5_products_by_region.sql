-- Consulta 2: Top 5 productos por región (CTE + Window Function)
	-- Qué hace cada parte:
		-- CTE product_revenue: agrega ingresos por región y producto.
		-- ROW_NUMBER() OVER (PARTITION BY region_name ORDER BY revenue DESC): numera del 1 al N reiniciando en cada región.
		-- WHERE rn <= 5: filtra el top 5 por región.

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