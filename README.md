# Instacart Market Basket Analysis

An end-to-end analysis of 3.4 million grocery orders using **SQL Server**, **Python** and **Power BI**: loading and indexing about 37 million rows, checking data quality, answering five business questions, and building an interactive dashboard.

![Dashboard](dashboard/dashboard_screenshot.png)

## Dataset

[Instacart Online Grocery Shopping Dataset 2017](https://www.kaggle.com/datasets/psparks/instacart-market-basket-analysis) on Kaggle. It has six related tables: orders, order lines (prior and train sets), products, aisles and departments. The raw files are not included here because of their size and licensing; download them from Kaggle.

| Table | Rows |
|---|---|
| orders | 3,421,083 |
| order_products_prior | 32,434,489 |
| order_products_train | 1,384,617 |
| products | 49,688 |
| aisles | 134 |
| departments | 21 |

The data covers 206,209 customers. Each has between 4 and 100 orders.

## Business questions

1. Which products are reordered most?
2. When do people shop?
3. How do customers segment by order count and frequency?
4. Which products are bought together?
5. Which departments drive volume and loyalty?

## Key findings

1. **Shopping peaks at the start of the week and in the daytime.** Days 0 and 1 account for about 35% of orders. The busiest single slot is day 1 at 10 am (55,671 orders), and about 65% of orders fall between 9 am and 5 pm.
2. **A few staples drive repeat buying.** Among products bought at least 2,000 times, nine of the ten highest reorder rates are milk and cream products (about 84-86%). Banana matches that loyalty (84.35%) at far higher volume: 472,565 purchases.
3. **Volume is concentrated in two departments.** Produce and dairy eggs make up about 46% of items ordered. Dairy eggs also has the highest reorder rate (67.00%) and personal care the lowest (32.11%).
4. **A quarter of customers place most orders.** Customers with 21 or more orders are 24.6% of customers but 58.7% of orders, and they order about every 9 days.
5. **Raw counts mislead on what is bought together.** Banana and avocado pairs top the counts but have a lift of only about 1.4 to 2.5. The strongest associations are flavor variants of the same product (sparkling waters, lift up to 18.2) and ingredients of the same dish (jalapeno, cilantro, lime, red onion, lift about 6 to 10).

## Data quality checks

Run before any analysis (`sql/04_data_quality_checks.sql`):

- Row counts of all six tables verified after loading.
- NULLs in `days_since_prior_order` match the first orders exactly (206,209), so they are legitimate and not missing data.
- No duplicate order lines and no orphan product keys.
- Test-set orders (75,000) have no item rows, as expected from the original Kaggle competition.

## Limitations

- **Day labels:** days are numbered 0 to 6 and the dataset does not say which weekday is 0.
- **Capped gap:** `days_since_prior_order` is capped at 30 (11.5% of orders sit at that value), so average gaps are lower bounds. The cap affects 34.3% of occasional customers' orders but only 2.9% of loyal customers'.
- **Customers:** only customers with 4 to 100 orders are included, so findings describe repeat customers.
- **Departments:** the department analysis uses the prior orders only (about 3.2M orders).
- **Product pairs:** based on a 20% sample of orders, the 100 most popular products, and pairs seen at least 500 times. Pairs involving less popular products are not covered.
- **Choices that were mine:** the segment cutoffs (10 and 20 orders), the 2,000-purchase minimum for reorder rates, and the 500-pair minimum for lift.
- There are no prices, so everything counts orders and items, not revenue. Results show association, not cause.

## Repository structure

```
sql/
  01_create_tables.sql
  02_load_data.sql
  03_indexes.sql
  04_data_quality_checks.sql
  05_analysis.sql
  06_powerbi_queries.sql
notebooks/
  instacart_market_basket.ipynb     (products bought together: top-100 pairs and lift)
dashboard/
  instacart_dashboard.pbix
  dashboard_screenshot.png
data/
  product_pairs.csv                 (1,752 pairs with lift)
```

## How to reproduce

1. Download the dataset from Kaggle and unzip it to a simple folder such as `C:\instacart-data\`.
2. In SQL Server Management Studio, run the scripts in `sql/` in order (01 to 04). Edit the folder path in `02_load_data.sql` first.
3. Run the queries in `05_analysis.sql` one at a time.
4. Install the Python libraries: `pip install pandas pyodbc sqlalchemy jupyter matplotlib`. Open the notebook and change the `SERVER=` value in the connection string to your own SQL Server instance.
5. Open `dashboard/instacart_dashboard.pbix` in Power BI Desktop and update the data source to your server.

## Tools

SQL Server Express and SSMS (loading, indexing, quality checks, analysis), Python with pandas, SQLAlchemy and pyodbc (basket and lift analysis in Jupyter), Power BI Desktop (dashboard).

## Author

Cherie Oigbochie - LinkedIn link - https://www.linkedin.com/in/cherieoigbochie/
