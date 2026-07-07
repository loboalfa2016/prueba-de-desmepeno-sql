-- ============================================================
-- EXTRA: Views and Stored Procedure (+20 pts)
-- Description: Two analytical views and one stored procedure
-- for client queries.
-- ============================================================

-- -------------------------------------------------------
-- View 1: Top selling categories by revenue
-- Commercial analysis: shows total revenue per category
-- -------------------------------------------------------
CREATE OR REPLACE VIEW v_top_selling_categories AS
SELECT
    cat.category_name,
    COUNT(DISTINCT od.order_detail_id) AS total_sales,
    SUM(od.quantity * od.unit_price) AS total_revenue,
    RANK() OVER (ORDER BY SUM(od.quantity * od.unit_price) DESC) AS revenue_rank
FROM eco_category cat
JOIN eco_product p ON cat.category_id = p.category_id
JOIN eco_order_detail od ON p.product_id = od.product_id
GROUP BY cat.category_id, cat.category_name;

-- -------------------------------------------------------
-- View 2: Client order summary
-- Commercial analysis: shows order count and total spent
-- per client, including their city
-- -------------------------------------------------------
CREATE OR REPLACE VIEW v_client_order_summary AS
SELECT
    cl.client_id,
    cl.client_name,
    c.city_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(od.quantity * od.unit_price), 0) AS total_spent,
    AVG(od.quantity * od.unit_price) AS avg_order_value
FROM eco_client cl
LEFT JOIN eco_order o ON cl.client_id = o.client_id
LEFT JOIN eco_city c ON o.city_id = c.city_id
LEFT JOIN eco_order_detail od ON o.order_id = od.order_id
GROUP BY cl.client_id, cl.client_name, c.city_name;

-- -------------------------------------------------------
-- Stored Procedure: Get clients
-- If a client ID is provided, returns that specific client.
-- If NULL is provided, returns all clients.
-- -------------------------------------------------------
CREATE OR REPLACE FUNCTION sp_get_clients(p_client_id INT DEFAULT NULL)
RETURNS TABLE (
    client_id SMALLINT,
    client_name VARCHAR,
    total_orders BIGINT,
    total_spent NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_client_id IS NULL THEN
        RETURN QUERY
        SELECT
            cl.client_id,
            cl.client_name::VARCHAR,
            COUNT(DISTINCT o.order_id)::BIGINT AS total_orders,
            COALESCE(SUM(od.quantity * od.unit_price), 0)::NUMERIC AS total_spent
        FROM eco_client cl
        LEFT JOIN eco_order o ON cl.client_id = o.client_id
        LEFT JOIN eco_order_detail od ON o.order_id = od.order_id
        GROUP BY cl.client_id, cl.client_name
        ORDER BY cl.client_id;
    ELSE
        RETURN QUERY
        SELECT
            cl.client_id,
            cl.client_name::VARCHAR,
            COUNT(DISTINCT o.order_id)::BIGINT AS total_orders,
            COALESCE(SUM(od.quantity * od.unit_price), 0)::NUMERIC AS total_spent
        FROM eco_client cl
        LEFT JOIN eco_order o ON cl.client_id = o.client_id
        LEFT JOIN eco_order_detail od ON o.order_id = od.order_id
        WHERE cl.client_id = p_client_id
        GROUP BY cl.client_id, cl.client_name;
    END IF;
END;
$$;

-- Usage examples:
-- SELECT * FROM sp_get_clients(NULL);   -- Returns all clients
-- SELECT * FROM sp_get_clients(1);      -- Returns client with ID 1
