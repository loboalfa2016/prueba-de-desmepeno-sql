-- ============================================================
-- DML - Data Manipulation Language (INSERT)
-- Description: Inserts cleaned and normalized data into the
-- EcoMarket Riwi database, resolving all inconsistencies
-- found in the original Excel file.
-- ============================================================

-- 1. Cities (9 unique cities after cleaning)
INSERT INTO eco_city (city_name) VALUES
    ('Bogotá'),
    ('Medellín'),
    ('Cali'),
    ('Barranquilla'),
    ('Cartagena'),
    ('Bucaramanga'),
    ('Pereira'),
    ('Manizales'),
    ('Cúcuta');

-- 2. Clients (9 unique clients after cleaning)
INSERT INTO eco_client (client_name) VALUES
    ('SuperMax'),
    ('FreshMart'),
    ('MiniShop'),
    ('EcoStore'),
    ('MarketOne'),
    ('RetailCo'),
    ('FoodPlus'),
    ('GreenBuy'),
    ('QuickFood');

-- 3. Categories (6 unique categories after cleaning)
INSERT INTO eco_category (category_name) VALUES
    ('Fruits'),
    ('Dairy'),
    ('Meat'),
    ('Grains'),
    ('Oils'),
    ('Vegetables');

-- 4. Products (10 unique products after cleaning)
INSERT INTO eco_product (product_name, category_id, unit_price) VALUES
    ('Apple Gala', 1, 2.50),
    ('Banana', 1, 1.20),
    ('Whole Milk', 2, 3.80),
    ('Chicken Breast', 3, 6.50),
    ('Rice 1kg', 4, 2.00),
    ('Olive Oil', 5, 8.90),
    ('Eggs x12', 2, 4.20),
    ('Tomato', 6, 1.80),
    ('Lettuce', 6, 1.10),
    ('Pasta', 4, 2.30);

-- 5. Distribution Centers (6 unique centers after cleaning)
-- Bogotá=1, Medellín=2, Cali=3, Barranquilla=4, Pereira=7, Bucaramanga=6
INSERT INTO eco_distribution_center (dc_name, city_id) VALUES
    ('Center North', 1),
    ('Center West', 2),
    ('South Hub', 3),
    ('Coast DC', 4),
    ('Coffee DC', 7),
    ('East Hub', 6);

-- 6. Orders (10 unique orders, taking the first occurrence of each pair)
INSERT INTO eco_order (order_id, client_id, city_id, order_date) VALUES
    ('O1001', 1, 1, '2026-05-01'),
    ('O1003', 2, 2, '2026-05-02'),
    ('O1005', 3, 3, '2026-05-04'),
    ('O1007', 1, 4, '2026-05-06'),
    ('O1009', 4, 5, '2026-05-08'),
    ('O1011', 5, 6, '2026-05-10'),
    ('O1013', 6, 7, '2026-05-12'),
    ('O1015', 7, 8, '2026-05-14'),
    ('O1017', 8, 1, '2026-05-16'),
    ('O1019', 9, 9, '2026-05-18');

-- 7. Order Details (10 detail rows, one per order)
-- Apple Gala=1, Banana=2, Whole Milk=3, Chicken Breast=4,
-- Rice 1kg=5, Olive Oil=6, Eggs x12=7, Tomato=8, Lettuce=9, Pasta=10
INSERT INTO eco_order_detail (order_id, product_id, quantity, unit_price) VALUES
    ('O1001', 1, 10, 2.50),
    ('O1003', 2, 20, 1.20),
    ('O1005', 3, 12, 3.80),
    ('O1007', 4, 25, 6.50),
    ('O1009', 5, 30, 2.00),
    ('O1011', 6, 6, 8.90),
    ('O1013', 7, 14, 4.20),
    ('O1015', 8, 22, 1.80),
    ('O1017', 9, 11, 1.10),
    ('O1019', 10, 19, 2.30);

-- 8. Inventory (current stock after all orders, by product and distribution center)
-- Center North=1, Center West=2, South Hub=3, Coast DC=4, Coffee DC=5, East Hub=6
INSERT INTO eco_inventory (product_id, dc_id, stock) VALUES
    (1, 1, 95),
    (2, 2, 165),
    (3, 3, 52),
    (4, 4, 60),
    (5, 4, 182),
    (6, 6, 36),
    (7, 5, 81),
    (8, 5, 104),
    (9, 1, 43),
    (10, 6, 127);
