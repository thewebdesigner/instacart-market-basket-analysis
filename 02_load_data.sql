-- 02_load_data.sql
-- Loads the six Kaggle CSV files with BULK INSERT.
-- BEFORE RUNNING: replace C:\instacart-data\ with the folder where you unzipped the CSVs.
-- Use a simple folder (not Downloads or Desktop): the SQL Server service account
-- often cannot read those, which gives "Access is denied" errors.
-- Do NOT run this file twice: the two order_products tables have no primary key,
-- so a second run would silently duplicate every row.

USE instacart;
GO

BULK INSERT aisles
FROM 'C:\instacart-data\aisles.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);

BULK INSERT departments
FROM 'C:\instacart-data\departments.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);

BULK INSERT products
FROM 'C:\instacart-data\products.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);

BULK INSERT orders
FROM 'C:\instacart-data\orders.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', KEEPNULLS, TABLOCK);

BULK INSERT order_products_train
FROM 'C:\instacart-data\order_products__train.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

-- About 32 million rows; allow several minutes. BATCHSIZE commits in chunks
-- so the transaction log does not grow too large on a laptop.
BULK INSERT order_products_prior
FROM 'C:\instacart-data\order_products__prior.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK, BATCHSIZE = 1000000);
GO

-- Verify the load. Expected row counts:
--   aisles 134 | departments 21 | products 49,688 | orders 3,421,083
--   order_products_train 1,384,617 | order_products_prior 32,434,489
SELECT 'aisles' AS tbl, COUNT(*) AS row_count FROM aisles
UNION ALL SELECT 'departments', COUNT(*) FROM departments
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_products_train', COUNT(*) FROM order_products_train
UNION ALL SELECT 'order_products_prior', COUNT(*) FROM order_products_prior;
