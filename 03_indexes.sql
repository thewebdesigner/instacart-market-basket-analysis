-- 03_indexes.sql
-- Adds indexes on the join columns. Without them, joins against the 32-million-row
-- order_products_prior table scan the whole table every time.
-- Each statement checks whether the index already exists, so the script is safe to re-run.
-- The first one sorts 32 million rows and can take a few minutes.

USE instacart;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_prior_order_product')
    CREATE CLUSTERED INDEX ix_prior_order_product ON order_products_prior (order_id, product_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_prior_product')
    CREATE NONCLUSTERED INDEX ix_prior_product ON order_products_prior (product_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_train_order_product')
    CREATE CLUSTERED INDEX ix_train_order_product ON order_products_train (order_id, product_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_train_product')
    CREATE NONCLUSTERED INDEX ix_train_product ON order_products_train (product_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_orders_user')
    CREATE NONCLUSTERED INDEX ix_orders_user ON orders (user_id);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = 'ix_products_aisle_dept')
    CREATE NONCLUSTERED INDEX ix_products_aisle_dept ON products (aisle_id, department_id);
GO

-- Verify: expect 10 rows (4 primary keys + the 6 indexes above).
SELECT t.name AS table_name, i.name AS index_name, i.type_desc
FROM sys.indexes i
JOIN sys.tables t ON i.object_id = t.object_id
WHERE t.is_ms_shipped = 0
  AND i.name IS NOT NULL
ORDER BY t.name, i.name;
