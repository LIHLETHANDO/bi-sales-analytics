# Power BI Setup Guide

## Overview
This guide explains how to connect Power BI Desktop to the BI_Sales_Analytics database, build the data model, and create the executive dashboard.

## 1. Prerequisites
- Power BI Desktop (latest version)
- SQL Server (Express, Standard, or Enterprise) with the database restored
- Network connectivity to the SQL Server instance

## 2. Import Data from SQL Server
1. Open Power BI Desktop → **Get Data** → **SQL Server**
2. Enter server name and database name: `BI_Sales_Analytics`
3. Select **Import** mode (recommended for this dataset size)
4. Choose the following tables:
   - `DimDate`
   - `DimCustomer`
   - `DimProduct`
   - `DimRegion`
   - `DimSalesRep`
   - `FactSales`
5. Click **Transform Data** to open Power Query Editor

## 3. Power Query Transformations
- Ensure `DimDate` has a proper date column type (`Date`)
- Remove any unused columns to keep the model lightweight
- Verify data types (e.g., `SalesAmount` as Decimal, `Quantity` as Whole Number)
- Close & Apply

## 4. Build the Data Model
### Relationships
Create the following relationships (single-direction, one-to-many):

| From (1) | To (Many) | Column |
|----------|-----------|--------|
| DimDate[DateKey] | FactSales[DateKey] | DateKey |
| DimCustomer[CustomerKey] | FactSales[CustomerKey] | CustomerKey |
| DimProduct[ProductKey] | FactSales[ProductKey] | ProductKey |
| DimRegion[RegionKey] | FactSales[RegionKey] | RegionKey |
| DimSalesRep[SalesRepKey] | FactSales[SalesRepKey] | SalesRepKey |

- Mark `DimDate` as a **Date Table** (Modeling → Mark as Date Table → `Date`)
- Set cross-filter direction to **Single** for performance

## 5. Create DAX Measures
- Create a new table named **Measures** (Modeling → New Table → `Measures = {}`)
- Paste the measures from `DAX_Measures.txt` into this table
- Organize measures into folders: Core, Time Intelligence, Rankings, Targets

## 6. Build the Dashboard Pages

### Page 1: Executive Summary
- KPI cards: `Total Revenue`, `Total Profit`, `Profit Margin %`, `Total Orders`, `YoY Revenue %`
- Line chart: `Revenue YTD` by `DimDate[MonthName]`
- Bar chart: `Revenue by Category`
- Map: `Revenue` by `DimRegion[Region]`
- Slicer: `Year`, `Quarter`, `Month`

### Page 2: Product Analysis
- Matrix: `ProductName` rows, `Category` columns, `Revenue`, `Profit`, `Margin %`
- Top N filter: `Top 10 Products` by revenue
- Scatter chart: `Revenue` vs `Profit Margin %`, bubble size = `Quantity`
- Drill-through: product → subcategory → category

### Page 3: Customer Insights
- Table: `CustomerName`, `Segment`, `Total Revenue`, `Total Orders`, `Avg Order Value`
- Funnel: `Segment` → revenue contribution
- Card: `Top 10 Customers` revenue
- Slicer: `Segment`, `City`, `State`

### Page 4: Sales Rep Performance
- Table: `SalesRepName`, `Region`, `Revenue`, `Profit`, `Orders`
- Bar chart: `Revenue` by `SalesRepName`, color = `Profit Margin %`
- Gauge: actual revenue vs target (if target table is loaded)
- Drill-through: rep → region → product

### Page 5: Time Intelligence
- Line chart: `Revenue`, `Revenue PY`, `Revenue YTD` over months
- Waterfall chart: `YoY Revenue %` by month
- Slicer: `FiscalYear`, `Quarter`
- Cards: `Revenue MTD`, `Profit MTD`, `Orders MTD`

## 7. Formatting & UX
- Use a consistent color palette (e.g., navy blue + white + accent orange)
- Enable **Drill-through** on product and customer pages
- Add **Bookmarks** for state-switching (e.g., revenue vs profit view)
- Add **Tooltips** pages for detailed hover cards
- Set page backgrounds to light gray (#F3F3F3) for contrast
- Use **Field parameters** for dynamic axis switching (e.g., Category vs Region vs Rep)

## 8. Publishing
- Save as `SalesAnalytics.pbix`
- Publish to **Power BI Service** (optional)
- Schedule data refresh (Import mode) or use DirectQuery for live data
- Set up row-level security (RLS) if needed (e.g., rep sees own region only)

## 9. Performance Tips
- Avoid bi-directional relationships unless necessary
- Use **Aggregations** for large fact tables (SQL Server only)
- Pre-aggregate in SQL views for complex calculations
- Keep the number of visuals per page under 20
- Use **Report-level filters** to reduce dataset scope
