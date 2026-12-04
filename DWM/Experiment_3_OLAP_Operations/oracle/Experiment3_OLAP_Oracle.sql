-- Experiment 3 : OLAP operations on GlobalGadgets Data Warehouse (MySQL Workbench)
-- ORACLE VERSION of the MySQL script (same simple queries; only the differences Oracle needs)
--  * Oracle has no "CREATE DATABASE / USE": a database for a practical = a schema (user).
--    Run once as SYSTEM  (choose your own password):
--        CREATE USER globalgadgetsdw IDENTIFIED BY "<your_password>";
--        GRANT CONNECT, RESOURCE, UNLIMITED TABLESPACE TO globalgadgetsdw;
--    then connect as globalgadgetsdw  (Oracle 12c+ CDB may need first:  ALTER SESSION SET "_ORACLE_SCRIPT"=TRUE; )
--  * Date is a reserved word in Oracle -> column renamed Full_Date
--  * Oracle does not allow INSERT ... VALUES (..),(..) -> one INSERT per row
--  * LIMIT 1 -> FETCH FIRST 1 ROWS ONLY (Oracle 12c or newer)
--  * Date values are written as DATE 'yyyy-mm-dd'
--  * WITH ROLLUP -> GROUP BY ROLLUP(column)
-- (run after Experiment 2 script)

-- Step 1: Open the database

-- Step 2: Verify the tables contain data
SELECT * FROM Dim_Product;
SELECT * FROM Dim_Customer;
SELECT * FROM Dim_Time;
SELECT * FROM Dim_Location;
SELECT * FROM Fact_Sales;

-- Step 3: SLICE - sales for January 2026 only (one dimension fixed: Time)
SELECT F.Sales_ID, P.Product_Name, T.Month, F.Quantity, F.Sales_Amount
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Time T ON F.Time_ID = T.Time_ID
WHERE T.Month = 'January' AND T.Year = 2026;

-- Step 4: DICE - Electronics products in Maharashtra (two dimensions fixed: Product, Location)
SELECT P.Product_Name, C.Customer_Name, C.Gender, L.State, F.Sales_Amount
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
WHERE P.Category = 'Electronics' AND L.State = 'Maharashtra';

-- Step 5: ROLLUP - state-wise total sales (NULL row = grand total)
SELECT L.State, SUM(F.Sales_Amount) AS Total_Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY ROLLUP(L.State);

-- Step 6: DRILL-DOWN - city-wise sales for Maharashtra
SELECT L.State, L.City, SUM(F.Sales_Amount) AS Total_Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
WHERE L.State = 'Maharashtra'
GROUP BY L.State, L.City;

-- Step 7: PIVOT - Product Category vs Gender (conditional aggregation)
SELECT P.Category,
       SUM(CASE WHEN C.Gender = 'Male' THEN F.Sales_Amount ELSE 0 END) AS Male,
       SUM(CASE WHEN C.Gender = 'Female' THEN F.Sales_Amount ELSE 0 END) AS Female
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
GROUP BY P.Category;

-- Step 8: Analytical questions
-- a) Highest sales category
SELECT P.Category, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Product P ON F.Product_ID = P.Product_ID
GROUP BY P.Category
ORDER BY Sales DESC
FETCH FIRST 1 ROWS ONLY;

-- b) City with maximum revenue
SELECT L.City, SUM(F.Sales_Amount) AS Revenue
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.City
ORDER BY Revenue DESC
FETCH FIRST 1 ROWS ONLY;

-- c) Customer with highest purchases
SELECT C.Customer_Name, SUM(F.Sales_Amount) AS Purchases
FROM Fact_Sales F
JOIN Dim_Customer C ON F.Customer_ID = C.Customer_ID
GROUP BY C.Customer_Name
ORDER BY Purchases DESC
FETCH FIRST 1 ROWS ONLY;

-- d) Month with highest sales
SELECT T.Month, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Time T ON F.Time_ID = T.Time_ID
GROUP BY T.Month
ORDER BY Sales DESC
FETCH FIRST 1 ROWS ONLY;

-- e) Best performing region
SELECT L.Region, SUM(F.Sales_Amount) AS Sales
FROM Fact_Sales F
JOIN Dim_Location L ON F.Location_ID = L.Location_ID
GROUP BY L.Region
ORDER BY Sales DESC
FETCH FIRST 1 ROWS ONLY;
