/*
===============================================================================
Data quality checks
===============================================================================
Script Purpose:
	This script runs data quality checks on the silver layer for accuracy, consistency,
	and standardization. The checks cover: 
	- NULLs or duplicates in primary keys,
	- Unwanted spaces (leading, trailing, both) in string fields,
	- Data standardization and consistency,
	- Invalid date ranges and orders, 

Usage Notes:
	- Run the data quality checks after the silver layer has been loaded.
    - Unless a check says otherwise, "Expectation: No results" means that
      every returned row is a violation.
    - "Expectation: Review values" marks listings to inspect by eye.
===============================================================================
*/

USE DWH;
GO

--------------------------------------------- DATA QUALITY CHECKS IN CRM TABLES ---------------------------------------------
-- ====================================================================
-- Checking 'silver.crm_customers_info' table
-- ====================================================================
-- Check for NULLs or duplicates in primary key
-- Expectation: No results
SELECT 
	cst_id, 
	COUNT(*) AS row_count
FROM silver.crm_customers_info
GROUP BY cst_id
HAVING COUNT(*) > 1 
	OR cst_id IS NULL;

-- Check unwanted spaces (leading, trailing, both)
-- Expectation: No results
SELECT 
	cst_first_name,
	cst_last_name
FROM silver.crm_customers_info
WHERE  DATALENGTH(cst_first_name) != DATALENGTH(TRIM(cst_first_name))
	OR DATALENGTH(cst_last_name)  != DATALENGTH(TRIM(cst_last_name));

-- Check data standardization and consistency
-- Expectation: Review values (Female, Male, n/a)
SELECT DISTINCT cst_gender
FROM silver.crm_customers_info
ORDER BY cst_gender;

-- Expectation: Review values (Married, Single)
SELECT DISTINCT cst_marital_status
FROM silver.crm_customers_info
ORDER BY cst_marital_status;

-- ====================================================================
-- Checking 'silver.crm_products_info' table
-- ====================================================================
-- Check NULLs or duplicates in primary key 
-- Expectation: No results
SELECT 
	prd_id, 
	COUNT(*) AS row_count
FROM silver.crm_products_info
GROUP BY prd_id
HAVING COUNT(*) > 1 
	OR prd_id IS NULL;

-- Check unwanted spaces (leading, trailing, both)
-- Expectation: No results
SELECT 
	prd_name
FROM silver.crm_products_info
WHERE DATALENGTH(prd_name) != DATALENGTH(TRIM(prd_name));

-- Check negative numbers or NULLs in cost
-- Expectation: No results
SELECT 
	prd_cost
FROM silver.crm_products_info
WHERE prd_cost < 0 
	OR prd_cost IS NULL;

-- Count zero costs (NULLs replaced with 0 as agreed with business)
-- Expectation: Review values
SELECT 
	prd_id,
	COUNT(*) AS zero_cost_rows
FROM silver.crm_products_info
WHERE prd_cost = 0
GROUP BY prd_id;

-- Check data standardization and consistency
-- Expectation: Review values (Mountain, n/a, Other Sales, Road, Touring)
SELECT DISTINCT prd_line
FROM silver.crm_products_info
ORDER BY prd_line;

-- Check invalid date orders
-- Expectation: No results
SELECT 
    prd_id, 
    prd_start_dt, 
    prd_end_dt 
FROM silver.crm_products_info
WHERE prd_end_dt < prd_start_dt;

-- ====================================================================
-- Checking 'silver.crm_sales_details' table
-- ====================================================================
-- Check invalid dates
-- This check reads bronze since silver stores these columns as real dates already
-- Expectation: No results
	SELECT
    NULLIF(sls_due_dt, 0) AS sls_due_dt
FROM bronze.crm_sales_details
WHERE sls_due_dt <= 0
    OR LEN(sls_due_dt) != 8
    OR sls_due_dt > 20500101
    OR sls_due_dt < 19000101;

