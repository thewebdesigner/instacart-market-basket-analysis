-- 06_powerbi_queries.sql
-- The three queries Power BI runs against SQL Server (Import mode).
-- They return small summary tables, so the dashboard never loads the 32-million-row table.
-- In Power BI: Home > SQL Server > Advanced options > paste one query per table.

-- Table: day_hour_orders (168 rows; drives the day-by-hour heatmap)
SELECT
    order_dow,
    order_hour_of_day,
    COUNT(*) AS orders
FROM orders
GROUP BY order_dow, order_hour_of_day
ORDER BY order_dow, order_hour_of_day;

-- Table: department_summary (21 rows; uses the prior orders only)
SELECT
    d.department,
    COUNT(*) AS items_ordered,
    CAST(100.0 * SUM(op.reordered) / COUNT(*) AS DECIMAL(5,2)) AS reorder_rate_pct
FROM order_products_prior op
JOIN products p ON op.product_id = p.product_id
JOIN departments d ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY items_ordered DESC;

-- Table: segment_summary (3 rows)
WITH user_orders AS (
    SELECT user_id,
           COUNT(*) AS total_orders,
           AVG(days_since_prior_order) AS avg_days_between
    FROM orders
    GROUP BY user_id
),
segmented AS (
    SELECT user_id, total_orders, avg_days_between,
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
    SUM(total_orders) AS orders_placed,
    CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct_of_customers,
    CAST(100.0 * SUM(total_orders) / SUM(SUM(total_orders)) OVER () AS DECIMAL(5,2)) AS pct_of_orders,
    CAST(AVG(avg_days_between) AS DECIMAL(5,1)) AS avg_days_between_orders
FROM segmented
GROUP BY segment
ORDER BY segment;

-- Table: product_pairs is loaded from data/product_pairs.csv (produced in the notebook).
