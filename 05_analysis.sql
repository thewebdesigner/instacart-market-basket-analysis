-- 05_analysis.sql
-- The analysis queries behind the dashboard, grouped by business question.
-- Run each query on its own. Question 4 (products bought together) is in the notebook.
-- Note: days are numbered 0-6 in the dataset; it does not say which weekday is 0.

USE instacart;
GO

/* ===== Question 2: When do people shop? ===== */

-- Orders by day of week, with share of total
SELECT
    order_dow,
    COUNT(*) AS orders,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_orders
FROM orders
GROUP BY order_dow
ORDER BY order_dow;

-- Orders by hour of day, with share of total
SELECT
    order_hour_of_day,
    COUNT(*) AS orders,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_hour_of_day;

-- Ten busiest day/hour slots (busiest: day 1 at hour 10, 55,671 orders)
SELECT TOP 10
    order_dow,
    order_hour_of_day,
    COUNT(*) AS orders
FROM orders
GROUP BY order_dow, order_hour_of_day
ORDER BY orders DESC;

/* ===== Question 1: Which products are reordered most? ===== */

-- Reorder rate = share of purchases that were repeat purchases.
-- HAVING keeps products bought at least 2,000 times. Without it the top of the list is
-- obscure products bought by a handful of customers (a small-sample effect).
SELECT TOP 10
    p.product_id,
    p.product_name,
    COUNT(*) AS times_ordered,
    CAST(100.0 * SUM(op.reordered) / COUNT(*) AS DECIMAL(5,2)) AS reorder_rate_pct
FROM order_products_prior op
JOIN products p ON op.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(*) >= 2000
ORDER BY reorder_rate_pct DESC;

/* ===== Question 5: Which departments drive volume and loyalty? ===== */

SELECT
    d.department,
    COUNT(*) AS items_ordered,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_items,
    CAST(100.0 * SUM(op.reordered) / COUNT(*) AS DECIMAL(5,2)) AS reorder_rate_pct
FROM order_products_prior op
JOIN products p ON op.product_id = p.product_id
JOIN departments d ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY items_ordered DESC;

/* ===== Question 3: Customer segments ===== */

-- Spread of orders per customer (206,209 customers; every customer has 4 to 100 orders)
WITH user_orders AS (
    SELECT user_id,
           COUNT(*) AS total_orders,
           AVG(days_since_prior_order) AS avg_days_between
    FROM orders
    GROUP BY user_id
)
SELECT
    COUNT(*) AS customers,
    MIN(total_orders) AS fewest_orders,
    MAX(total_orders) AS most_orders,
    AVG(total_orders * 1.0) AS avg_orders
FROM user_orders;

-- Share of customers vs share of orders by order-count bucket
WITH user_orders AS (
    SELECT user_id, COUNT(*) AS total_orders
    FROM orders
    GROUP BY user_id
),
bucketed AS (
    SELECT
        user_id,
        total_orders,
        CASE
            WHEN total_orders BETWEEN 4 AND 5   THEN '1: 4-5'
            WHEN total_orders BETWEEN 6 AND 10  THEN '2: 6-10'
            WHEN total_orders BETWEEN 11 AND 20 THEN '3: 11-20'
            WHEN total_orders BETWEEN 21 AND 40 THEN '4: 21-40'
            ELSE '5: 41-100'
        END AS order_bucket
    FROM user_orders
)
SELECT
    order_bucket,
    COUNT(*) AS customers,
    SUM(total_orders) AS orders_placed,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_customers,
    CAST(100.0 * SUM(total_orders) / SUM(SUM(total_orders)) OVER () AS DECIMAL(5,2)) AS pct_of_orders
FROM bucketed
GROUP BY order_bucket
ORDER BY order_bucket;

-- Three segments (cutoffs of 10 and 20 orders are my choice, not natural breaks)
-- and how often each segment orders.
WITH user_orders AS (
    SELECT user_id,
           COUNT(*) AS total_orders,
           AVG(days_since_prior_order) AS avg_days_between
    FROM orders
    GROUP BY user_id
),
segmented AS (
    SELECT
        user_id,
        avg_days_between,
        CASE
            WHEN total_orders <= 10 THEN '1: Occasional (4-10)'
            WHEN total_orders <= 20 THEN '2: Regular (11-20)'
            ELSE '3: Loyal (21-100)'
        END AS segment
    FROM user_orders
)
SELECT
    segment,
    COUNT(*) AS customers,
    CAST(AVG(avg_days_between) AS DECIMAL(5,1)) AS avg_days_between_orders
FROM segmented
GROUP BY segment
ORDER BY segment;

-- How much the 30-day cap affects each segment
-- (share of orders whose gap is recorded as exactly 30)
WITH user_orders AS (
    SELECT user_id, COUNT(*) AS total_orders
    FROM orders
    GROUP BY user_id
),
segmented AS (
    SELECT
        user_id,
        CASE
            WHEN total_orders <= 10 THEN '1: Occasional (4-10)'
            WHEN total_orders <= 20 THEN '2: Regular (11-20)'
            ELSE '3: Loyal (21-100)'
        END AS segment
    FROM user_orders
)
SELECT
    s.segment,
    COUNT(o.days_since_prior_order) AS orders_with_gap,
    CAST(100.0 * SUM(CASE WHEN o.days_since_prior_order = 30 THEN 1 ELSE 0 END)
         / COUNT(o.days_since_prior_order) AS DECIMAL(5,2)) AS pct_at_cap
FROM orders o
JOIN segmented s ON o.user_id = s.user_id
GROUP BY s.segment
ORDER BY s.segment;
