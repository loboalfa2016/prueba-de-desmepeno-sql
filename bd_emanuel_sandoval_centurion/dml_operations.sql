-- ============================================================
-- DML Operations (INSERT, UPDATE, DELETE)
-- Description: Demonstrates data manipulation with referential
-- integrity constraints.
-- ============================================================

-- -------------------------------------------------------
-- INSERT: Register a new client with an associated order
-- New client: "OrganicMarket" from Bogotá
-- Order: 12 units of Lettuce at $1.10 on 2026-06-01
-- -------------------------------------------------------
BEGIN;

INSERT INTO eco_client (client_name) VALUES ('OrganicMarket');

INSERT INTO eco_order (order_id, client_id, city_id, order_date)
VALUES (
    'O1021',
    (SELECT client_id FROM eco_client WHERE client_name = 'OrganicMarket'),
    (SELECT city_id FROM eco_city WHERE city_name = 'Bogotá'),
    '2026-06-01'
);

INSERT INTO eco_order_detail (order_id, product_id, quantity, unit_price)
VALUES (
    'O1021',
    (SELECT product_id FROM eco_product WHERE product_name = 'Lettuce'),
    12,
    1.10
);

-- Update inventory (decrease stock)
UPDATE eco_inventory
SET stock = stock - 12
WHERE product_id = (SELECT product_id FROM eco_product WHERE product_name = 'Lettuce')
  AND dc_id = (SELECT dc_id FROM eco_distribution_center WHERE dc_name = 'Center North');

COMMIT;

-- -------------------------------------------------------
-- UPDATE: Modify a distribution center's information
-- Change "Coffee DC" to "Coffee Distribution Hub" in Pereira
-- -------------------------------------------------------
UPDATE eco_distribution_center
SET dc_name = 'Coffee Distribution Hub'
WHERE dc_name = 'Coffee DC';

-- -------------------------------------------------------
-- DELETE: Remove a product that has no associated orders
-- First, insert a product without orders so we can delete it
-- -------------------------------------------------------
INSERT INTO eco_product (product_name, category_id, unit_price)
VALUES ('Brown Sugar', 4, 1.50);

SELECT 'Product added: Brown Sugar. Now deleting it...' AS info;

-- Delete from inventory first (respect FK constraint)
DELETE FROM eco_inventory
WHERE product_id = (SELECT product_id FROM eco_product WHERE product_name = 'Brown Sugar');

-- Now delete the product (no orders reference it)
DELETE FROM eco_product
WHERE product_name = 'Brown Sugar';

-- Verify the deletion
SELECT product_id, product_name FROM eco_product;

-- -------------------------------------------------------
-- CONSTRAINT VIOLATIONS: Demonstrating that integrity
-- constraints PREVENT invalid operations.
-- Each test runs inside a transaction that is rolled back
-- so the database remains unchanged.
-- -------------------------------------------------------

-- Test 1: FK violation - Delete a product that HAS orders
BEGIN;
    DELETE FROM eco_product WHERE product_id = 1;
ROLLBACK;

-- Test 2: FK violation - Insert order with non-existent client
BEGIN;
    INSERT INTO eco_order (order_id, client_id, city_id, order_date)
    VALUES ('O1999', 999, 1, '2026-07-01');
ROLLBACK;

-- Test 3: CHECK violation - Insert product with negative price
BEGIN;
    INSERT INTO eco_product (product_name, category_id, unit_price)
    VALUES ('Invalid Product', 1, -10.00);
ROLLBACK;

-- Test 4: UNIQUE violation - Insert duplicate client name
BEGIN;
    INSERT INTO eco_client (client_name) VALUES ('SuperMax');
ROLLBACK;

-- Test 5: CHECK violation - Insert order detail with zero quantity
BEGIN;
    INSERT INTO eco_order_detail (order_id, product_id, quantity, unit_price)
    VALUES ('O1001', 1, 0, 2.50);
ROLLBACK;
