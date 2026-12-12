# WattWise - SQL Energy Analytics

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue)
![SQL](https://img.shields.io/badge/SQL-Data%20Analytics-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## Overview

WattWise SQL Energy Analytics is a standalone
database analytics project designed to analyze
historical household energy consumption using MySQL.

The project demonstrates practical SQL proficiency
through relational database design, data aggregation,
time-series analysis, anomaly detection, electricity
cost estimation and optional machine learning
performance evaluation.

## Objectives

- Analyze historical energy consumption.
- Identify peak consumption hours.
- Compare weekday and weekend energy usage.
- Calculate estimated electricity costs.
- Detect abnormal energy consumption.
- Analyze monthly and annual consumption trends.
- Demonstrate query optimization techniques.
- Evaluate machine learning predictions.

## Technologies Used

- MySQL 8.0
- MySQL Workbench
- SQL
- GitHub

## Dataset

The project uses processed hourly household energy
consumption data from the WattWise project.

Original dataset:
Individual Household Electric Power Consumption,
UCI Machine Learning Repository.

Dataset source:
https://archive.ics.uci.edu/dataset/235/individual+household+electric+power+consumption

## Repository Structure

```text
WattWise-SQL-Energy-Analytics/
├── dataset/
│   └── processed_hourly_data.csv
├── sql/
│   ├── 01_schema.sql
│   ├── 02_data_import.sql
│   ├── 03_basic_queries.sql
│   ├── 04_intermediate_queries.sql
│   ├── 05_advanced_queries.sql
│   ├── 06_views.sql
│   ├── 07_stored_procedures.sql
│   ├── 08_indexes.sql
│   └── 09_model_evaluation.sql
├── screenshots/
├── README.md
└── .gitignore
```

## Database Tables

| Table | Description |
|---|---|
| energy_consumption | Historical hourly energy records |
| energy_predictions | Optional machine learning predictions |
| electricity_tariffs | Sample electricity pricing information |

## SQL Concepts Demonstrated

### Basic SQL

- SELECT
- WHERE
- DISTINCT
- ORDER BY
- LIMIT
- BETWEEN
- IN
- Aggregate functions
- CASE expressions

### Intermediate SQL

- GROUP BY
- HAVING
- INNER JOIN
- LEFT JOIN
- CROSS JOIN
- SELF JOIN
- Subqueries
- Date and time functions

### Advanced SQL

- Common Table Expressions (CTEs)
- Window functions
- ROW_NUMBER
- RANK
- DENSE_RANK
- LAG and LEAD
- NTILE
- Rolling averages
- Cumulative sums
- Statistical anomaly detection
- Views
- Stored procedures
- User-defined functions
- Indexes
- EXPLAIN and EXPLAIN ANALYZE

## Analytical Features

- Hourly, daily, monthly and annual energy analysis
- Peak consumption identification
- Weekend and weekday comparison
- Electricity cost estimation
- Month-over-month percentage change
- Energy consumption ranking
- Missing timestamp detection
- Statistical anomaly detection

## Model Evaluation

The optional model evaluation module supports:

- Mean Absolute Error (MAE)
- Mean Squared Error (MSE)
- Root Mean Squared Error (RMSE)
- R-squared score
- Actual versus predicted consumption analysis

Actual prediction records must be imported before
running the model evaluation queries.

## Getting Started

### Prerequisites

- MySQL Server 8.0.18 or later
- MySQL Workbench

### Installation

Clone the repository:

```bash
git clone https://github.com/Swastik0710/WattWise-SQL-Energy-Analytics.git
```

Open MySQL Workbench and connect to your local server.

Execute the SQL files in numerical order.

Update the CSV file path and column mapping in
02_data_import.sql before importing the dataset.

The model evaluation module is optional.

## Query Results

Query execution screenshots can be found in the
screenshots directory after the project is tested.

## Limitations

- Electricity tariffs are illustrative.
- Missing observations may affect time-series analysis.
- Consumption totals depend on the completeness
  and units of the imported dataset.
- Model comparisons require matching test observations.

## Author

Swastik Bhattacharya

GitHub: https://github.com/Swastik0710

## License

MIT License
