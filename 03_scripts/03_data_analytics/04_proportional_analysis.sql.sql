/*
-- ===============================================================================
-- Proportional Analysis 
-- ===============================================================================
 
   Purpose: 
		Breaks down how an individual part performs compared to the whole with a view to understanding the impact on the business 
   
   Formula: 
		([Measure] / Total [Measure]) * 100 by [Dimension]

   Example: 
	  - (Sales / Total Sales) * 100 by Category
	  - (Quantity / Total Quantity) * 100 by Country 
*/

-- Identify categories with the greatest contribution to the overall sales
WITH category_sales AS (
	SELECT 
		dp.category_name,
		SUM(fs.sales_amount) AS total_sales 
	FROM gold.fact_sales fs
	LEFT JOIN gold.dim_products dp
		ON fs.product_key = dp.product_key
	GROUP BY category_name
)
SELECT 
	category_name,
	total_sales,
	SUM(total_sales) OVER() AS overall_sales,
	CONCAT(ROUND((CAST(total_sales AS FLOAT) / SUM(total_sales) OVER()) * 100, 2), + '%') AS percentage_of_total
FROM category_sales
ORDER BY total_sales DESC;