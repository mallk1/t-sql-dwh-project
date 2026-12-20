/*
===============================================================================
Date Range Exploration
===============================================================================
Purpose:
    - Find the earliest and latest dates (i.e. boundary-value analysis) for key data points.
    - Gauge how much historical data is available.

Formula:
	MIN/MAX[Date Dimension]

Examples:
	- MIN(order_date)
	- MAX(order_date)
===============================================================================
*/

-- Switch to the 'DWH' database 
USE DWH;
GO

-- Identify the first and the last order including the range 
SELECT 
	MIN(order_date)									 AS first_order_date,
	MAX(order_date)									 AS last_order_date,
	DATEDIFF(YEAR, MIN(order_date), MAX(order_date)) AS order_range_years
FROM gold.fact_sales;

-- Identify the youngest and oldest customer given birthdate  
SELECT 
	MIN(birth_date)							   AS oldest_birthdate,
	DATEDIFF(YEAR, MIN(birth_date), GETDATE()) AS oldest_age,
	MAX(birth_date)							   AS youngest_birthdate,
	DATEDIFF(YEAR, MAX(birth_date), GETDATE()) AS youngest_age
FROM gold.dim_customers;