# Hospital-Analytics-SQL-PowerBI_2
End-to-end hospital analytics project using SQL Server and Power BI
# Hospital Operations Analytics (SQL Server + Power BI)

End-to-end healthcare analytics project: messy raw data to an interactive dashboard.

## Dataset
Synthetic hospital data (no real patient data), 4 tables:
- patients (1,012 rows), doctors (36), visits (2,220), billing (2,210)
- Intentionally messy: duplicates, inconsistent text, invalid values, blanks, reversed dates

## Tools
SQL Server (SSMS), Power BI, DAX

## Process
1. **Import** raw CSVs into SQL Server (raw tables kept untouched)
2. **Clean** into separate clean tables: removed duplicates (ROW_NUMBER), standardised text, fixed invalid ages, negative costs and reversed dates, rebuilt missing values
3. **Model** with Primary Keys and Foreign Keys
4. **Analyse** with JOINs, CTEs, window functions (RANK, LAG)
5. **Visualise** in Power BI with DAX measures and a 2-page dashboard

## Key insights
- Oncology, Cardiology and Orthopedics generate the most revenue
- Readmission rate is about 7.5%
- Average length of stay is about 4.8 days
- About 7% of bills are pending

## Dashboard
![Overview](screenshots/page1_overview.png)
![Insights](screenshots/page2_insights.png)

## Files
- `data/` raw CSV files
- `sql/` cleaning and analysis scripts
- `powerbi/` dashboard file

## Author
Sunny Chaudhary | [LinkedIn](https://www.linkedin.com/in/sunny-chaudhary-3668a7353/)
