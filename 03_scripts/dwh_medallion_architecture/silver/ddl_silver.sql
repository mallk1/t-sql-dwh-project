/*
=============================================================
Create tables in silver schema
=============================================================
Script Purpose:
    The script creates six silver tables divided into two categories based on the source files: 
		CRM - crm_customers_info, crm_products_info, crm_sales_details.
		ERP - erp_customers, erp_locations, erp_products_catalog.

    After table creation, a confirmation message is printed
    (visible in the Messages tab).

Prerequisites:
	The 'DWH' database and the 'silver' schema must already exist prior to the script run.

WARNING:
	Proceed with caution when rerunning this script as it permanently deletes all data by dropping and recreating the tables. 
*/

-- Switch to DWH database
USE DWH;
GO

---------------------------------------------CREATE CRM TABLES IN SILVER LAYER---------------------------------------------
IF OBJECT_ID ('silver.crm_customers_info', 'U') IS NOT NULL
	DROP TABLE silver.crm_customers_info;
CREATE TABLE silver.crm_customers_info(
	cst_id				INT,
	cst_key				NVARCHAR(50),
	cst_first_name		NVARCHAR(50),
	cst_last_name		NVARCHAR(50),
	cst_marital_status	NVARCHAR(50),
	cst_gender			NVARCHAR(50),
	cst_create_date		DATE,
	dwh_create_date		DATETIME2 DEFAULT GETDATE()
);
PRINT '"silver.crm_customers_info" table has been created';
GO

IF OBJECT_ID ('silver.crm_products_info', 'U') IS NOT NULL
	DROP TABLE silver.crm_products_info;
CREATE TABLE silver.crm_products_info(
	prd_id			INT,
	cat_id			NVARCHAR(50),
	prd_key			NVARCHAR(50),
	prd_name		NVARCHAR(50),
	prd_cost		INT,
	prd_line		NVARCHAR(50),
	prd_start_dt	DATE,
	prd_end_dt		DATE,
	dwh_create_date	DATETIME2 DEFAULT GETDATE()
);
PRINT '"silver.crm_products_info" table has been created';
GO

IF OBJECT_ID ('silver.crm_sales_details', 'U') IS NOT NULL
	DROP TABLE silver.crm_sales_details;
CREATE TABLE silver.crm_sales_details(
	sls_ord_num		NVARCHAR(50),
	sls_prd_key		NVARCHAR(50),
	sls_cust_id		INT,
	sls_order_dt	DATE,
	sls_ship_dt		DATE,
	sls_due_dt		DATE,
	sls_sales		INT,
	sls_quantity	INT,
	sls_price		INT,
	dwh_create_date	DATETIME2 DEFAULT GETDATE()
);
PRINT '"silver.crm_sales_details" table has been created';
GO

---------------------------------------------CREATE ERP TABLES IN SILVER LAYER---------------------------------------------
IF OBJECT_ID ('silver.erp_customers', 'U') IS NOT NULL
	DROP TABLE silver.erp_customers;
CREATE TABLE silver.erp_customers(
	cid				NVARCHAR(50),
	birth_date		DATE,
	gender			NVARCHAR(50),
	dwh_create_date	DATETIME2 DEFAULT GETDATE()
);
PRINT '"silver.erp_customers" table has been created';
GO

IF OBJECT_ID ('silver.erp_locations', 'U') IS NOT NULL
	DROP TABLE silver.erp_locations;
CREATE TABLE silver.erp_locations(
	cid				NVARCHAR(50),
	country			NVARCHAR(50),
	dwh_create_date	DATETIME2 DEFAULT GETDATE()
);
PRINT '"silver.erp_locations" table has been created';
GO

IF OBJECT_ID ('silver.erp_products_catalog', 'U') IS NOT NULL
	DROP TABLE silver.erp_products_catalog;
CREATE TABLE silver.erp_products_catalog(
	id				NVARCHAR(50),
	category		NVARCHAR(50),
	sub_category	NVARCHAR(50),
	maintenance		NVARCHAR(50),
	dwh_create_date	DATETIME2 DEFAULT GETDATE()
);
PRINT '"silver.erp_products_catalog_g1v2" table has been created';
GO
