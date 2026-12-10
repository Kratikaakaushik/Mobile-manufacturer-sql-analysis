-- Mobile Manufacturer Data Analysis (SQL Server / T-SQL)
-- Database: db_SQLCaseStudies
-- Setup: run "SQL Case Study 2 (Create Database and Tables).sql" first.

USE db_SQLCaseStudies;
GO


-- Q1. List all the states in which we have customers who have bought
--     cellphones from 2005 till today.
-- Concepts: JOIN, DISTINCT, date filter
SELECT DISTINCT L.State
FROM FACT_TRANSACTIONS AS T
JOIN DIM_LOCATION AS L
    ON T.IDLocation = L.IDLocation
WHERE T.Date >= '2005-01-01';


-- Q2. What state in the US is buying the most 'Samsung' cell phones?
-- Concepts: multi-table JOIN, GROUP BY, SUM, TOP 1
SELECT TOP 1 L.State, SUM(T.Quantity) AS Total_Quantity
FROM FACT_TRANSACTIONS AS T
JOIN DIM_LOCATION AS L ON T.IDLocation = L.IDLocation
JOIN DIM_MODEL AS MD ON T.IDModel = MD.IDModel
JOIN DIM_MANUFACTURER AS MF ON MD.IDManufacturer = MF.IDManufacturer
WHERE MF.Manufacturer_Name = 'Samsung'
  AND L.Country = 'US'
GROUP BY L.State
ORDER BY SUM(T.Quantity) DESC;


-- Q3. Show the number of transactions for each model per zip code per state.
-- Concepts: JOIN, GROUP BY on multiple columns, COUNT
SELECT MD.Model_Name, L.ZipCode, L.State, COUNT(*) AS Total_Transactions
FROM FACT_TRANSACTIONS AS T
JOIN DIM_MODEL AS MD ON T.IDModel = MD.IDModel
JOIN DIM_LOCATION AS L ON T.IDLocation = L.IDLocation
GROUP BY MD.Model_Name, L.ZipCode, L.State;


-- Q4. Show the cheapest cellphone (output should contain the price also).
-- Concepts: ORDER BY, TOP 1
SELECT TOP 1 Model_Name, Unit_price
FROM DIM_MODEL
ORDER BY Unit_price ASC;


-- Q5. Find the average price for each model in the top 5 manufacturers in
--     terms of sales quantity, ordered by average price.
-- Concepts: subquery with TOP 5, IN, AVG
-- Note: price = average transaction amount (TotalPrice) per model.
SELECT MD.Model_Name, AVG(T.TotalPrice) AS Avg_Price
FROM FACT_TRANSACTIONS AS T
JOIN DIM_MODEL AS MD ON T.IDModel = MD.IDModel
WHERE MD.IDManufacturer IN (
    SELECT TOP 5 MD2.IDManufacturer
    FROM FACT_TRANSACTIONS AS T2
    JOIN DIM_MODEL AS MD2 ON T2.IDModel = MD2.IDModel
    GROUP BY MD2.IDManufacturer
    ORDER BY SUM(T2.Quantity) DESC
)
GROUP BY MD.Model_Name
ORDER BY Avg_Price;


-- Q6. List the names of the customers and the average amount spent in 2009,
--     where the average is higher than 500.
-- Concepts: JOIN, YEAR(), GROUP BY, HAVING
SELECT C.Customer_Name, AVG(T.TotalPrice) AS Avg_Spent
FROM FACT_TRANSACTIONS AS T
JOIN DIM_CUSTOMER AS C ON T.IDCustomer = C.IDCustomer
WHERE YEAR(T.Date) = 2009
GROUP BY C.Customer_Name
HAVING AVG(T.TotalPrice) > 500;


-- Q7. List if there is any model that was in the top 5 in terms of quantity,
--     simultaneously in 2008, 2009 and 2010.
-- Concepts: top-N subqueries, IN
-- Note: an empty result means no model qualifies in all three years.
SELECT MD.Model_Name
FROM DIM_MODEL AS MD
WHERE MD.IDModel IN (
    SELECT TOP 5 IDModel FROM FACT_TRANSACTIONS
    WHERE YEAR([Date]) = 2008
    GROUP BY IDModel ORDER BY SUM(Quantity) DESC)
