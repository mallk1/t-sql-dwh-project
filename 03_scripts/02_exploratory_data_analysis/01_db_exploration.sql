/*
===============================================================================
Database Exploration
===============================================================================
Purpose:
    - Review how the database is organized by listing its tables and views,
      along with the schemas they belong to.
    - Examine the column metadata of selected objects.

Views Used:
    - INFORMATION_SCHEMA.TABLES
    - INFORMATION_SCHEMA.COLUMNS
===============================================================================
*/

-- Switch to the 'DWH' database 
USE DWH;
GO

-- Return a list of all objects in the 'DWH' database
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
ORDER BY TABLE_SCHEMA, TABLE_NAME;

-- Explore all columns of the 'gold.dim_products' view
SELECT
    TABLE_SCHEMA,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE,
    CHARACTER_MAXIMUM_LENGTH, 
    NUMERIC_PRECISION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = N'gold'
  AND TABLE_NAME   = N'dim_products'
ORDER BY ORDINAL_POSITION;