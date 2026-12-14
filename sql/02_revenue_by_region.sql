-- Consulta 1: Ingresos por región
	-- Qué hace cada parte:
	-- JOIN regions y JOIN products: cruzan ventas con nombres y precios.
	-- SUM(quantity * unit_price * (1 - discount)): calcula ingreso neto.
	-- COUNT(DISTINCT sale_id): cuenta transacciones únicas.
	-- GROUP BY + ORDER BY DESC: agrupa por región y ordena de mayor a menor.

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