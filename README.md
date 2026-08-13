# BI Sales Analytics — SQL Server + Power BI Project

A complete, production-ready Business Intelligence project built on a star schema data warehouse with SQL Server T-SQL, reusable views, stored procedures, and a Power BI dashboard guide with DAX measures.

## Project Structure

```
bi-sales-analytics/
├── data/
│   ├── DimCustomer.csv
│   ├── DimDate.csv
│   ├── DimProduct.csv
│   ├── DimRegion.csv
│   ├── DimSalesRep.csv
│   └── FactSales.csv
├── docs/
│   └── Data_Dictionary.md
├── powerbi/
│   ├── DAX_Measures.txt
│   └── PowerBI_Setup_Guide.md
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_create_tables.sql
│   ├── 03_insert_data.sql
│   ├── 04_data_cleaning.sql
│   ├── 05_views.sql
│   ├── 06_analysis_queries.sql
│   ├── 07_stored_procedures.sql
│   └── 08_indexes.sql
└── README.md
```

## Dataset Summary

| Component | Count |
|-----------|-------|
| Dates | 1,096 (3 years) |
| Customers | 500 |
| Products | 45 |
| Regions | 12 |
| Sales Reps | 10 |
| Sales Records | 15,000 |

## Quick Start

1. **Restore / create the database**
   - Run `01_create_database.sql` to create `BI_Sales_Analytics`
   - Run `02_create_tables.sql` to build the star schema

2. **Load data**
   - Update the file paths in `03_insert_data.sql` to match your CSV location
   - Run the script to BULK INSERT all CSV files

3. **Clean and validate**
   - Run `04_data_cleaning.sql` for quality checks, standardisation, and computed columns

4. **Create reporting views**
   - Run `05_views.sql` to create analytical views (`vw_SalesSummary`, `vw_MonthlySalesKPIs`, etc.)

5. **Run analysis queries**
   - Use `06_analysis_queries.sql` for ad-hoc reports, YoY growth, cohort analysis, and discount impact

6. **Deploy stored procedures**
   - Run `07_stored_procedures.sql` for production dashboard stored procedures

7. **Add indexes**
   - Run `08_indexes.sql` for performance tuning on common filter and group patterns

8. **Power BI**
   - Follow `powerbi/PowerBI_Setup_Guide.md` to connect, model, and build the dashboard
   - Copy DAX measures from `powerbi/DAX_Measures.txt`

## Key Features

- **Star schema** with 1 fact table and 5 dimension tables
- **Data quality checks** and standardisation scripts
- **Reusable analytical views** (sales summary, monthly KPIs, YoY growth, product/customer/rep performance)
- **Production stored procedures** with parameters for period, rep, product ranking, and customer drill-down
- **Performance indexes** for date, product, region, customer, and rep queries
- **Power BI guide** with step-by-step model setup, relationship diagram, and 5 dashboard page designs
- **30+ DAX measures** covering core KPIs, time intelligence, rankings, and variance analysis

## Technology Stack

- SQL Server (T-SQL, views, stored procedures, indexes)
- Power BI Desktop (Import mode, DAX, star schema model)
- CSV flat-file data sources (portable and version-control friendly)

## License

This project is provided as a portfolio example for educational and demonstration purposes.
