/*
===============================================================================
Data quality checks in gold layer 
===============================================================================
Purpose:
    - This script runs data quality checks on the gold layer to validate
      integrity and consistency. It checks that:
    - Surrogate keys in the dimensions are unique.
    - Surrogate keys in the dimensions are not NULL.
    - Every fact row references an existing customer and product.

Usage:
    - Run after each gold layer view load.
    - The Gold layer is copied once into temporal tables, so every check reads
      the same snapshot and each view runs only once.
    - Expected result: every check returns 0 issues and the status PASS.
	- The offending_keys column lists the keys to investigate:
        * Duplicates: key (xN), where N is the number of rows sharing the key.
        * NULL keys:  the business key of each affected row.
        * Orphans:    fact key (xN), where N is the number of fact rows.
    - Investigate and resolve any failed check before release.
===============================================================================
*/
SET NOCOUNT ON;

DROP TABLE IF EXISTS #dim_customers, #dim_products, #fact_sales, #issues;

-- ====================================================================
-- Snapshot the gold layer once (only the columns needed)
-- ====================================================================
SELECT customer_key, customer_id
INTO #dim_customers
FROM gold.dim_customers;

SELECT product_key, product_id
INTO #dim_products
FROM gold.dim_products;

SELECT customer_key, product_key
INTO #fact_sales
FROM gold.fact_sales;

-- A temp table allows parallel plans
CREATE TABLE #issues (
    check_id       INT IDENTITY(1, 1),
    check_name     VARCHAR(100),
    rows_checked   BIGINT,
    issue_count    BIGINT,
    offending_keys NVARCHAR(MAX)
);

-- ====================================================================
-- Check duplicate customer_key in #dim_customers
-- ====================================================================
WITH key_counts AS (
    SELECT customer_key, COUNT(*) AS row_count
    FROM #dim_customers
    GROUP BY customer_key
)
INSERT INTO #issues (check_name, rows_checked, issue_count, offending_keys)
SELECT 'dim_customers: duplicate customer_key',
       ISNULL(SUM(row_count), 0),
       COUNT(CASE WHEN customer_key IS NOT NULL AND row_count > 1 THEN 1 END),
       STRING_AGG(CASE WHEN customer_key IS NOT NULL AND row_count > 1
                       THEN CAST(CONCAT(customer_key, ' (x', row_count, ')') AS NVARCHAR(MAX))
                  END, ', ') WITHIN GROUP (ORDER BY customer_key)
FROM key_counts;

-- ====================================================================
-- Check NULL customer_key in #dim_customers
-- ====================================================================
INSERT INTO #issues (check_name, rows_checked, issue_count, offending_keys)
SELECT 'dim_customers: NULL customer_key',
       COUNT(*),
       COUNT(CASE WHEN customer_key IS NULL THEN 1 END),
       STRING_AGG(CASE WHEN customer_key IS NULL
                       THEN CAST(CONCAT('customer_id=',
                                        COALESCE(CAST(customer_id AS VARCHAR(50)), 'NULL')) AS NVARCHAR(MAX))
                  END, ', ') WITHIN GROUP (ORDER BY customer_id)
FROM #dim_customers;

-- ====================================================================
-- Check duplicate product_key in #dim_products
-- ====================================================================
WITH key_counts AS (
    SELECT product_key, COUNT(*) AS row_count
    FROM #dim_products
    GROUP BY product_key
)
INSERT INTO #issues (check_name, rows_checked, issue_count, offending_keys)
SELECT 'dim_products: duplicate product_key',
       ISNULL(SUM(row_count), 0),
       COUNT(CASE WHEN product_key IS NOT NULL AND row_count > 1 THEN 1 END),
       STRING_AGG(CASE WHEN product_key IS NOT NULL AND row_count > 1
                       THEN CAST(CONCAT(product_key, ' (x', row_count, ')') AS NVARCHAR(MAX))
                  END, ', ') WITHIN GROUP (ORDER BY product_key)
FROM key_counts;

-- ====================================================================
-- Check NULL product_key in #dim_products
-- ====================================================================
INSERT INTO #issues (check_name, rows_checked, issue_count, offending_keys)
SELECT 'dim_products: NULL product_key',
       COUNT(*),
       COUNT(CASE WHEN product_key IS NULL THEN 1 END),
       STRING_AGG(CASE WHEN product_key IS NULL
                       THEN CAST(CONCAT('product_id=',
                                        COALESCE(CAST(product_id AS VARCHAR(50)), 'NULL')) AS NVARCHAR(MAX))
                  END, ', ') WITHIN GROUP (ORDER BY product_id)
FROM #dim_products;

-- ====================================================================
-- Check fact rows with no matching customer in #fact_sales
-- ====================================================================
WITH fact_keys AS (
    SELECT customer_key, COUNT(*) AS row_count
    FROM #fact_sales
    GROUP BY customer_key
)
INSERT INTO #issues (check_name, rows_checked, issue_count, offending_keys)
SELECT 'fact_sales: orphan customer_key',
       ISNULL(SUM(fk.row_count), 0),
       ISNULL(SUM(CASE WHEN c.customer_key IS NULL THEN fk.row_count END), 0),
       STRING_AGG(CASE WHEN c.customer_key IS NULL
                       THEN CAST(CONCAT(COALESCE(CAST(fk.customer_key AS VARCHAR(20)), 'NULL'),
                                        ' (x', fk.row_count, ')') AS NVARCHAR(MAX))
                  END, ', ') WITHIN GROUP (ORDER BY fk.customer_key)
FROM fact_keys AS fk
LEFT JOIN (SELECT DISTINCT customer_key FROM #dim_customers) AS c
    ON c.customer_key = fk.customer_key;

-- ====================================================================
-- Check fact rows with no matching product #fact_sales
-- ====================================================================
WITH fact_keys AS (
    SELECT product_key, COUNT(*) AS row_count
    FROM #fact_sales
    GROUP BY product_key
)
INSERT INTO #issues (check_name, rows_checked, issue_count, offending_keys)
SELECT 'fact_sales: orphan product_key',
       ISNULL(SUM(fk.row_count), 0),
       ISNULL(SUM(CASE WHEN p.product_key IS NULL THEN fk.row_count END), 0),
       STRING_AGG(CASE WHEN p.product_key IS NULL
                       THEN CAST(CONCAT(COALESCE(CAST(fk.product_key AS VARCHAR(20)), 'NULL'),
                                        ' (x', fk.row_count, ')') AS NVARCHAR(MAX))
                  END, ', ') WITHIN GROUP (ORDER BY fk.product_key)
FROM fact_keys AS fk
LEFT JOIN (SELECT DISTINCT product_key FROM #dim_products) AS p
    ON p.product_key = fk.product_key;

-- ====================================================================
-- Check summary temporal table #issues
-- ====================================================================
SELECT check_name,
       rows_checked,
       issue_count,
       CASE WHEN rows_checked = 0 THEN 'FAIL (empty table)'
            WHEN issue_count = 0  THEN 'PASS'
            ELSE 'FAIL'
       END AS status,
       offending_keys
FROM #issues
ORDER BY check_id;

-- Fail loudly so a pipeline can catch it
IF EXISTS (SELECT 1 FROM #issues WHERE issue_count > 0 OR rows_checked = 0)
    THROW 50001, 'Gold layer quality checks failed. Review the summary in the Results Tab.', 1;
