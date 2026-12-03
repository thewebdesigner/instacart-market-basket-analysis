-- 01_create_tables.sql
-- Creates the instacart database and its six tables (SQL Server).
-- Run this once, in order, before the other scripts.
-- Data types are sized to the data: TINYINT for day of week (0-6) and hour (0-23)
-- saves space across millions of rows.

CREATE DATABASE instacart;
GO
USE instacart;
GO

CREATE TABLE aisles (
    aisle_id INT PRIMARY KEY,
    aisle    VARCHAR(100)
);

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department    VARCHAR(100)
);

CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(255),
    aisle_id      INT,
    department_id INT
);

CREATE TABLE orders (
    order_id               INT PRIMARY KEY,
    user_id                INT,
    eval_set               VARCHAR(10),
    order_number           SMALLINT,
    order_dow              TINYINT,
    order_hour_of_day      TINYINT,
    days_since_prior_order DECIMAL(4,1) NULL   -- NULL for a customer's first order
);

-- No primary key on the two order_products tables: each row is identified by
-- (order_id, product_id), and indexes are added after loading (see 03_indexes.sql)
-- because indexing before a bulk load slows it down.
CREATE TABLE order_products_prior (
    order_id          INT,
    product_id        INT,
    add_to_cart_order SMALLINT,
    reordered         TINYINT
);

CREATE TABLE order_products_train (
    order_id          INT,
    product_id        INT,
    add_to_cart_order SMALLINT,
    reordered         TINYINT
);
GO
