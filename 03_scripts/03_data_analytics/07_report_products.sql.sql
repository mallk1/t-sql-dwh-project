/* 
========================================================================
Product Report 
========================================================================
Purpose:
    - This report brings together the main product metrics and behaviours in one place. 

Highlights:
	1. Collect key attributes (e.g. product name, category name and subcategory name, and product cost).
	2. Groups products into segments by revenue (Top-Performers, Mid-Range, or Under-Performers).
	3. Calculates product-level metrics: 
		- total orders
		- total sales
		- total quantity purchased
		- total products 
		- customer's history lifespan (in months)
	4. Displays relevant KPIs:
		- recency (months since the last order)
		- average order revenue 
		- average monthly revenue
========================================================================
*/

-- Switch to the DWH database
USE DWH;
GO

-- Create 'gold.report_products' view
CREATE OR ALTER VIEW gold.report_products AS
WITH product_aggregations AS (
/*------------------------------------------------------------------------------------------
1. Product aggregations: Sum up the key metrics per product (fact table only)
------------------------------------------------------------------------------------------*/
SELECT 
	product_key,
	MIN(order_date)													 AS first_order_date,
	MAX(order_date)													 AS last_sale_date,
	COUNT(DISTINCT order_number)									 AS total_orders,
	COUNT(DISTINCT customer_key)									 AS total_customers,
	SUM(sales_amount)												 AS total_sales,
	SUM(quantity)													 AS total_quantity,
	ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)), 1) AS avg_selling_price
FROM gold.fact_sales
--WHERE order_date IS NOT NULL 
GROUP BY product_key
), 
product_details AS (
/*------------------------------------------------------------------------------------------
2. Add product columns: Join the dimension to the small aggregated result
------------------------------------------------------------------------------------------*/
SELECT 
	pa.product_key,
	dp.product_name,
	dp.category_name,
	dp.sub_category_name,
	dp.product_cost,
	pa.last_sale_date,
	DATEDIFF(MONTH, first_order_date, last_sale_date)				 AS lifespan,
	pa.total_orders,
	pa.total_sales,
	pa.total_quantity,
	pa.total_customers,
	pa.avg_selling_price
FROM product_aggregations pa
LEFT JOIN gold.dim_products dp
	ON pa.product_key = dp.product_key
)
/*------------------------------------------------------------------------------------------
3. Final report: Segments and KPIs
------------------------------------------------------------------------------------------*/
SELECT 
	product_key,
	product_name													AS product,
	category_name													AS category,
	sub_category_name												AS subcategory,
	product_cost													AS cost,
	last_sale_date,
	DATEDIFF(MONTH, last_sale_date, GETDATE())						AS recency,
	CASE
		WHEN total_sales > 50000 THEN 'Top-Performer'
		WHEN total_sales >= 10000 THEN 'Mid-Range'
		ELSE 'Under-Performer'
	END																AS product_segment,
	lifespan,
	total_orders,
	total_sales,
	total_quantity,
	total_customers,
	avg_selling_price,
	-- Average order revenue (AOR)
	CASE 
		WHEN total_orders = 0 THEN 0
		ELSE total_sales / total_orders
	END																AS avg_order_revenue,
	-- Average monthly revenue (AMR)
	CASE 
		WHEN lifespan = 0 THEN total_sales
		ELSE total_sales / lifespan
	END																AS avg_monthly_revenue
FROM product_details;
GO