-- Count dates that are NULL in silver (invalid in bronze and set to NULL by the load)
-- Expectation: Review values
SELECT
    SUM(CASE WHEN sls_order_dt IS NULL THEN 1 ELSE 0 END) AS null_order_dt,
    SUM(CASE WHEN sls_ship_dt  IS NULL THEN 1 ELSE 0 END) AS null_ship_dt,
    SUM(CASE WHEN sls_due_dt   IS NULL THEN 1 ELSE 0 END) AS null_due_dt
FROM silver.crm_sales_details;

-- Check invalid date orders
-- Expectation: No results
SELECT 
    sls_ord_num,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;

-- Check invalid date orders
-- Expectation: No results
-- Remove the last condition if a late shipment is not considered invalid
SELECT
    sls_ord_num,
    sls_order_dt,
    sls_ship_dt,
    sls_due_dt
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt
   OR sls_ship_dt  > sls_due_dt;

-- Check data consistency in sales, quantity and price attributes
-- Sales = Quantity * Price
-- Values must not be NULL, zero or negative
-- Expectation: No results
SELECT DISTINCT
    sls_sales,
    sls_quantity,
    sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
   OR sls_sales    IS NULL
   OR sls_quantity IS NULL
   OR sls_price    IS NULL
   OR sls_sales    <= 0
   OR sls_quantity <= 0
   OR sls_price    <= 0
ORDER BY sls_sales, sls_quantity, sls_price;

--------------------------------------------- DATA QUALITY CHECKS IN ERP TABLES ---------------------------------------------
-- ====================================================================
-- Checking 'silver.erp_customers' table
-- ====================================================================
-- Check NULLs or duplicates in primary key
-- Expectation: No results
SELECT
    cid,
    COUNT(*) AS row_count
FROM silver.erp_customers
GROUP BY cid
HAVING COUNT(*) > 1
    OR cid IS NULL;

-- Identify out of range dates
-- Expectation: No results
-- The load nulls only future dates. Rows before 1924-01-01 represent real customers as confirmed w/ business
SELECT
    cid,
    birth_date
FROM silver.erp_customers
WHERE birth_date < '1924-01-01'
   OR birth_date > GETDATE()
ORDER BY birth_date;

-- Check data standardization and consistency
-- Expectation: Review values (Female, Male, n/a)
SELECT DISTINCT gender
FROM silver.erp_customers
ORDER BY gender;

-- ====================================================================
-- Checking 'silver.erp_locations' table
-- ====================================================================
-- Check NULLs or duplicates in key
-- Expectation: No results
SELECT
    cid,
    COUNT(*) AS row_count
FROM silver.erp_locations
GROUP BY cid
HAVING COUNT(*) > 1
    OR cid IS NULL;

-- Check unwanted spaces (leading, trailing, both)
-- Expectation: No results
SELECT
    cid,
    country
FROM silver.erp_locations
WHERE DATALENGTH(cid)     != DATALENGTH(TRIM(cid))
   OR DATALENGTH(country) != DATALENGTH(TRIM(country));

-- Check data standardization and consistency 
-- Expectation: Review values (no abbreviations, NULLs replaces with n/a)
SELECT DISTINCT country
FROM silver.erp_locations
ORDER BY country;

-- ====================================================================
-- Checking 'silver.erp_products_catalog' table
-- ====================================================================
-- Check NULLs or duplicates in primary key
-- Expectation: No results
SELECT
    id,
    COUNT(*) AS row_count
FROM silver.erp_products_catalog
GROUP BY id
HAVING COUNT(*) > 1
    OR id IS NULL;

-- Check unwanted spaces (leading, trailing, both)
-- Expectation: No results
SELECT *
FROM silver.erp_products_catalog
WHERE  DATALENGTH(category)		!= DATALENGTH(TRIM(category))
	OR DATALENGTH(sub_category) != DATALENGTH(TRIM(sub_category))
	OR DATALENGTH(maintenance)  != DATALENGTH(TRIM(maintenance));

-- Check data standardization and consistency
-- Expectation: Review values (Accessories, Bikes, Clothing, Components)
SELECT DISTINCT category
FROM silver.erp_products_catalog
ORDER BY category;
