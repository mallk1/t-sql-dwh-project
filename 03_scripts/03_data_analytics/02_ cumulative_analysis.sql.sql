/*
-- ===============================================================================
-- Cumulative analysis
-- ===============================================================================
 
   Purpose: 
		Exploring cumulative measures by date dimension to understand how business grows/declines over the time.
   
   Formula: 
		The sum of [Cumulative Measure] by [Date Dimension]

   Examples: 
	  - Running total sales by year
	  - Moving average of sales by month  
*/

-- Switch to the 'DWH' database
USE DWH;
GO

-- Find the total revenue by month and the running total 
SELECT
	order_date,
	total_sales,
	SUM(total_sales) OVER (PARTITION BY YEAR(order_date) ORDER BY order_date) AS running_total_sales
FROM 
(
	SELECT 
		DATETRUNC(MONTH, order_date) AS order_date,
		SUM(sales_amount)			 AS total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(MONTH, order_date)
) t;

-- Find the total revenue by year and the running total 
SELECT
	order_date,
	total_sales,
	SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales
FROM 
(
	SELECT 
		DATETRUNC(YEAR, order_date) AS order_date,
		SUM(sales_amount)			AS total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(YEAR, order_date)
) t;

-- Find the total revenue by year, the running total of the sales, and the moving average of the price
SELECT
	order_date,
	total_sales,
	SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales,
	AVG(avg_price) OVER (ORDER BY order_date)   AS moving_average
FROM 
(
	SELECT 
		DATETRUNC(YEAR, order_date) AS order_date,
		SUM(sales_amount)			AS total_sales,
		AVG(price)					AS avg_price
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATETRUNC(YEAR, order_date)
) t;