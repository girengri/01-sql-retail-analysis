-- Consulta 3: Clientes nuevos vs. recurrentes + ticket promedio
	-- Qué hace cada parte:
		-- MIN(sale_date): fecha de primera compra por cliente.
        -- CASE WHEN: si la primera compra es desde dic-2026 → Nuevo; si no → Recurrente.
        -- AVG(...): ticket promedio por cliente.
        -- SELECT final: cuenta clientes por tipo y promedio general del ticket.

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