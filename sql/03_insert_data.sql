-- ============================================
-- 03_insert_data.sql
-- Load dimension and fact data from CSV sources
-- ============================================

USE BI_Sales_Analytics;
GO

-- Enable BULK INSERT if needed (run from SQL Server with proper permissions)
-- Adjust file paths to your actual data directory

-- --------------------------------------------
-- DimDate
-- --------------------------------------------
BULK INSERT DimDate
FROM 'C:\\BI_Project\\data\\DimDate.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\\n',
    TABLOCK
);
GO

-- --------------------------------------------
-- DimCustomer
-- --------------------------------------------
BULK INSERT DimCustomer
FROM 'C:\\BI_Project\\data\\DimCustomer.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\\n',
    TABLOCK
);
GO

-- --------------------------------------------
-- DimProduct
-- --------------------------------------------
BULK INSERT DimProduct
FROM 'C:\\BI_Project\\data\\DimProduct.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\\n',
    TABLOCK
);
GO

-- --------------------------------------------
-- DimRegion
-- --------------------------------------------
BULK INSERT DimRegion
FROM 'C:\\BI_Project\\data\\DimRegion.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\\n',
    TABLOCK
);
GO

-- --------------------------------------------
-- DimSalesRep
-- --------------------------------------------
BULK INSERT DimSalesRep
FROM 'C:\\BI_Project\\data\\DimSalesRep.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\\n',
    TABLOCK
);
GO

-- --------------------------------------------
-- FactSales
-- --------------------------------------------
BULK INSERT FactSales
FROM 'C:\\BI_Project\\data\\FactSales.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\\n',
    TABLOCK
);
GO

-- Verify row counts
SELECT 
    'DimDate' AS TableName, COUNT(*) AS RowCount FROM DimDate
UNION ALL
SELECT 'DimCustomer', COUNT(*) FROM DimCustomer
UNION ALL
SELECT 'DimProduct', COUNT(*) FROM DimProduct
UNION ALL
SELECT 'DimRegion', COUNT(*) FROM DimRegion
UNION ALL
SELECT 'DimSalesRep', COUNT(*) FROM DimSalesRep
UNION ALL
SELECT 'FactSales', COUNT(*) FROM FactSales;
GO
