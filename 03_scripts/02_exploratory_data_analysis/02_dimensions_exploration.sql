/*
===============================================================================
Dimensions Exploration
===============================================================================
Purpose:
    - Explore the distinct values of key dimension attributes.

Formula:
	DISTINCT[Dimension]

Examples:
	- DISTINCT(category_name)
	- DISTINCT(product_name)
===============================================================================
*/

USE DWH;
GO

-- Explore the full product hierarchy (category → subcategory → product)
SELECT DISTINCT
    category_name,
    sub_category_name,
    product_name
FROM gold.dim_products
ORDER BY category_name, sub_category_name, product_name;

-- Explore the major business categories and subcategories
SELECT
    category_name,
    sub_category_name,
    COUNT(*) AS total_products
FROM gold.dim_products
GROUP BY category_name, sub_category_name
ORDER BY total_products DESC;

-- Explore the countries customers come from
SELECT
    country,
    COUNT(*) AS total_customers
FROM gold.dim_customers
GROUP BY country
ORDER BY total_customers DESC;