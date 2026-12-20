/*
========================================================================
Stored Procedure: Load data to tables in bronze layer (Source -> Bronze)
========================================================================
Script Purpose:
    The stored procedure fully (re)loads data to six bronze tables from the source CSV files.
	The tables hold raw, unmodified data that mirrors the source files 1:1. 
    For each table, messages report truncation, data insertion, and load duration.
    A final message reports completion and the total load duration.

Prerequisites:
	The 'DWH' database and the bronze tables must already exist.
	The CSV source files must be readable.

Usage Example: 
	EXEC bronze.load_bronze;
*/

-- Switch to DWH database
USE DWH;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time 	  AS DATETIME, 
			@end_time 		  AS DATETIME,
			@batch_start_time AS DATETIME,
			@batch_end_time   AS DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '======================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '======================================================';

---------------------------------------------FULL DATA (RE)LOAD TO CRM TABLES IN BRONZE LAYER---------------------------------------------
		PRINT '------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: bronze.crm_customers_info <<';
		TRUNCATE TABLE bronze.crm_customers_info;

		PRINT '>> Inserting data into table: bronze.crm_customers_info <<';
		BULK INSERT bronze.crm_customers_info
		FROM 'C:\sql\dwh_project\01_datasets\source_crm\customers_info.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: bronze.crm_products_info <<';
		TRUNCATE TABLE bronze.crm_products_info;

		PRINT '>> Inserting data into table: bronze.crm_products_info <<';
		BULK INSERT bronze.crm_products_info
		FROM 'C:\sql\dwh_project\01_datasets\source_crm\products_info.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: bronze.crm_sales_details <<';
		TRUNCATE TABLE bronze.crm_sales_details;

		PRINT '>> Inserting data into table: bronze.crm_sales_details <<';
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\sql\dwh_project\01_datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

--------------------------------------------- FULL DATA (RE)LOAD TO ERP TABLES IN BRONZE LAYER---------------------------------------------
		PRINT '------------------------------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '------------------------------------------------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: bronze.erp_customers_az12 <<';
		TRUNCATE TABLE bronze.erp_customers_az12;
	
		PRINT '>> Inserting data into table: bronze.erp_customers_az12 <<';
		BULK INSERT bronze.erp_customers_az12
		FROM 'C:\sql\dwh_project\01_datasets\source_erp\customers_az12.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: bronze.erp_locations_a101 <<';
		TRUNCATE TABLE bronze.erp_locations_a101;

		PRINT '>> Inserting data into table: bronze.erp_locations_a101 <<';
		BULK INSERT bronze.erp_locations_a101
		FROM 'C:\sql\dwh_project\01_datasets\source_erp\locations_a101.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating table: bronze.products_catalog_g1v2 <<';
		TRUNCATE TABLE bronze.erp_products_catalog_g1v2;

		PRINT '>> Inserting data into table: bronze.products_catalog_g1v2 <<';
		BULK INSERT bronze.erp_products_catalog_g1v2
		FROM 'C:\sql\dwh_project\01_datasets\source_erp\products_catalog_g1v2.csv'
		WITH (
			FIRSTROW = 2, 
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '-----------------';

		SET @batch_end_time = GETDATE();
		PRINT '======================================================';
		PRINT 'Bronze layer load is completed';
		PRINT '>> Total load duration: ' + CAST(DATEDIFF(second, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' second(s) <<';
		PRINT '======================================================';
	
	END TRY
	BEGIN CATCH 
		PRINT '======================================================';
		PRINT 'ERROR APPEARED DURING BRONZE LAYER LOAD'
		PRINT 'Error Message: ' + ERROR_MESSAGE();
		PRINT 'Error Number:  ' + CAST(ERROR_NUMBER()   AS NVARCHAR);
		PRINT 'Error State:   ' + CAST(ERROR_STATE()    AS NVARCHAR);
		PRINT 'Error Severity:' + CAST(ERROR_SEVERITY() AS NVARCHAR);
		PRINT '======================================================';
	END CATCH
END;
GO

---------------------------------------------EXECUTION OF THE STORED PROCEDURE IN BRONZE LAYER---------------------------------------------
EXEC bronze.load_bronze;
GO
