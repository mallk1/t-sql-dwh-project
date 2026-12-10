/*
=============================================================================
Create views in the gold schema
=============================================================================
Script Purpose:
    This script creates three views for the gold layer of the data warehouse.
    The gold layer follows a star schema consisting of two dimensions
    (i.e., dim_customers, dim_products) and one fact (i.e., fact_sales).
    Each view transforms and combines data from the silver layer into a clean,
    enriched dataset ready for business use.

Prerequisites:
  - The 'DWH' database must exist.
  - The source tables in the 'silver' schema must exist and be populated. 
  - The 'gold' schema must be exist. 

Note:
    Rerunning this script redefines the gold views. No data is deleted.
    The dimensions are created before the fact as gold.fact_sales depends on them.
*/

-- Switch to the DWH database
USE DWH;
GO

-- =============================================================================
-- Create dimension: gold.dim_customers
-- =============================================================================
CREATE OR ALTER VIEW gold.dim_customers AS
SELECT 
    CAST(ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS INT) AS customer_key,
    ci.cst_id                               AS customer_id,
    ci.cst_key                              AS customer_number,
    ci.cst_first_name                       AS first_name,
    ci.cst_last_name                        AS last_name,
    cu.birth_date                           AS birth_date,
    CASE 
        WHEN cu.birth_date IS NULL THEN 'n/a'
        ELSE CONVERT(VARCHAR(3), DATEDIFF(YEAR, cu.birth_date, GETDATE()) - 
            CASE 
                WHEN DATEADD(YEAR, DATEDIFF(YEAR, cu.birth_date, GETDATE()), cu.birth_date) > GETDATE() THEN 1 
                ELSE 0 
                END)
    END                                     AS age,
    lo.country                              AS country,
    ci.cst_marital_status                   AS marital_status,
    CASE
        WHEN ci.cst_gender != 'n/a' THEN ci.cst_gender 
        ELSE COALESCE(cu.gender, 'n/a') 
    END                                 AS gender,
    ci.cst_create_date                  AS creation_date
FROM silver.crm_customers_info ci
LEFT JOIN silver.erp_customers cu 
    ON ci.cst_key = cu.cid
LEFT JOIN silver.erp_locations lo
    ON ci.cst_key = lo.cid;
GO

-- =============================================================================
-- Create dimension: gold.dim_products
-- =============================================================================
CREATE OR ALTER VIEW gold.dim_products AS
SELECT
    CAST(ROW_NUMBER() OVER (ORDER BY prd_start_dt, prd_key) AS INT) AS product_key,
    pi.prd_id       AS product_id,
    pi.prd_key      AS product_number,
    pi.prd_name     AS product_name,
    pi.cat_id       AS category_id,
    pc.category     AS category_name,
    pc.sub_category AS sub_category_name,
    pc.maintenance,  
    pi.prd_cost     AS product_cost,
    pi.prd_line     AS product_line,
    pi.prd_start_dt AS product_start_date
FROM silver.crm_products_info pi
LEFT JOIN silver.erp_products_catalog pc
    ON pi.cat_id = pc.id
WHERE prd_end_dt IS NULL;
GO

-- =============================================================================
-- Create fact: gold.fact_sales
-- =============================================================================
CREATE OR ALTER VIEW gold.fact_sales AS
SELECT 
    sd.sls_ord_num  AS order_number,
    dp.product_key,
    dc.customer_key,
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt  AS shipping_date,
    sd.sls_due_dt   AS due_date,
    sd.sls_sales    AS sales_amount,
    sd.sls_quantity AS quantity,
    sd.sls_price    AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products dp
    ON sd.sls_prd_key = dp.product_number
LEFT JOIN gold.dim_customers dc
    ON sd.sls_cust_id = dc.customer_id;
GO
