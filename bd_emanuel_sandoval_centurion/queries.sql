-- ============================================================
-- Business Queries for EcoMarket Riwi
-- These queries address real business needs.
-- ============================================================

-- -------------------------------------------------------
-- Query 1: Available inventory by product
-- Business need: As head of supply, I need to know current
-- stock levels to plan new purchases.
-- -------------------------------------------------------
SELECT
    p.product_name,
    SUM(i.stock) AS total_stock
FROM eco_product p
LEFT JOIN eco_inventory i ON p.product_id = i.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_stock DESC;

-- -------------------------------------------------------
-- Query 2: Order history by city
-- Business need: As commercial director, I need to know
-- which cities generate the highest order volume.
-- -------------------------------------------------------
SELECT
    c.city_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(od.quantity) AS total_units,
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM eco_city c
JOIN eco_order o ON c.city_id = o.city_id
JOIN eco_order_detail od ON o.order_id = od.order_id
GROUP BY c.city_id, c.city_name
ORDER BY total_orders DESC;

-- -------------------------------------------------------
-- Query 3: Total sold by category
-- Business need: As financial manager, I need to identify
-- which categories generate the most revenue.
-- -------------------------------------------------------
SELECT
    cat.category_name,
    COUNT(DISTINCT od.order_detail_id) AS total_sales,
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM eco_category cat
JOIN eco_product p ON cat.category_id = p.category_id
JOIN eco_order_detail od ON p.product_id = od.product_id
GROUP BY cat.category_id, cat.category_name
ORDER BY total_revenue DESC;

-- -------------------------------------------------------
-- Query 4: Products with lowest inventory
-- Business need: As logistics coordinator, I need to know
-- which products are close to running out.
-- -------------------------------------------------------
SELECT
    p.product_name,
    SUM(i.stock) AS total_stock
FROM eco_product p
JOIN eco_inventory i ON p.product_id = i.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(i.stock) < 60
ORDER BY total_stock ASC;

-- -------------------------------------------------------
-- Query 5: Clients with the most orders
-- Business need: As commercial director, I need to identify
-- the most active clients.
-- -------------------------------------------------------
SELECT
    cl.client_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(od.quantity * od.unit_price) AS total_spent
FROM eco_client cl
JOIN eco_order o ON cl.client_id = o.client_id
JOIN eco_order_detail od ON o.order_id = od.order_id
GROUP BY cl.client_id, cl.client_name
ORDER BY total_orders DESC, total_spent DESC;

-- -------------------------------------------------------
-- Query 6: Economic value of inventory by distribution center
-- Business need: As general manager, I need to know the
-- value of inventory stored at each logistics center.
-- -------------------------------------------------------
SELECT
    dc.dc_name,
    c.city_name,
    SUM(i.stock * p.unit_price) AS inventory_value
FROM eco_distribution_center dc
JOIN eco_city c ON dc.city_id = c.city_id
JOIN eco_inventory i ON dc.dc_id = i.dc_id
JOIN eco_product p ON i.product_id = p.product_id
GROUP BY dc.dc_id, dc.dc_name, c.city_name
ORDER BY inventory_value DESC;
