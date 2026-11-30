/*
=============================================================
Create tables in bronze schema
=============================================================
Script Purpose:
    The script creates six bronze tables that hold raw, unmodified data loaded from two source files: 
		CRM - crm_customers_info, crm_products_info, crm_sales_details.
		ERP - erp_customers_az12, erp_location_a101, erp_products_categories_g1v2.

    After each table is created, a confirmation message is printed
    (visible in the Messages tab).

Prerequisites:
	The 'DWH' database and the 'bronze' schema must already exist prior to the script run.

WARNING:
	Proceed with caution when rerunning this script as it permanently deletes all data by dropping and recreating the tables. 
*/

-- Switch to DWH database
USE DWH;
GO

---------------------------------------------CREATE TABLES FROM THE CRM SOURCE FILE---------------------------------------------
IF OBJECT_ID ('bronze.crm_customers_info', 'U') IS NOT NULL
	DROP TABLE bronze.crm_customers_info;
CREATE TABLE bronze.crm_customers_info(
	cst_id				INT,
	cst_key				NVARCHAR(50),
	cst_firstname		NVARCHAR(50),
	cst_lastname		NVARCHAR(50),
	cst_material_status NVARCHAR(50),
	cst_gndr			NVARCHAR(50),
	cst_create_date		DATE
);
PRINT '"bronze.crm_customers_info" table has been created';
GO

IF OBJECT_ID ('bronze.crm_products_info', 'U') IS NOT NULL
	DROP TABLE bronze.crm_products_info;
CREATE TABLE bronze.crm_products_info(
	prd_id		 INT,
	prd_key		 NVARCHAR(50),
	prd_nm		 NVARCHAR(50),
	prd_cost	 INT,
	prd_line	 NVARCHAR(50),
	prd_start_dt DATETIME,
	prd_end_dt	 DATETIME
	);
PRINT '"bronze.crm_products_info" table has been created';
GO

IF OBJECT_ID ('bronze.crm_sales_details', 'U') IS NOT NULL
	DROP TABLE bronze.crm_sales_details;
CREATE TABLE bronze.crm_sales_details(
	sls_ord_num  NVARCHAR(50),
	sls_prd_key  NVARCHAR(50),
	sls_cust_id  INT,
	sls_order_dt INT,
	sls_ship_dt  INT,
	sls_due_dt   INT,
	sls_sales    INT,
	sls_quantity INT,
	sls_price    INT
	);
PRINT '"bronze.crm_sales_details" table has been created';
GO

---------------------------------------------CREATE TABLES FROM THE ERP SOURCE FILE---------------------------------------------
IF OBJECT_ID ('bronze.erp_customers_az12', 'U') IS NOT NULL
	DROP TABLE bronze.erp_customers_az12;
CREATE TABLE bronze.erp_customers_az12(
	cid	  NVARCHAR(50),
	bdate DATE,
	gen	  NVARCHAR(50)
	);
PRINT '"bronze.erp_customers_az12" table has been created';
GO

IF OBJECT_ID ('bronze.erp_location_a101', 'U') IS NOT NULL
	DROP TABLE bronze.erp_location_a101;
CREATE TABLE bronze.erp_location_a101(
	cid   NVARCHAR(50),
	cntry NVARCHAR(50)
	);
PRINT '"bronze.erp_location_a101" table has been created';
GO

IF OBJECT_ID ('bronze.erp_products_categories_g1v2', 'U') IS NOT NULL
	DROP TABLE bronze.erp_products_categories_g1v2;
CREATE TABLE bronze.erp_products_categories_g1v2(
	id			NVARCHAR(50),
	cate		NVARCHAR(50),
	subcat		NVARCHAR(50),
	maintenance NVARCHAR(50)
	);
PRINT '"bronze.erp_products_categories_g1v2" table has been created';
GO
