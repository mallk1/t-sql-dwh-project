/*
===============================================================================
Ranking Analysis
===============================================================================
Purpose:
    - Rank items such as products or customers by sales, revenue, or other
      performance metrics.
    - Identify the top and bottom performers.

Formula:
	Rank [Dimension] by the sum of [Measure]

Examples:
	- Top 10 products by total sales
	- Bottom 5 customers by total orders 

===============================================================================
*/

-- Switch to the 'DWH' database
USE DWH;
GO

-- Identify top 10 best selling products by sales 
SELECT TOP 10
	dp.product_name,
	SUM(fs.sales_amount) AS total_revenue
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
	ON fs.product_key = dp.product_key
GROUP BY product_name
ORDER BY total_revenue DESC;

-- Identify top 5 best selling products by sales using CTE
WITH product_revenue AS (
	SELECT 
	product_key, 
	SUM(sales_amount) AS sls
	FROM gold.fact_sales
	GROUP BY product_key
)
SELECT TOP 5 
	dp.product_name, 
	SUM(pr.sls) AS total_revenue
FROM gold.dim_products dp
LEFT JOIN product_revenue pr
	ON dp.product_key = pr.product_key
GROUP BY dp.product_name
ORDER BY total_revenue DESC;

-- Find top 5 best sellers by sales using window functions 
SELECT *
FROM (
	SELECT
		dp.product_name,
		SUM(fs.sales_amount) AS total_revenue,
		ROW_NUMBER() OVER (ORDER BY SUM(fs.sales_amount) DESC) AS rank_products
	FROM gold.fact_sales fs
	LEFT JOIN gold.dim_products dp
		ON fs.product_key = dp.product_key
	GROUP BY product_name) t
WHERE rank_products <= 5;

-- Find top 5 worst selling products by sales 
SELECT TOP 5
	dp.product_name,
	SUM(fs.sales_amount) AS total_revenue
FROM gold.fact_sales fs
LEFT JOIN gold.dim_products dp
	ON fs.product_key = dp.product_key
GROUP BY product_name
ORDER BY total_revenue;

-- Identify top 10 worst selling products by sales 
WITH product_revenue AS (
	SELECT 
		product_key, 
		SUM(sales_amount) AS sls
	FROM gold.fact_sales
	GROUP BY product_key
)
SELECT TOP 10 
	dp.product_name, 
	SUM(pr.sls) AS total_revenue
FROM product_revenue pr
LEFT JOIN gold.dim_products dp
	ON pr.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY total_revenue;

-- Identify top 10 customers who have generated the highest revenue 
WITH customer_revenue AS (
    SELECT TOP 10
        customer_key,
        SUM(sales_amount) AS total_revenue
    FROM gold.fact_sales
    GROUP BY customer_key
    ORDER BY total_revenue DESC
)
SELECT
    cr.customer_key,
    dc.first_name,
    dc.last_name,
    cr.total_revenue
FROM customer_revenue cr
LEFT JOIN gold.dim_customers dc
    ON cr.customer_key = dc.customer_key
ORDER BY cr.total_revenue DESC;

-- Find 3 customers with the lowest number of orders placed 
WITH customer_orders AS (
	SELECT TOP 3
		customer_key,
		COUNT(DISTINCT order_number) AS total_orders
	FROM gold.fact_sales
	GROUP BY customer_key
	ORDER BY total_orders DESC
)
SELECT
	co.customer_key,
	dc.first_name,
	dc.last_name,
	co.total_orders
FROM customer_orders co
LEFT JOIN gold.dim_customers dc
	ON co.customer_key = dc. customer_key
ORDER BY co.total_orders DESC;