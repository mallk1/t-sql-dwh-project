/*
-- ===============================================================================
-- Data segmentation
-- ===============================================================================
 
   Purpose: 
		Categorizing data given in specific range to comprehend customer grouping, product segmentation or regional analysis.
   
   Formula: 
		[Measure] by [Measure]

   Examples: 
	  - Total products by sales range
	  - Total customers by age 
*/

-- Switch to 'DWH' database
USE DWH;
GO

-- Group products into cost ranges and calculate how many will fall into each group 
WITH product_groups AS (
	SELECT 
		product_key,
		product_name,
		product_cost,
	CASE 
		WHEN product_cost < 100 THEN 'Below 100'
		WHEN product_cost BETWEEN 100 AND 500 THEN '100-500'
		WHEN product_cost BETWEEN 500 AND 1000 THEN '500-1000'
		ELSE 'Above 1000'
	END AS product_cost_range
	FROM gold.dim_products
)
SELECT
	product_cost_range,
	COUNT(product_key) AS total_products
FROM product_groups
GROUP BY product_cost_range
ORDER BY total_products DESC;

/* Segment customers into 3 groups given their spending behaviour: 
	- VIP: spending more than 5k EUR with 12 months of history at least. 
	- Regular: spending 5k EUR or less with 12 months of history at least.
	- New: history less than 12 months. 
*/
WITH customer_spending AS (
	SELECT 
		customer_key,
		SUM(sales_amount) AS total_spending,
		MIN(order_date) AS first_order,
		MAX(order_date) AS last_order,
		DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
	FROM gold.fact_sales
	GROUP BY customer_key
),
customer_segmentation AS (
SELECT 
	customer_key,
	total_spending,
	lifespan,
	CASE	
		WHEN total_spending > 5000 AND lifespan >= 12 THEN 'VIP'
		WHEN total_spending <= 5000 AND lifespan >= 12 THEN 'Regular'
		ELSE 'New'
	END AS customer_groups
FROM customer_spending
)
SELECT
customer_groups,
COUNT(customer_key) AS total_customers
FROM customer_segmentation
GROUP BY customer_groups
ORDER BY total_customers DESC;

/* Segment customers into three groups based on their age: 
	- Middle-Aged: range from 40 to 54. 
	- Pre-Retirement: range from 55 to 69.
	- Senior: 70+ (included).*/

-- Find the youngest and oldest customer by birthdate 
WITH customer_age AS (
	SELECT DATEDIFF(YEAR, birth_date, GETDATE()) AS age
	FROM gold.dim_customers
)
SELECT 
	MIN(age) AS min_age,
	MAX(age) AS max_age
FROM customer_age;

-- Group customers into segments by age
WITH customer_age AS (
	SELECT
		customer_id,
		first_name,
		last_name,
		DATEDIFF(YEAR, birth_date, GETDATE()) AS age
FROM gold.dim_customers
), 
age_groups AS (
	SELECT 
		customer_id,
		first_name,
		last_name,
		age,
	CASE
		WHEN age BETWEEN 40 AND 54 THEN 'Middle-Aged'
		WHEN age BETWEEN 55 AND 69 THEN 'Pre-Retirement'
		ELSE 'Senior'
	END AS customer_age_groups
	FROM customer_age
)
SELECT
	customer_age_groups,
	COUNT(customer_id) AS total_customers
FROM age_groups
GROUP BY customer_age_groups
ORDER BY total_customers DESC;