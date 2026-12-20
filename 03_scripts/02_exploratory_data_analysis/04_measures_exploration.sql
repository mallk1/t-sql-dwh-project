/*
===============================================================================
Measures Exploration (Key Metrics)
===============================================================================
Purpose:
    - Calculate summary metrics, such as totals and averages, to get a quick overview.
    - Reveal general trends and flag unusual values.

Formula:
	AggregateFunction[Measure]

Examples:
	- AVG(price)
	- SUM(quantity)
	- COUNT(product_name)
===============================================================================
*/

-- Specify the total sales 
SELECT SUM(sales_amount) AS total_sales FROM gold.fact_sales; 

-- Specify how many items are sold 
SELECT SUM(quantity) AS total_quantity FROM gold.fact_sales; 

-- Specify the average selling price 
SELECT AVG(price) AS avg_price FROM gold.fact_sales; 

-- Specify the total number of orders 
SELECT COUNT(order_number) AS total_orders FROM gold.fact_sales; 

-- Specify the unique number of orders
SELECT COUNT (DISTINCT order_number) AS unique_orders FROM gold.fact_sales; 

-- Specify the total number of products 
SELECT COUNT(product_name) AS total_products FROM gold.dim_products;

-- Specify the total number of customers 
SELECT COUNT(customer_key) AS customers_count FROM gold.dim_customers;

-- Specify the total number of customers who placed an order
SELECT COUNT(DISTINCT customer_key) AS total_customers FROM gold.fact_sales;

-- Specify the total number of customers who haven't placed an order yet
SELECT COUNT(*) AS customers_without_orders
FROM gold.dim_customers AS dc
WHERE NOT EXISTS (
    SELECT 1
    FROM gold.fact_sales AS fs
    WHERE fs.customer_key = dc.customer_key
);

-- Generate a report showing all of the key business metrics 
SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM gold.fact_sales
UNION ALL 
SELECT 'Total Quantity', SUM(quantity) FROM gold.fact_sales
UNION ALL 
SELECT 'Average Price', AVG(price) FROM gold.fact_sales
UNION ALL 
SELECT 'Total Orders', COUNT(order_number)  FROM gold.fact_sales
UNION ALL 
SELECT 'Total Products', COUNT(product_key) FROM gold.dim_products
UNION ALL 
SELECT 'Total Customers', COUNT(customer_key) FROM gold.dim_customers
UNION ALL 
SELECT 'Customers w/ Orders', COUNT(DISTINCT customer_key) FROM gold.fact_sales
UNION ALL 
SELECT 'Customers w/o Orders', COUNT(*) FROM gold.dim_customers AS dc
WHERE NOT EXISTS (SELECT 1 FROM gold.fact_sales AS fs WHERE fs.customer_key = dc.customer_key);