/* 
========================================================================
Customer Report 
========================================================================
Purpose:
    - This report brings together the main customer metrics and behaviours in one place. 

Highlights:
	1. Collect key attributes (e.g. names, ages and transaction details).
	2. Groups customers into segments (VIP, Regular, New) and age groups (Middle-Aged, Pre-Retirement, Senior, Unknown).
	3. Calculates customer-level metrics: 
		- total orders
		- total sales
		- total quantity purchased
		- total products 
		- customer's history lifespan (in months)
	4. Displays relevant KPIs:
		- recency (months since the last order)
		- average order value 
		- average monthly spend
========================================================================
*/

-- Switch to the 'DWH' database
USE DWH;
GO

-- Create 'gold.report_customers' view
CREATE OR ALTER VIEW gold.report_customers AS
WITH customer_aggregations AS (
/*------------------------------------------------------------------------------------------
1. Customer aggregations: Sum up the key metrics per customer (fact table only)
------------------------------------------------------------------------------------------*/
SELECT
	customer_key,
	COUNT(DISTINCT order_number)				      AS total_orders,
	SUM(sales_amount)							      AS total_sales,
	SUM(quantity)								      AS total_quantity,
	COUNT(DISTINCT product_key)					      AS total_products,
	MAX(order_date)									  AS last_order_date,
	DATEDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
FROM gold.fact_sales
--WHERE order_date IS NOT NULL
GROUP BY customer_key
), 
customer_details AS (
/*------------------------------------------------------------------------------------------
2. Add customer columns: Join the dimension to the small aggregated result
------------------------------------------------------------------------------------------*/
SELECT 
	ca.*,
	dc.customer_number,
	CONCAT(dc.first_name, ' ', dc.last_name) AS customer_name,
	DATEDIFF(YEAR, dc.birth_date, GETDATE()) AS age
FROM customer_aggregations ca
LEFT JOIN gold.dim_customers dc
	ON ca.customer_key = dc.customer_key
)
/*------------------------------------------------------------------------------------------
3. Final report: Segments and KPIs
------------------------------------------------------------------------------------------*/
SELECT
	customer_key,
	customer_number,
	customer_name,
	age,
	CASE
		WHEN age BETWEEN 40 AND 54 THEN 'Middle-Aged'
		WHEN age BETWEEN 55 AND 69 THEN 'Pre-Retirement'
		WHEN age >= 70 THEN 'Senior'
		ELSE 'Unknown'
	END AS customer_age_group,
	CASE	
		WHEN total_sales > 5000 AND lifespan >= 12 THEN 'VIP'
		WHEN total_sales <= 5000 AND lifespan >= 12 THEN 'Regular'
		WHEN lifespan IS NULL THEN 'Unknown'
		ELSE 'New'
	END AS customer_group,
	DATEDIFF(MONTH, last_order_date, GETDATE()) AS recency_in_months,
	total_orders,
	-- Average order value (AOV)
	CASE
		WHEN total_orders = 0 THEN 0
		ELSE total_sales / total_orders
	END AS avg_order_value,
	-- Average monthly spend (AMS)
	CASE
		WHEN lifespan = 0 THEN total_sales
		ELSE total_sales / lifespan
	END AS avg_monthly_spend,
	total_quantity,
	total_products,
	lifespan
FROM customer_details;