# E-Commerce Customer Churn Analysis

## Project Overview

This project focuses on analysing customer churn in an e-commerce business using MySQL. It involves cleaning customer data, transforming columns, and performing SQL queries to understand customer behaviour, complaints, payment preferences, and churn patterns.

## Objectives

- Clean missing and incorrect data.
- Perform data transformation.
- Analyse customer churn.
- Identify customer behaviour and purchasing patterns.
- Analyse customer returns using SQL JOIN operations.

## Technologies Used

- MySQL
- MySQL Workbench
- SQL

## Project Structure

```text
E-Commerce-Customer-Churn-Analysis/
│
├── README.md
├── 01_Ecommerce_Database.sql
└── final_assignment.sql
```

## Database Details

**Database Name:** `ecomm`

**Main Table:** `customer_churn`

**Additional Table:** `customer_returns`

## Project Workflow

### 1. Database Creation

`01_Ecommerce_Database.sql`

Creates the database, customer table, and imports the original dataset.

### 2. Data Cleaning and Analysis

`final_assignment.sql`

Performs:
- Missing value handling using mean and mode imputation.
- Removal of invalid records.
- Standardisation of device, order category, and payment values.
- Column renaming and data transformation.
- Creation of complaint and churn status columns.
- Customer churn analysis using SQL queries.
- Customer returns analysis using INNER JOIN.

## How to Run the Project

1. Open MySQL Workbench.
2. Open `01_Ecommerce_Database.sql`.
3. Execute the complete script.
4. Open `final_assignment.sql`.
5. Execute the complete script.
6. View the query results in MySQL Workbench.

**Important:** Execute the database creation file first, followed by `final_assignment.sql`. Avoid running the database creation script again after completing the analysis, as it may reset the database.

## Verification

```sql
USE ecomm;

SHOW TABLES;

SELECT COUNT(*) FROM customer_churn;

SELECT * FROM customer_churn LIMIT 10;
```

## Expected Outcome

A cleaned and transformed customer dataset, customer churn analysis results, and customer returns information using SQL JOIN operations.
