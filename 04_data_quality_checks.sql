-- 04_data_quality_checks.sql
-- Checks run before any analysis. Run each query on its own (highlight, then Execute).

USE instacart;
GO

-- Check 1: NULLs in days_since_prior_order should be exactly the first orders.
-- Expected: null_days = first_orders = 206,209 (one first order per customer).
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN days_since_prior_order IS NULL THEN 1 ELSE 0 END) AS null_days,
    SUM(CASE WHEN order_number = 1 THEN 1 ELSE 0 END) AS first_orders
FROM orders;

-- Check 2: orders per evaluation set. Expected: prior 3,214,874 | train 131,209 | test 75,000
-- (total 3,421,083). The test set was held back in the original Kaggle competition,
-- so it has no rows in the order_products tables.
SELECT eval_set, COUNT(*) AS orders
FROM orders
GROUP BY eval_set;

-- Check 2b: test orders should have no item rows. Expected: 0
SELECT COUNT(*) AS test_orders_with_items
FROM orders o
JOIN order_products_prior op ON o.order_id = op.order_id
WHERE o.eval_set = 'test';

-- Check 3: duplicate order lines in the big table. Expected: 0
SELECT COUNT(*) AS duplicate_groups
FROM (
    SELECT order_id, product_id
    FROM order_products_prior
    GROUP BY order_id, product_id
    HAVING COUNT(*) > 1
) d;

-- Check 4: orphan keys (order lines pointing to a product that does not exist). Expected: 0
SELECT COUNT(*) AS orphan_lines
FROM order_products_prior op
LEFT JOIN products p ON op.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Check 5: range of days_since_prior_order.
-- Result: min 0, max 30, and 369,323 orders (11.5% of orders with a gap) sit at exactly 30,
-- so the column is capped: 30 means "30 days or more". Averages are lower bounds.
SELECT
    MIN(days_since_prior_order) AS min_days,
    MAX(days_since_prior_order) AS max_days,
    SUM(CASE WHEN days_since_prior_order = 30 THEN 1 ELSE 0 END) AS orders_at_max,
    COUNT(days_since_prior_order) AS orders_with_value
FROM orders;