AND MD.IDModel IN (
    SELECT TOP 5 IDModel FROM FACT_TRANSACTIONS
    WHERE YEAR([Date]) = 2009
    GROUP BY IDModel ORDER BY SUM(Quantity) DESC)
AND MD.IDModel IN (
    SELECT TOP 5 IDModel FROM FACT_TRANSACTIONS
    WHERE YEAR([Date]) = 2010
    GROUP BY IDModel ORDER BY SUM(Quantity) DESC);


-- Q8. Show the manufacturer with the 2nd top sales in the year of 2009 and
--     the manufacturer with the 2nd top sales in the year of 2010.
-- Concepts: DENSE_RANK() window function, PARTITION BY, derived table
SELECT Sales_Year, Manufacturer_Name, Total_Sales
FROM (
    SELECT YEAR(T.[Date]) AS Sales_Year,
           MF.Manufacturer_Name,
           SUM(T.TotalPrice) AS Total_Sales,
           DENSE_RANK() OVER (PARTITION BY YEAR(T.[Date])
                              ORDER BY SUM(T.TotalPrice) DESC) AS Rnk
    FROM FACT_TRANSACTIONS AS T
    JOIN DIM_MODEL AS MD ON T.IDModel = MD.IDModel
    JOIN DIM_MANUFACTURER AS MF ON MD.IDManufacturer = MF.IDManufacturer
    WHERE YEAR(T.[Date]) IN (2009, 2010)
    GROUP BY YEAR(T.[Date]), MF.Manufacturer_Name
) AS Ranked
WHERE Rnk = 2;


-- Q9. Show the manufacturers that sold cellphones in 2010 but did not in 2009.
-- Concepts: EXCEPT (set operation)
SELECT MF.Manufacturer_Name
FROM FACT_TRANSACTIONS AS T
JOIN DIM_MODEL AS MD ON T.IDModel = MD.IDModel
JOIN DIM_MANUFACTURER AS MF ON MD.IDManufacturer = MF.IDManufacturer
WHERE YEAR(T.[Date]) = 2010

EXCEPT

SELECT MF.Manufacturer_Name
FROM FACT_TRANSACTIONS AS T
JOIN DIM_MODEL AS MD ON T.IDModel = MD.IDModel
JOIN DIM_MANUFACTURER AS MF ON MD.IDManufacturer = MF.IDManufacturer
WHERE YEAR(T.[Date]) = 2009;


-- Q10. Find the top 100 customers and their average spend and average quantity
--      by each year. Also find the percentage change in their spend.
-- Concepts: CTEs, LAG() window function, NULLIF (avoids divide-by-zero)
-- Note: a customer's first year shows NULL % change (no prior year).
WITH Top_Customers AS (
    SELECT TOP 100 IDCustomer
    FROM FACT_TRANSACTIONS
    GROUP BY IDCustomer
    ORDER BY SUM(TotalPrice) DESC
),
Yearly AS (
    SELECT T.IDCustomer,
           YEAR(T.[Date]) AS Sales_Year,
           AVG(T.TotalPrice) AS Avg_Spend,
           AVG(1.0 * T.Quantity) AS Avg_Quantity
    FROM FACT_TRANSACTIONS AS T
    WHERE T.IDCustomer IN (SELECT IDCustomer FROM Top_Customers)
    GROUP BY T.IDCustomer, YEAR(T.[Date])
)
SELECT C.Customer_Name,
       Y.Sales_Year,
       Y.Avg_Spend,
       Y.Avg_Quantity,
       (Y.Avg_Spend - LAG(Y.Avg_Spend) OVER (PARTITION BY Y.IDCustomer ORDER BY Y.Sales_Year)) * 100.0
         / NULLIF(LAG(Y.Avg_Spend) OVER (PARTITION BY Y.IDCustomer ORDER BY Y.Sales_Year), 0)
         AS Pct_Change_In_Spend
FROM Yearly AS Y
JOIN DIM_CUSTOMER AS C ON Y.IDCustomer = C.IDCustomer
ORDER BY C.Customer_Name, Y.Sales_Year;
