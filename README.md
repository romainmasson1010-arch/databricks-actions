SQL Data Toolkit

A collection of reusable SQL templates for data analysis, data cleaning, data quality, documentation and transformation.

About

This repository contains a collection of reusable SQL scripts designed to simplify common tasks in data projects.

The objective is to build a personal SQL toolkit that can be reused across different projects without starting from scratch.

Each template is designed to be adaptable by replacing predefined placeholders with project-specific tables, columns and business rules.

Repository Structure
text
sql-data-toolkit/
│
├── README.md
│
├── 01_documentation/
│   └── sql_documentation_template.sql
│
├── 02_data_quality/
│   ├── sql_data_quality_template.sql
│   ├── sql_validation_template.sql
│   └── sql_deduplication_template.sql
│
├── 03_transformation/
│   ├── sql_transformation_template.sql
│   └── sql_joins_template.sql
│
├── 04_analysis/
│   ├── sql_aggregation_template.sql
│   ├── sql_date_analysis_template.sql
│   └── sql_kpi_template.sql
│
└── 05_reporting/
    └── sql_views_template.sql

Available Templates
01. Documentation
File	Description
sql_documentation_template.sql	Document tables, columns, data sources and business definitions.
02. Data Quality
File	Description
sql_data_quality_template.sql	Check data quality: NULL values, row counts, dates and duplicates.
sql_validation_template.sql	Validate business rules and data consistency.
sql_deduplication_template.sql	Identify and remove unwanted duplicate records.
03. Transformation
File	Description
sql_transformation_template.sql	Clean, convert and transform data.
sql_joins_template.sql	Join tables and check relationships between datasets.
04. Analysis
File	Description
sql_aggregation_template.sql	Aggregate data using COUNT, SUM, AVG and GROUP BY.
sql_date_analysis_template.sql	Analyze dates, periods and trends.
sql_kpi_template.sql	Calculate business indicators and performance metrics.
05. Reporting
File	Description
sql_views_template.sql	Create reusable SQL views for reporting and dashboards.
How to Use
Choose the SQL template corresponding to your task.
Copy the template into your project.
Replace placeholders with your own database, dataset, table and column names.
Adapt the business rules and expected results.
Execute the SQL queries.
Review and validate the results.
Example
sql
-- Replace these placeholders with your own project details

SELECT
    {{COLUMN_NAME}},
    COUNT(*) AS total_records

FROM {{PROJECT}}.{{DATASET}}.{{TABLE}}

GROUP BY {{COLUMN_NAME}};

SQL Compatibility

Templates are intended to be adapted to different SQL environments.

Potentially supported platforms:

Google BigQuery
PostgreSQL
Snowflake
Microsoft SQL Server
MySQL

Note: SQL syntax may differ between database systems. Always check compatibility before executing a template.

Best Practices
Always validate source data before transformations.
Document tables and important columns.
Check NULL values and duplicates.
Use meaningful aliases and descriptive comments.
Validate joins and aggregation results.
Avoid modifying production tables without testing.
Keep reusable scripts organized and version-controlled.
Roadmap
Documentation templates
Data quality checks
Deduplication scripts
SQL joins and transformations
Aggregation and analysis templates
KPI calculation templates
Reporting and views templates
Additional SQL examples and use cases
Purpose

This repository is a continuously evolving SQL toolkit created to centralize reusable queries, improve productivity and apply consistent data practices across different projects.

Maintained as a personal collection of reusable SQL resources.
