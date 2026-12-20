/*
-- ===============================================================================
-- Performance analysis
-- ===============================================================================
 
   Purpose: 
		Compare the current outcomes against the target ones to gauge success and performance
   
   Formula: 
		Current [Measure] - Target [Measure]

   Examples: 
	  - Current sales - average sales
	  - Current year sales - previous year sales 
*/

-- Switch to the 'DWH' database
USE DWH;
GO

-- Compare yearly product's sales to its average and the previous year 
WITH yearly_product_sales AS (
	SELECT 
		YEAR(fs.order_date)  AS order_year,
		dp.product_name,
		SUM(fs.sales_amount) AS current_sales
	FROM gold.fact_sales fs
	LEFT JOIN gold.dim_products dp
		ON fs.product_key = dp.product_key
	WHERE fs.order_date IS NOT NULL 
	GROUP BY 
		YEAR(fs.order_date),
		dp.product_name 
)
SELECT 
	order_year,
	product_name,
	current_sales,
	AVG(current_sales) OVER (PARTITION BY product_name)					AS avg_sales,
	current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS diff_avg, 
CASE 
	WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above Average'
	WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below Average'
	ELSE 'Average'
END																		AS avg_change,
-- Year-over-year analysis
LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS py_sales,
current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS diff_py,
CASE 
	WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) > 0 THEN 'Increase'
	WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) < 0 THEN 'Decrease'
	ELSE 'No Change'
END																		AS py_change
FROM yearly_product_sales
ORDER BY product_name, order_year;

-- Compare monthly product's sales to its average and the previous year 
WITH monthly_product_sales AS (
	SELECT 
		MONTH(fs.order_date) AS order_month,
		dp.product_name,
		SUM(fs.sales_amount) AS current_sales
	FROM gold.fact_sales fs
	LEFT JOIN gold.dim_products dp
		ON fs.product_key = dp.product_key
	WHERE fs.order_date IS NOT NULL 
	GROUP BY 
		MONTH(fs.order_date), 
		dp.product_name 
)
SELECT 
	order_month,
	product_name,
	current_sales,
	AVG(current_sales) OVER (PARTITION BY product_name)					 AS avg_sales,
	current_sales - AVG(current_sales) OVER (PARTITION BY product_name)  AS diff_avg, 
CASE 
	WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above Average'
	WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below Average'
	ELSE 'Average'
END																		 AS avg_change,
-- Month-over-year analysis
LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) AS pm_sales,
current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) AS diff_pm,
CASE 
	WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) > 0 THEN 'Increase'
	WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_month) < 0 THEN 'Decrease'
	ELSE 'No Change'
END																		 AS pm_change
FROM monthly_product_sales
ORDER BY product_name, order_month;