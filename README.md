# Mobile Manufacturer Data Analysis (SQL Server)

SQL case study analysing cellphone sales for a "Cellphones Information" database:
which states, models, manufacturers and customers drive sales, and how they change over time.

## Tools

* Microsoft SQL Server (Express) and SQL Server Management Studio (SSMS)
* T-SQL

## Database schema

|Table|Contents|
|-|-|
|`DIM\_MANUFACTURER`|Manufacturer names (Apple, Samsung, Nokia, ...)|
|`DIM\_MODEL`|Phone models, unit price, manufacturer|
|`DIM\_CUSTOMER`|Customer name, email, phone|
|`DIM\_LOCATION`|Zip code, country, state, city|
|`DIM\_DATE`|Date with year / quarter / month|
|`FACT\_TRANSACTIONS`|One row per sale: model, customer, location, date, total price, quantity|

`FACT\_TRANSACTIONS` links to the dimension tables through ID columns.

## Business questions answered

1. States with customers who bought phones from 2005 onward
2. US state buying the most Samsung phones
3. Transactions per model, per zip code, per state
4. Cheapest cellphone and its price
5. Average price per model for the top 5 manufacturers by quantity
6. Customers whose 2009 average spend is above 500
7. Models in the top 5 by quantity in 2008, 2009 and 2010 at the same time
8. Manufacturer with the 2nd highest sales in 2009 and in 2010
9. Manufacturers that sold in 2010 but not in 2009
10. Top 100 customers: yearly average spend and quantity, plus % change in spend

## SQL skills used

Joins (multi-table), `GROUP BY` / `HAVING`, aggregate functions, subqueries, CTEs,
window functions (`DENSE\_RANK`, `LAG`), set operations (`EXCEPT`), `TOP`, `NULLIF`.

## How to run

1. Create the database: `CREATE DATABASE db\_SQLCaseStudies;`
2. Run `SQL Case Study 2 (Create Database and Tables).sql` to create and load the tables.
3. Open `Mobile\_Manufacturer\_Analysis.sql` and run each query (highlight it, press F5).

## Files

* `Mobile\_Manufacturer\_Analysis.sql` - all 10 queries, each with its question and concepts
* `SQL Case Study 2 (Create Database and Tables).sql` - schema and data setup script

