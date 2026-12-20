/*
-- ===============================================================================
-- Change over time analysis 
-- ===============================================================================
 
   Purpose: 
		Exploring measures by date dimension to identify trends, growth/decline or changes over time
   
   Formula: 
		The sum of [Measure] by [Date Dimension]

   Examples: 
	  - Total sales by year
	  - Average cost by month 
*/

-- Switch to the 'DWH' database
USE DWH; 
GO

-- Specify total sales by order date
SELECT
	order_date,
	SUM(sales_amount) AS total_sales
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY order_date
ORDER BY total_sales DESC;

-- Specify total sales by year, customers, and items
SELECT
	YEAR(order_date)			 AS order_year,
	SUM(sales_amount)			 AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity)				 AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY YEAR(order_date)
ORDER BY YEAR(order_date);

-- Specify total revenue by month, customers, and items
SELECT
	MONTH(order_date)			 AS order_month,
	SUM(sales_amount)			 AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity)				 AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY MONTH(order_date)
ORDER BY MONTH(order_date);

-- Specify total revenue by month, year, customers, and items
SELECT
	YEAR(order_date)			 AS order_year,
	MONTH(order_date)			 AS order_month,
	SUM(sales_amount)			 AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity)				 AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY YEAR(order_date), MONTH(order_date);

-- Specify total revenue by (yyyy-mm-dd), customers, and items
SELECT
	DATETRUNC(MONTH, order_date) AS order_date,
	SUM(sales_amount)			 AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity)				 AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY DATETRUNC(MONTH, order_date)
ORDER BY DATETRUNC(MONTH, order_date);

-- Specify total revenue by (yyyy-01-01), customers, and items
SELECT
	DATETRUNC(YEAR, order_date)	 AS order_date,
	SUM(sales_amount)			 AS total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity)				 AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY DATETRUNC(YEAR, order_date)
ORDER BY DATETRUNC(YEAR, order_date);