/*
=============================================================
Create database and schemas
=============================================================
Script Purpose:
    Creates a database named 'DWH' if it does not already exist.
    Then create three schemas 'bronze', 'silver', and 'gold' in it if they do not already exist.
    A message is printed for each object, stating if it was
    created or skipped.

Behaviour:
    Safe to rerun. Nothing is dropped or overwritten.
*/

-- Switch to master database
USE master;
GO

---------------------------------------------CREATE OR SKIP CREATION OF THE DATABASE---------------------------------------------
IF DB_ID('DWH') IS NULL
BEGIN
    CREATE DATABASE DWH;
    PRINT '"DWH" database has been created';
END
ELSE
    PRINT '"DWH" database already exists, skipping creation';
GO

-- Switch to DWH database
USE DWH;
GO

---------------------------------------------CREATE OR SKIP CREATION OF THE SCHEMAS---------------------------------------------
-- Create bronze schema if it does not exist
IF SCHEMA_ID('bronze') IS NULL
BEGIN
    EXEC('CREATE SCHEMA bronze');
    PRINT '"bronze" schema has been created';
END
ELSE
    PRINT '"bronze" schema already exists, skipping creation';
GO

-- Create silver schema 
IF SCHEMA_ID('silver') IS NULL
BEGIN
    EXEC('CREATE SCHEMA silver');
    PRINT '"silver" schema has been created';
END
ELSE
    PRINT '"silver" schema already exists, skipping creation';
GO

-- Create gold schema 
IF SCHEMA_ID('gold') IS NULL
BEGIN
    EXEC('CREATE SCHEMA gold');
    PRINT '"gold" schema has been created';
END
ELSE
    PRINT '"gold" schema already exists, skipping creation';
GO
