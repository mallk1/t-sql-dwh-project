/*
========================================================================
Stored Procedure: Load data to tables in silver layer (Bronze -> Silver)
========================================================================
Script Purpose:
    The stored procedure performs ETL (Extract, Transform, Load) process from six bronze tables to six silver tables (see data flow diagram).
	The silver tables hold cleansed, enriched, and transformed data. 
    For each table, messages report truncation, data insertion, and load duration.
    A final message reports completion and the total load duration.

Prerequisites:
	The 'DWH' database and the populated bronze tables.

Usage Example: 
	EXEC silver.load_silver;
*/

-- Switch to 'DWH' database
USE DWH;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
	DECLARE @start_time 	  AS DATETIME,
			@end_time 		  AS DATETIME,
			@batch_start_time AS DATETIME,
			@batch_end_time   AS DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE()
		PRINT '======================================================';
		PRINT 'Loading Silver Layer';
		PRINT '======================================================';

	---------------------------------------------FULL DATA (RE)LOAD TO CRM TABLES IN SILVER LAYER---------------------------------------------
		PRINT '------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: silver.crm_customers_info <<';
		TRUNCATE TABLE silver.crm_customers_info;

		PRINT '>> Inserting data into table: silver.crm_customers_info <<';
		INSERT INTO silver.crm_customers_info (
			cst_id,
			cst_key,
			cst_first_name,
			cst_last_name,
			cst_marital_status,
			cst_gender,
			cst_create_date
		)
		SELECT 
			cst_id,
			cst_key,
			TRIM(cst_firstname) AS cst_first_name,   
			TRIM(cst_lastname) AS cst_last_name,
			CASE 
				WHEN UPPER(TRIM(cst_material_status)) = 'S' THEN 'Single' 
				WHEN UPPER(TRIM(cst_material_status)) = 'M' THEN 'Married'
				ELSE 'n/a'
			END AS cst_marital_status, 
			CASE 
				WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female' 
				WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
				ELSE 'n/a'
			END AS cst_gender, 
			cst_create_date
		FROM (
			SELECT 
				*,
				ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
			FROM bronze.crm_customers_info
			WHERE cst_id IS NOT NULL
		) AS t 
		WHERE flag_last = 1;
		
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: silver.crm_products_info <<';
		TRUNCATE TABLE silver.crm_products_info;

		PRINT '>> Inserting data into table: silver.crm_products_info <<';
		INSERT INTO silver.crm_products_info (
			prd_id,
			cat_id,
			prd_key,
			prd_name,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
		SELECT 
			prd_id,
			REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id, 
			SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key, 
			prd_nm AS prd_name,
			ISNULL(prd_cost, 0) AS prd_cost, 
			CASE
				WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
				WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
				WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
				WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
				ELSE 'n/a'
			END AS prd_line, 
			CAST(prd_start_dt AS DATE) AS prd_start_dt,  
			CAST(
				LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)- 1 AS DATE) 
				AS prd_end_dt 
		FROM bronze.crm_products_info;
		
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: silver.crm_sales_details <<';
		TRUNCATE TABLE silver.crm_sales_details;

		PRINT '>> Inserting data into table: silver.crm_sales_details <<';
		INSERT INTO silver.crm_sales_details (
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			sls_order_dt,
			sls_ship_dt,
			sls_due_dt,
			sls_sales,
			sls_quantity,
			sls_price
		)
		SELECT 
			sls_ord_num,
			sls_prd_key,
			sls_cust_id,
			CASE 
				WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
				ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
			END AS sls_order_dt, 
			CASE 
				WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
				ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
			END AS sls_ship_dt, 
			CASE 
				WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
				ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
			END AS sls_due_dt, 
			CASE
				WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
					THEN sls_quantity * ABS(sls_price)
				ELSE sls_sales
			END AS sls_sales, 
			sls_quantity,
			CASE
				WHEN sls_price IS NULL OR sls_price <= 0 
					THEN sls_sales / NULLIF(sls_quantity, 0)
				ELSE sls_price
			END AS sls_price
		FROM DWH.bronze.crm_sales_details;
		
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';
		
	--------------------------------------------- FULL DATA (RE)LOAD TO ERP TABLES IN SILVER LAYER---------------------------------------------
		PRINT '------------------------------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '------------------------------------------------------';
		
		SET @start_time = GETDATE();
		PRINT '>> Truncating table: silver.erp_customers <<';
		TRUNCATE TABLE silver.erp_customers;

		PRINT '>> Inserting data into table: silver.erp_customers <<';
		INSERT INTO silver.erp_customers(
			cid,
			birth_date,
			gender
		)
		SELECT
			CASE
				WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid)) 
				ELSE cid
			END AS cid,
			CASE
				WHEN bdate > GETDATE() THEN NULL
				ELSE bdate
			END AS birth_date, 
			CASE
				WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
				WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')	 THEN 'Male'
				ELSE 'n/a'
			END AS gender
		FROM bronze.erp_customers_az12;
		
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';


		SET @start_time = GETDATE();
		PRINT '>> Truncating table: silver.erp_locations <<';
		TRUNCATE TABLE silver.erp_locations;

		PRINT '>> Inserting data into table: silver.erp_locations <<';
		INSERT INTO silver.erp_locations(
			cid,
			country
		)
		SELECT 
		REPLACE(cid, '-', '') AS cid,
		CASE
			WHEN TRIM(cntry) = 'DE' THEN 'Germany'
			WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
			WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
			ELSE TRIM(cntry) 
		END AS country 
		FROM bronze.erp_locations_a101;
		
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: silver.erp_products_catalog <<';
		TRUNCATE TABLE silver.erp_products_catalog;

		PRINT '>> Inserting data into table: silver.erp_products_catalog <<';
		INSERT INTO silver.erp_products_catalog (
			id,
			category,
			sub_category,
			maintenance
		)
		SELECT
			id,
			cate,
			subcat,
			maintenance
		FROM bronze.erp_products_catalog_g1v2;
		
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';
		
		SET @batch_end_time = GETDATE();
		PRINT '======================================================';
		PRINT 'Silver layer load is completed';
		PRINT '>> Total load duration: ' + CAST(DATEDIFF(second, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '======================================================';

	END TRY
	BEGIN CATCH
		PRINT '======================================================';
		PRINT 'ERROR APPEARED DURING SILVER LAYER LOAD'
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Number:  ' + CAST(ERROR_NUMBER()   AS NVARCHAR);
		PRINT 'Error State:   ' + CAST(ERROR_STATE()    AS NVARCHAR);
		PRINT 'Error Severity:' + CAST(ERROR_SEVERITY() AS NVARCHAR);
		PRINT '======================================================';
	END CATCH
END;
GO

---------------------------------------------EXECUTION OF THE STORED PROCEDURE IN SILVER LAYER---------------------------------------------
EXEC silver.load_silver
GO
