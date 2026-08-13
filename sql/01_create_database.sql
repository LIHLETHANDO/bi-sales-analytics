-- ============================================
-- 01_create_database.sql
-- Create the BI_Sales_Analytics database
-- ============================================

IF DB_ID('BI_Sales_Analytics') IS NOT NULL
    DROP DATABASE BI_Sales_Analytics;
GO

CREATE DATABASE BI_Sales_Analytics
ON PRIMARY (
    NAME = 'BI_Sales_Analytics_Data',
    FILENAME = 'C:\SQLData\BI_Sales_Analytics.mdf',
    SIZE = 100MB,
    MAXSIZE = 1GB,
    FILEGROWTH = 10MB
)
LOG ON (
    NAME = 'BI_Sales_Analytics_Log',
    FILENAME = 'C:\SQLData\BI_Sales_Analytics.ldf',
    SIZE = 50MB,
    MAXSIZE = 500MB,
    FILEGROWTH = 5MB
);
GO

ALTER DATABASE BI_Sales_Analytics SET RECOVERY SIMPLE;
GO

USE BI_Sales_Analytics;
GO
